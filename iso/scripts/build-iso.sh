#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
UPSTREAM_URL="https://github.com/archlinux/archiso.git"
UPSTREAM_REV="8e3ead17e1e5cfde503534d23be918b8787d3dd3"
WORK_ROOT="${MINELINUX_BUILD_ROOT:-$ROOT/.build}"
UPSTREAM_DIR="$WORK_ROOT/archiso-upstream"
PROFILE_DIR="$WORK_ROOT/profile"
OUT_DIR="${MINELINUX_OUT_DIR:-$ROOT/out}"
WORK_DIR="$WORK_ROOT/work"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
for cmd in git mkarchiso rsync sha256sum; do
  command -v "$cmd" >/dev/null 2>&1 || die "Required command missing: $cmd"
done
[[ $EUID -eq 0 ]] || die "Run with sudo on Arch Linux; mkarchiso requires root for this profile."

mkdir -p "$WORK_ROOT" "$OUT_DIR"
if [[ ! -d "$UPSTREAM_DIR/.git" ]]; then
  git clone --filter=blob:none "$UPSTREAM_URL" "$UPSTREAM_DIR"
fi
git -C "$UPSTREAM_DIR" fetch --depth=1 origin "$UPSTREAM_REV"
git -C "$UPSTREAM_DIR" checkout --detach "$UPSTREAM_REV"
actual="$(git -C "$UPSTREAM_DIR" rev-parse HEAD)"
[[ "$actual" == "$UPSTREAM_REV" ]] || die "Archiso revision mismatch: $actual"

rm -rf -- "$PROFILE_DIR"
mkdir -p "$PROFILE_DIR"
cp -a "$UPSTREAM_DIR/configs/releng/." "$PROFILE_DIR/"
rsync -a "$ROOT/iso/profile-overlay/" "$PROFILE_DIR/"

# Keep the upstream profile's boot support and package configuration.
# Change only user-facing ISO metadata, not package names or technical identifiers.
sed -i \
  -e 's/^iso_name=.*/iso_name="minelinux"/' \
  -e 's|^iso_label=.*|iso_label="MINE_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"|' \
  -e 's|^iso_publisher=.*|iso_publisher="MineLinux Project <https://github.com/MineLinux/Mine-Linux>"|' \
  -e 's|^iso_application=.*|iso_application="MineLinux Live Environment"|' \
  -e 's/^install_dir=.*/install_dir="mine"/' \
  "$PROFILE_DIR/profiledef.sh"

cat "$ROOT/iso/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"
sort -u "$PROFILE_DIR/packages.x86_64" -o "$PROFILE_DIR/packages.x86_64"

# SDDM is enabled as the live graphical login manager; the live account is
# created by systemd-sysusers before the display manager starts.
mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system"
ln -sfn /usr/lib/systemd/system/sddm.service \
  "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service"

# Branding substitutions are deliberately limited to boot-menu display labels.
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

printf 'Building MineLinux from Archiso %s\n' "$UPSTREAM_REV"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE_DIR"
(
  cd "$OUT_DIR"
  find . -maxdepth 1 -type f -name 'minelinux-*.iso' -print0 |
    while IFS= read -r -d '' iso; do sha256sum "$iso" > "$iso.sha256"; done
)
printf 'Build complete. Artifacts: %s\n' "$OUT_DIR"
