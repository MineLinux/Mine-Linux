#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
UPSTREAM_URL="https://github.com/archlinux/archiso.git"
UPSTREAM_REV="8e3ead17e1e5cfde503534d23be918b8787d3dd3"
WORK_ROOT="${MINELINUX_BUILD_ROOT:-/var/tmp/minelinux-iso-build}"
UPSTREAM_DIR="$WORK_ROOT/archiso-upstream"
PROFILE_DIR="$WORK_ROOT/profile"
DESKTOP_DIR="$WORK_ROOT/desktop-source"
LOCAL_REPO="$WORK_ROOT/localrepo"
OUT_DIR="${MINELINUX_OUT_DIR:-$ROOT/out}"
WORK_DIR="$WORK_ROOT/work"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "Run with sudo on Arch Linux; this build installs build dependencies."
command -v pacman >/dev/null 2>&1 || die "pacman is required to prepare the Arch build environment."

# Install build dependencies before checking for commands supplied by those packages.
# This script does not run a full host upgrade; CI performs that inside its disposable container.
pacman -S --needed --noconfirm archiso git rsync base-devel cmake ninja python \
  qt6-base qt6-declarative qt6-wayland gtk3 labwc xorg-server xorg-xauth

for cmd in git repo-add rsync sha256sum python runuser useradd makepkg; do
  command -v "$cmd" >/dev/null 2>&1 || die "Required command missing after dependency installation: $cmd"
done

BUILD_USER="${SUDO_USER:-minelinux-builder}"
if ! id "$BUILD_USER" >/dev/null 2>&1; then
  useradd --create-home --shell /bin/bash "$BUILD_USER"
fi
[[ "$BUILD_USER" != root ]] || die "Refusing to run makepkg as root."

mkdir -p "$WORK_ROOT" "$OUT_DIR" "$LOCAL_REPO"
chown -R "$BUILD_USER" "$WORK_ROOT"

if [[ ! -d "$UPSTREAM_DIR/.git" ]]; then
  runuser -u "$BUILD_USER" -- git clone --filter=blob:none "$UPSTREAM_URL" "$UPSTREAM_DIR"
fi
runuser -u "$BUILD_USER" -- git -C "$UPSTREAM_DIR" fetch --depth=1 origin "$UPSTREAM_REV"
runuser -u "$BUILD_USER" -- git -C "$UPSTREAM_DIR" checkout --detach "$UPSTREAM_REV"
actual="$(runuser -u "$BUILD_USER" -- git -C "$UPSTREAM_DIR" rev-parse HEAD)"
[[ "$actual" == "$UPSTREAM_REV" ]] || die "Archiso revision mismatch: $actual"

# Pull the companion desktop source from its separately maintained branch.
# CI supplies an authenticated branch archive; local builds may use a fetched ref.
rm -rf -- "$DESKTOP_DIR"
mkdir -p "$DESKTOP_DIR"
if [[ -n "${MINELINUX_DESKTOP_SOURCE:-}" ]]; then
  [[ -d "$MINELINUX_DESKTOP_SOURCE" ]] || die "MINELINUX_DESKTOP_SOURCE is not a directory."
  cp -a "$MINELINUX_DESKTOP_SOURCE/." "$DESKTOP_DIR/"
elif [[ -d "$ROOT/.git" ]]; then
  git -c safe.directory="$ROOT" -C "$ROOT" fetch origin desktop-qt6-qml
  git -c safe.directory="$ROOT" -C "$ROOT" cat-file -e origin/desktop-qt6-qml:desktop/PKGBUILD ||
    die "desktop-qt6-qml branch is not available from origin."
  git -c safe.directory="$ROOT" -C "$ROOT" archive origin/desktop-qt6-qml desktop |
    tar --strip-components=1 -x -C "$DESKTOP_DIR"
else
  die "Provide MINELINUX_DESKTOP_SOURCE or build from a Git checkout with desktop-qt6-qml fetched."
fi
chown -R "$BUILD_USER" "$DESKTOP_DIR"
(
  cd "$DESKTOP_DIR"
  runuser -u "$BUILD_USER" -- makepkg --nodeps --noconfirm --clean
)
mapfile -t desktop_packages < <(find "$DESKTOP_DIR" -maxdepth 1 -type f -name 'minelinux-shell-*.pkg.tar.*' ! -name 'minelinux-shell-debug-*' ! -name '*.sig')
(("${#desktop_packages[@]}" == 1)) || die "Expected exactly one minelinux-shell package; found ${#desktop_packages[@]}."
cp "${desktop_packages[0]}" "$LOCAL_REPO/"
repo-add "$LOCAL_REPO/minelinux-local.db.tar.gz" "$LOCAL_REPO/"*.pkg.tar.*

rm -rf -- "$PROFILE_DIR"
mkdir -p "$PROFILE_DIR"
cp -a "$UPSTREAM_DIR/configs/releng/." "$PROFILE_DIR/"
rsync -a "$ROOT/iso/profile-overlay/" "$PROFILE_DIR/"
chmod 0755 "$PROFILE_DIR/airootfs/usr/bin/mine-update"

# Keep upstream boot layouts, package signing settings and technical identifiers.
# Change only user-facing ISO metadata.
sed -i \
  -e 's/^iso_name=.*/iso_name="minelinux"/' \
  -e 's|^iso_label=.*|iso_label="MINE_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"|' \
  -e 's|^iso_publisher=.*|iso_publisher="MineLinux Project <https://github.com/MineLinux/Mine-Linux>"|' \
  -e 's|^iso_application=.*|iso_application="MineLinux Live Environment"|' \
  -e 's/^install_dir=.*/install_dir="mine"/' \
  "$PROFILE_DIR/profiledef.sh"

cat "$ROOT/iso/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"
sort -u "$PROFILE_DIR/packages.x86_64" -o "$PROFILE_DIR/packages.x86_64"

# Enable the official core, extra and multilib repositories in both the build
# profile and the live image. Do this before adding the build-only local repo.
ensure_official_repositories() {
  python - "$1" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
lines = path.read_text().splitlines()
for repo in ("core", "extra", "multilib"):
    header = re.compile(r"^\\s*#?\\s*\\[\\s*" + re.escape(repo) + r"\\s*\\]\\s*$")
    start = next((i for i, line in enumerate(lines) if header.match(line)), None)
    if start is None:
        if lines and lines[-1].strip():
            lines.append("")
        lines.extend((f"[{repo}]", "Include = /etc/pacman.d/mirrorlist"))
        continue
    lines[start] = f"[{repo}]"
    end = next((i for i in range(start + 1, len(lines))
                if re.match(r"^\\s*#?\\s*\\[", lines[i])), len(lines))
    include = next((i for i in range(start + 1, end)
                    if re.match(r"^\\s*#?\\s*Include\\s*=", lines[i])), None)
    if include is None:
        lines.insert(end, "Include = /etc/pacman.d/mirrorlist")
    else:
        lines[include] = re.sub(r"^\\s*#\\s*", "", lines[include])
path.write_text("\\n".join(lines) + "\\n")
PY
}

LIVE_PACMAN_CONF="$PROFILE_DIR/airootfs/etc/pacman.conf"
mkdir -p "$(dirname "$LIVE_PACMAN_CONF")"
[[ -f "$LIVE_PACMAN_CONF" ]] || cp "$PROFILE_DIR/pacman.conf" "$LIVE_PACMAN_CONF"
ensure_official_repositories "$PROFILE_DIR/pacman.conf"
ensure_official_repositories "$LIVE_PACMAN_CONF"

# Fail the build early if any official repository is not active in either config.
for conf in "$PROFILE_DIR/pacman.conf" "$LIVE_PACMAN_CONF"; do
  for repo in core extra multilib; do
    grep -Eq "^[[:space:]]*\\[$repo\\][[:space:]]*$" "$conf" ||
      die "[$repo] is not enabled in $conf"
  done
done

# A build-only local repository supplies the independently built shell package.
# This repository is not added to the installed live system's pacman configuration.
sed -i '/^\[core\]/i [minelinux-local]\nSigLevel = Optional\nServer = file://'"${LOCAL_REPO}"'\n' \
  "$PROFILE_DIR/pacman.conf"

mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sfn /usr/lib/systemd/system/sddm.service \
  "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service"
ln -sfn /usr/lib/systemd/system/NetworkManager.service \
  "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/bluetooth.service \
  "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/bluetooth.service"

# Limit visible branding substitutions to boot-menu labels; preserve upstream
# source names, package names, legal notices and technical references.
python - "$PROFILE_DIR" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
replacements = {
    "Arch Linux install medium": "MineLinux live environment",
    "Arch Linux (x86_64)": "MineLinux (x86_64)",
}
for directory in ("syslinux", "efiboot", "grub"):
    base = root / directory
    if not base.exists():
        continue
    for path in base.rglob("*"):
        if not path.is_file():
            continue
        try:
            data = path.read_text()
        except (UnicodeDecodeError, OSError):
            continue
        updated = data
        for old, new in replacements.items():
            updated = updated.replace(old, new)
        if updated != data:
            path.write_text(updated)
PY

printf 'Building MineLinux using Archiso source %s\n' "$UPSTREAM_REV"
"$UPSTREAM_DIR/archiso/mkarchiso" -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"
(
  cd "$OUT_DIR"
  find . -maxdepth 1 -type f -name 'minelinux-*.iso' -print0 |
    while IFS= read -r -d '' iso; do sha256sum "$iso" > "$iso.sha256"; done
)
printf 'Build complete. Artifacts: %s\n' "$OUT_DIR"
