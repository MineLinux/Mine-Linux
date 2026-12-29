#!/usr/bin/env bash
set -Eeuo pipefail

if [[ ! "${SOURCE_DATE_EPOCH:-}" =~ ^[0-9]+$ ]]; then
    SOURCE_DATE_EPOCH="$(date -u +%s)"
    export SOURCE_DATE_EPOCH
fi

ROOT="${ROOT:-/workspace}"
ARCHISO_COMMIT="8e3ead17e1e5cfde503534d23be918b8787d3dd3"
ARCHISO_PACKAGE_VERSION="92-1"
ARCH_REPO_SNAPSHOT="2026/12/27"
UPSTREAM_ARCHIVE="$ROOT/archiso-upstream.tar.gz"
UPSTREAM_DIR="$ROOT/archiso-upstream"
PROFILE="$ROOT/profile"
REPO_DIR="$ROOT/repo"
OUT_DIR="$ROOT/out"
WORK_DIR="$ROOT/work"

rm -rf "$UPSTREAM_DIR" "$PROFILE" "$REPO_DIR" "$OUT_DIR" "$WORK_DIR"
mkdir -p "$UPSTREAM_DIR" "$REPO_DIR" "$OUT_DIR" "$WORK_DIR"

curl --retry 4 --retry-delay 3 --fail --location --silent --show-error \
    "https://codeload.github.com/archlinux/archiso/tar.gz/$ARCHISO_COMMIT" \
    --output "$UPSTREAM_ARCHIVE"
tar -xzf "$UPSTREAM_ARCHIVE" --strip-components=1 -C "$UPSTREAM_DIR"
test -f "$UPSTREAM_DIR/configs/releng/profiledef.sh"
ACTUAL_ARCHISO_VERSION="$(pacman -Q archiso | awk '{print $2}')"
[[ "$ACTUAL_ARCHISO_VERSION" == "$ARCHISO_PACKAGE_VERSION" ]] || {
    echo "Expected archiso $ARCHISO_PACKAGE_VERSION, found $ACTUAL_ARCHISO_VERSION" >&2
    exit 1
}
cp -a "$UPSTREAM_DIR/configs/releng" "$PROFILE"

# Keep the upstream releng boot/initramfs/live-media machinery; change only
# product identity and the explicitly documented package/overlay additions.
sed -i \
    -e 's/^iso_name=.*/iso_name="minelinux"/' \
    -e 's/^iso_version=.*/iso_version="$(date -u --date="@${SOURCE_DATE_EPOCH}" +%Y.%m.%d)"/' \
    -e 's/^iso_label=.*/iso_label="MINE_$(date -u --date="@${SOURCE_DATE_EPOCH}" +%Y%m)"/' \
    -e 's|^iso_publisher=.*|iso_publisher="MineLinux Project <https://github.com/MineLinux/Mine-Linux>"|' \
    -e 's|^iso_application=.*|iso_application="MineLinux Live Environment"|' \
    "$PROFILE/profiledef.sh"

# Archinstall is an installer and must not be present while the real graphical
# installer is not integrated and tested.
sed -i '/^archinstall$/d' "$PROFILE/packages.x86_64"

cat >> "$PROFILE/packages.x86_64" <<'PACKAGES'
minelinux-shell
sddm
labwc
qt6-base
qt6-declarative
qt6-wayland
qt6-svg
mesa
vulkan-icd-loader
vulkan-radeon
vulkan-intel
vulkan-nouveau
vulkan-virtio
vulkan-swrast
vulkan-mesa-implicit-layers
xorg-server
xorg-xwayland
networkmanager
pipewire
pipewire-pulse
wireplumber
bluez
bluez-utils
wlr-randr
foot
polkit
ttf-dejavu
noto-fonts
PACKAGES

# Build the project's local package repository. Trust applies only to this
# ephemeral CI-local repository; official Arch repositories remain signed.
cp "$ROOT"/desktop/minelinux-shell-*.pkg.tar.* "$REPO_DIR/"
repo-add "$REPO_DIR/minelinux-local.db.tar.gz" "$REPO_DIR"/*.pkg.tar.*

sed -i "s|^Include = /etc/pacman.d/mirrorlist$|Server = https://archive.archlinux.org/repos/$ARCH_REPO_SNAPSHOT/\$repo/os/\$arch|" \
    "$PROFILE/pacman.conf"
# The archive host can throttle large package batches. Disable pacman's
# low-speed cutoff and limit parallel transfers for this pinned build only.
sed -i '/^\[options\]/a ParallelDownloads = 2' "$PROFILE/pacman.conf"
sed -i '/^\[options\]/a DisableDownloadTimeout' "$PROFILE/pacman.conf"
sed -i '/^\[core\]/i [minelinux-local]\nSigLevel = Optional TrustAll\nServer = file:///workspace/repo\n' \
    "$PROFILE/pacman.conf"

# Keep core, extra and multilib enabled in the live system. All three use the
# same immutable Arch Linux Archive snapshot as the build toolchain.
for repo in core extra; do
    grep -q "^\[$repo\]$" "$PROFILE/pacman.conf" || {
        echo "Required Arch repository [$repo] is missing from profile pacman.conf." >&2
        exit 1
    }
done
if ! grep -q '^\[multilib\]$' "$PROFILE/pacman.conf"; then
    cat >> "$PROFILE/pacman.conf" <<REPOSITORIES

[multilib]
Server = https://archive.archlinux.org/repos/$ARCH_REPO_SNAPSHOT/\$repo/os/\$arch
REPOSITORIES
fi
for repo in core extra multilib; do
    pacman-conf --config "$PROFILE/pacman.conf" --repo-list | grep -Fxq "$repo" || {
        echo "Arch repository [$repo] is not enabled in the generated profile." >&2
        exit 1
    }
done

cp -a "$ROOT/iso/overlay/airootfs/." "$PROFILE/airootfs/"

# Preserve upstream licensing and attribution in the generated live image.
mkdir -p "$PROFILE/airootfs/usr/share/doc/minelinux/archiso"
install -m 0644 "$UPSTREAM_DIR/LICENSE" \
    "$PROFILE/airootfs/usr/share/doc/minelinux/archiso/LICENSE"
install -m 0644 "$UPSTREAM_DIR/AUTHORS.rst" \
    "$PROFILE/airootfs/usr/share/doc/minelinux/archiso/AUTHORS.rst"
cat > "$PROFILE/airootfs/usr/share/doc/minelinux/archiso/UPSTREAM-NOTICE.txt" <<NOTICE
Archiso source: https://github.com/archlinux/archiso
Archiso source commit: $ARCHISO_COMMIT
The live-media profile is derived from configs/releng at the source revision above.
Archiso is licensed under GPL-3.0-or-later. See the adjacent LICENSE file.
MineLinux is an independent derivative and is not an official Arch Linux release.
NOTICE

# SDDM is the greeter/authentication backend. The theme package selects the
# MineLinux theme; only an explicit live-session action can enter mine-live.
mkdir -p "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants"
mkdir -p "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sfn /usr/lib/systemd/system/graphical.target \
    "$PROFILE/airootfs/etc/systemd/system/default.target"
ln -sfn /usr/lib/systemd/system/sddm.service \
    "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/sddm.service"
ln -sfn /usr/lib/systemd/system/NetworkManager.service \
    "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/bluetooth.service \
    "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/bluetooth.service"
ln -sfn /dev/null \
    "$PROFILE/airootfs/etc/systemd/system/getty@tty1.service"

# Start user audio services for the live desktop session.
mkdir -p "$PROFILE/airootfs/etc/systemd/user/default.target.wants"
ln -sfn /usr/lib/systemd/user/pipewire.socket \
    "$PROFILE/airootfs/etc/systemd/user/default.target.wants/pipewire.socket"
ln -sfn /usr/lib/systemd/user/pipewire-pulse.socket \
    "$PROFILE/airootfs/etc/systemd/user/default.target.wants/pipewire-pulse.socket"
ln -sfn /usr/lib/systemd/user/wireplumber.service \
    "$PROFILE/airootfs/etc/systemd/user/default.target.wants/wireplumber.service"

# Keep upstream boot labels but remove references to Arch Linux branding.
grep -RIl 'Arch Linux install medium\|Arch Linux' "$PROFILE/syslinux" "$PROFILE/efiboot" 2>/dev/null | \
    while IFS= read -r file; do
        sed -i -e 's/Arch Linux install medium/MineLinux Live Environment/g' \
               -e 's/Arch Linux/MineLinux/g' \
               -e 's/It allows you to install MineLinux or perform system maintenance\./Try MineLinux in a live session or perform system maintenance./g' "$file"
    done

# Record source/toolchain provenance inside the build output.
{
    printf 'MineLinux source commit: %s\n' "${GITHUB_SHA:-unknown}"
    printf 'Archiso source commit: %s\n' "$ARCHISO_COMMIT"
    printf 'Archiso package: '
    pacman -Q archiso
    printf 'SOURCE_DATE_EPOCH: %s\n' "$SOURCE_DATE_EPOCH"
    printf 'Build UTC: %s\n' "$(date -u -d "@$SOURCE_DATE_EPOCH" +%FT%TZ)"
    printf 'Arch Linux Archive snapshot: %s\n' "$ARCH_REPO_SNAPSHOT"
} > "$OUT_DIR/BUILD-MANIFEST.txt"

mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE"

AIROOTFS="$WORK_DIR/x86_64/airootfs"
test -f "$AIROOTFS/etc/pacman.conf" || {
    echo "Archiso did not place pacman.conf in the live root filesystem." >&2
    exit 1
}

# Do not carry build-only transfer settings into the user's live system.
sed -i -e '/^DisableDownloadTimeout$/d' -e '/^ParallelDownloads = 2$/d' \
    "$AIROOTFS/etc/pacman.conf"
# The archive snapshot is a build input only. Restore the standard mirrorlist
# in the booted system so Mine Update can follow Arch's rolling repositories.
sed -i '/^Server = https:\/\/archive\.archlinux\.org\/repos\//c\Include = /etc/pacman.d/mirrorlist' \
    "$AIROOTFS/etc/pacman.conf"
# The temporary CI-local repository is also build-only.
sed -i '/^\[minelinux-local\]$/,/^$/d' "$AIROOTFS/etc/pacman.conf"

if grep -q 'archive.archlinux.org/repos' "$AIROOTFS/etc/pacman.conf"; then
    echo "The live pacman.conf is still pinned to the build snapshot." >&2
    exit 1
fi
if grep -q '^Server = file:///workspace/repo$' "$AIROOTFS/etc/pacman.conf"; then
    echo "The live pacman.conf still contains the temporary CI repository." >&2
    exit 1
fi
if [[ "$(grep -c '^Include = /etc/pacman.d/mirrorlist$' "$AIROOTFS/etc/pacman.conf")" -lt 3 ]]; then
    echo "The live pacman.conf must use the rolling mirrorlist for core, extra and multilib." >&2
    exit 1
fi

for repo in core extra multilib; do
    pacman-conf --config "$AIROOTFS/etc/pacman.conf" --repo-list | grep -Fxq "$repo" || {
        echo "The live system is missing the [$repo] repository." >&2
        exit 1
    }
done
if [[ -d "$AIROOTFS/var/lib/pacman/local" ]]; then
    pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" \
        --dbpath "$AIROOTFS/var/lib/pacman" -Q > "$OUT_DIR/PACKAGE-MANIFEST.txt"
else
    echo "Archiso did not retain the package database at the expected path." >&2
    exit 1
fi

mapfile -t isos < <(find "$OUT_DIR" -maxdepth 1 -type f -name '*.iso' -print)
[[ "${#isos[@]}" -eq 1 ]] || { echo "Expected exactly one ISO, found ${#isos[@]}" >&2; exit 1; }
ISO="${isos[0]}"
test -x "$AIROOTFS/usr/bin/mine-update" || {
    echo "Preinstalled mine-update command is missing from the live rootfs." >&2
    exit 1
}
grep -q '^\[multilib\]$' "$AIROOTFS/etc/pacman.conf" || {
    echo "The live system pacman.conf does not enable [multilib]." >&2
    exit 1
}
sha256sum "$ISO" > "$ISO.sha256"
sha256sum -c "$ISO.sha256"

command -v xorriso >/dev/null
xorriso -indev "$ISO" -report_el_torito plain > "$OUT_DIR/ELTORITO-REPORT.txt" 2>&1
grep -q 'El Torito' "$OUT_DIR/ELTORITO-REPORT.txt"
grep -q 'MineLinux' "$PROFILE/syslinux/archiso_sys-linux.cfg" 2>/dev/null || \
    grep -Rqs 'MineLinux' "$PROFILE/syslinux" "$PROFILE/efiboot"

# Installer must not be shipped or advertised in this pre-installer image.
# Match package names as exact tokens. The upstream Archiso "install medium"
# wording is not an installer menu option; only a dedicated MineLinux install
# action or installer frontend/package must be rejected.
if grep -Eq '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64"; then
    echo "Installer package unexpectedly present in packages.x86_64:" >&2
    grep -En '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64" >&2
    exit 1
fi
if grep -RniE '^[[:space:]]*(menu[[:space:]]+label|label|title)[[:space:]].*([Ii]nstall[[:space:]]+MineLinux|[Cc]alamares)' \
    "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "Installer boot-menu entry unexpectedly present." >&2
    exit 1
fi
if grep -Rni 'install MineLinux' "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "The pre-installer boot menu still advertises an unavailable installer." >&2
    exit 1
fi

printf 'ISO: %s\n' "$ISO"
printf 'SHA256: %s\n' "$(cut -d' ' -f1 "$ISO.sha256")"
 "$AIROOTFS/etc/pacman.conf"; then
    echo "The live pacman.conf still contains the temporary CI repository." >&2
    exit 1
fi
if [[ "$(grep -c '^Include = /etc/pacman.d/mirrorlistfor repo in core extra multilib; do
    pacman-conf --config "$AIROOTFS/etc/pacman.conf" --repo-list | grep -Fxq "$repo" || {
        echo "The live system is missing the [$repo] repository." >&2
        exit 1
    }
done
if [[ -d "$AIROOTFS/var/lib/pacman/local" ]]; then
    pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" \
        --dbpath "$AIROOTFS/var/lib/pacman" -Q > "$OUT_DIR/PACKAGE-MANIFEST.txt"
else
    echo "Archiso did not retain the package database at the expected path." >&2
    exit 1
fi

mapfile -t isos < <(find "$OUT_DIR" -maxdepth 1 -type f -name '*.iso' -print)
[[ "${#isos[@]}" -eq 1 ]] || { echo "Expected exactly one ISO, found ${#isos[@]}" >&2; exit 1; }
ISO="${isos[0]}"
test -x "$AIROOTFS/usr/bin/mine-update" || {
    echo "Preinstalled mine-update command is missing from the live rootfs." >&2
    exit 1
}
grep -q '^\[multilib\]$' "$AIROOTFS/etc/pacman.conf" || {
    echo "The live system pacman.conf does not enable [multilib]." >&2
    exit 1
}
sha256sum "$ISO" > "$ISO.sha256"
sha256sum -c "$ISO.sha256"

command -v xorriso >/dev/null
xorriso -indev "$ISO" -report_el_torito plain > "$OUT_DIR/ELTORITO-REPORT.txt" 2>&1
grep -q 'El Torito' "$OUT_DIR/ELTORITO-REPORT.txt"
grep -q 'MineLinux' "$PROFILE/syslinux/archiso_sys-linux.cfg" 2>/dev/null || \
    grep -Rqs 'MineLinux' "$PROFILE/syslinux" "$PROFILE/efiboot"

# Installer must not be shipped or advertised in this pre-installer image.
# Match package names as exact tokens. The upstream Archiso "install medium"
# wording is not an installer menu option; only a dedicated MineLinux install
# action or installer frontend/package must be rejected.
if grep -Eq '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64"; then
    echo "Installer package unexpectedly present in packages.x86_64:" >&2
    grep -En '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64" >&2
    exit 1
fi
if grep -RniE '^[[:space:]]*(menu[[:space:]]+label|label|title)[[:space:]].*([Ii]nstall[[:space:]]+MineLinux|[Cc]alamares)' \
    "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "Installer boot-menu entry unexpectedly present." >&2
    exit 1
fi

printf 'ISO: %s\n' "$ISO"
printf 'SHA256: %s\n' "$(cut -d' ' -f1 "$ISO.sha256")"
 "$AIROOTFS/etc/pacman.conf")" -lt 3 ]]; then
    echo "The live pacman.conf must use the rolling mirrorlist for core, extra and multilib." >&2
    exit 1
fi
for repo in core extra multilib; do
    pacman-conf --config "$AIROOTFS/etc/pacman.conf" --repo-list | grep -Fxq "$repo" || {
        echo "The live system is missing the [$repo] repository." >&2
        exit 1
    }
done
if [[ -d "$AIROOTFS/var/lib/pacman/local" ]]; then
    pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" \
        --dbpath "$AIROOTFS/var/lib/pacman" -Q > "$OUT_DIR/PACKAGE-MANIFEST.txt"
else
    echo "Archiso did not retain the package database at the expected path." >&2
    exit 1
fi

mapfile -t isos < <(find "$OUT_DIR" -maxdepth 1 -type f -name '*.iso' -print)
[[ "${#isos[@]}" -eq 1 ]] || { echo "Expected exactly one ISO, found ${#isos[@]}" >&2; exit 1; }
ISO="${isos[0]}"
test -x "$AIROOTFS/usr/bin/mine-update" || {
    echo "Preinstalled mine-update command is missing from the live rootfs." >&2
    exit 1
}
grep -q '^\[multilib\]$' "$AIROOTFS/etc/pacman.conf" || {
    echo "The live system pacman.conf does not enable [multilib]." >&2
    exit 1
}
sha256sum "$ISO" > "$ISO.sha256"
sha256sum -c "$ISO.sha256"

command -v xorriso >/dev/null
xorriso -indev "$ISO" -report_el_torito plain > "$OUT_DIR/ELTORITO-REPORT.txt" 2>&1
grep -q 'El Torito' "$OUT_DIR/ELTORITO-REPORT.txt"
grep -q 'MineLinux' "$PROFILE/syslinux/archiso_sys-linux.cfg" 2>/dev/null || \
    grep -Rqs 'MineLinux' "$PROFILE/syslinux" "$PROFILE/efiboot"

# Installer must not be shipped or advertised in this pre-installer image.
# Match package names as exact tokens. The upstream Archiso "install medium"
# wording is not an installer menu option; only a dedicated MineLinux install
# action or installer frontend/package must be rejected.
if grep -Eq '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64"; then
    echo "Installer package unexpectedly present in packages.x86_64:" >&2
    grep -En '^[[:space:]]*(archinstall|calamares)[[:space:]]*$' "$PROFILE/packages.x86_64" >&2
    exit 1
fi
if grep -RniE '^[[:space:]]*(menu[[:space:]]+label|label|title)[[:space:]].*([Ii]nstall[[:space:]]+MineLinux|[Cc]alamares)' \
    "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "Installer boot-menu entry unexpectedly present." >&2
    exit 1
fi

printf 'ISO: %s\n' "$ISO"
printf 'SHA256: %s\n' "$(cut -d' ' -f1 "$ISO.sha256")"
