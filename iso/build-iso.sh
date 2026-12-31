SOURCE_ROOT="${SOURCE_ROOT:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)}"
SOURCE_ROOT="$(realpath -e -- "$SOURCE_ROOT")"
ROOT="${ROOT:-$SOURCE_ROOT}"
mkdir -p -- "$ROOT"
ROOT="$(realpath -e -- "$ROOT")"
if [[ "$ROOT" == "/" || "$ROOT" == "$HOME" ]]; then echo "ROOT must not be / or the home directory." >&2; exit 1; fi
INPUTS="$SOURCE_ROOT/iso/build-inputs.env"
test -s "$INPUTS" || { echo "Missing ISO build inputs: $INPUTS" >&2; exit 1; }
CONTAINER_DIGEST_FROM_ENV="${ARCH_CONTAINER_IMAGE_DIGEST:-}"
source "$INPUTS"
ARCH_CONTAINER_IMAGE_DIGEST="${CONTAINER_DIGEST_FROM_ENV:-$ARCH_CONTAINER_IMAGE_DIGEST}"
[[ "${ARCH_REPO_SNAPSHOT:-}" =~ ^[0-9]{4}/[0-9]{2}/[0-9]{2}$ ]] || { echo "Invalid ARCH_REPO_SNAPSHOT" >&2; exit 1; }
[[ "${ARCHISO_COMMIT:-}" =~ ^[0-9a-f]{40}$ ]] || { echo "Invalid ARCHISO_COMMIT" >&2; exit 1; }
[[ -n "${ARCHISO_PACKAGE_VERSION:-}" ]] || { echo "Missing ARCHISO_PACKAGE_VERSION" >&2; exit 1; }
[[ "${SOURCE_DATE_EPOCH:-}" =~ ^[0-9]+$ ]] || { echo "SOURCE_DATE_EPOCH must come from the exact source commit." >&2; exit 1; }
BUILD_ROOT="$ROOT/.minelinux-build"
UPSTREAM_ARCHIVE="$BUILD_ROOT/archiso-upstream.tar.gz"
UPSTREAM_DIR="$BUILD_ROOT/archiso-upstream"
PROFILE="$BUILD_ROOT/profile"
REPO_DIR="$BUILD_ROOT/repo"
OUT_DIR="$BUILD_ROOT/out"
WORK_DIR="$BUILD_ROOT/work"
if [[ "$ROOT" != "$SOURCE_ROOT" ]]; then
    case "$ROOT/" in
        "$SOURCE_ROOT/"*)
            echo "A custom ROOT inside the source tree is unsafe; use the default ROOT or a separate directory." >&2
            exit 1
            ;;
    esac
fi
case "$BUILD_ROOT/" in
    "$SOURCE_ROOT/desktop/"*|"$SOURCE_ROOT/iso/"*)
        echo "Build directory overlaps protected source subdirectories." >&2
        exit 1
        ;;
esac
rm -rf -- "$BUILD_ROOT"
mkdir -p -- "$UPSTREAM_DIR" "$REPO_DIR" "$OUT_DIR" "$WORK_DIR"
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

# Rebrand the upstream live-media boot entries. Archiso's stock "install
# medium" wording describes its installer-focused ISO and must not appear in
# MineLinux's pre-installer live image.
sed -i \
    -e 's/Arch Linux install medium/MineLinux Live Environment/g' \
    -e 's/It allows you to install Arch Linux or perform system maintenance./Start the MineLinux live environment or perform system maintenance./g' \
    -e 's/It allows you to install Arch Linux or perform system maintenance with speech feedback./Start the MineLinux live environment or perform system maintenance with speech feedback./g' \
    "$PROFILE"/syslinux/*.cfg
for entry in "$PROFILE"/efiboot/loader/entries/*.conf; do
    [[ -f "$entry" ]] || continue
    sed -i 's/Arch Linux install medium/MineLinux Live Environment/g' "$entry"
done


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
pacman-mirrorlist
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
kbd
ttf-dejavu
noto-fonts
# Broad hardware support: the linux-firmware meta package installs the
# standard vendor firmware set; optional server/SoC firmware is included too.
linux-firmware
linux-firmware-liquidio
linux-firmware-marvell
linux-firmware-mellanox
linux-firmware-nfp
linux-firmware-qcom
linux-firmware-qlogic
sof-firmware
amd-ucode
intel-ucode
PACKAGES

# Build the project's local package repository. Trust applies only to this
# ephemeral CI-local repository; official Arch repositories remain signed.
shopt -s nullglob
PACKAGE_INPUTS=("$SOURCE_ROOT"/desktop/minelinux-shell-*.pkg.tar.*)
if [[ "${#PACKAGE_INPUTS[@]}" -ne 1 || "${PACKAGE_INPUTS[0]}" == *debug* ]]; then
    printf "Expected exactly one non-debug MineLinux shell package; found %s.\n" "${#PACKAGE_INPUTS[@]}" >&2
    printf "%s\n" "${PACKAGE_INPUTS[@]}" >&2
    exit 1
fi
PACKAGE_SOURCE="${PACKAGE_INPUTS[0]}"
PACKAGE_NAME="$(basename -- "$PACKAGE_SOURCE")"
cp -- "$PACKAGE_SOURCE" "$REPO_DIR/$PACKAGE_NAME"
PACKAGE_SHA256="$(sha256sum "$REPO_DIR/$PACKAGE_NAME" | cut -c1-64)"
PACKAGE_INFO="$(pacman -Qp --info "$REPO_DIR/$PACKAGE_NAME")"
grep -q "^Name *: minelinux-shell$" <<< "$PACKAGE_INFO" || { echo "Unexpected package name in $PACKAGE_NAME" >&2; exit 1; }
repo-add "$REPO_DIR/minelinux-local.db.tar.gz" "$REPO_DIR/$PACKAGE_NAME"
sed -i "s|^Include = /etc/pacman.d/mirrorlist$|Server = https://archive.archlinux.org/repos/$ARCH_REPO_SNAPSHOT/\$repo/os/\$arch|" \
    "$PROFILE/pacman.conf"
# The archive host can throttle large package batches. Disable pacman's
# low-speed cutoff and limit parallel transfers for this pinned build only.
sed -i '/^\[options\]/a ParallelDownloads = 2' "$PROFILE/pacman.conf"
sed -i '/^\[options\]/a DisableDownloadTimeout' "$PROFILE/pacman.conf"
awk -v server="file://$REPO_DIR" '
    $0 == "[core]" { print "[minelinux-local]"; print "SigLevel = Optional TrustAll"; print "Server = " server; print "" }
    { print }
' "$PROFILE/pacman.conf" > "$PROFILE/pacman.conf.tmp"
mv "$PROFILE/pacman.conf.tmp" "$PROFILE/pacman.conf"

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

cp -a "$SOURCE_ROOT/iso/overlay/airootfs/." "$PROFILE/airootfs/"

# Install the runtime pacman configuration into the live-root overlay BEFORE
# mkarchiso snapshots the root filesystem into the ISO.
install -d -m 0755 "$PROFILE/airootfs/etc"
cp /etc/pacman.conf "$PROFILE/airootfs/etc/pacman.conf"
sed -i -e '/^DisableDownloadTimeout$/d' -e '/^ParallelDownloads = 2$/d' \
    "$PROFILE/airootfs/etc/pacman.conf"
awk '/^Server = https:\/\/archive\.archlinux\.org\/repos\// { print "Include = /etc/pacman.d/mirrorlist"; next } { print }' \
    "$PROFILE/airootfs/etc/pacman.conf" > "$PROFILE/airootfs/etc/pacman.conf.tmp"
mv "$PROFILE/airootfs/etc/pacman.conf.tmp" "$PROFILE/airootfs/etc/pacman.conf"
if grep -q 'archive.archlinux.org/repos' "$PROFILE/airootfs/etc/pacman.conf"; then
    echo "Runtime pacman.conf still contains the build snapshot URL." >&2
    exit 1
fi
# Verify the exact runtime repository set and mirrorlist package before mkarchiso.
RUNTIME_REPOS="$(pacman-conf --config "$PROFILE/airootfs/etc/pacman.conf" --repo-list)"
for repo in core extra multilib; do
    grep -Fxq "$repo" <<< "$RUNTIME_REPOS" || {
        echo "Runtime pacman configuration does not expose [$repo]." >&2
        exit 1
    }
done
grep -qx 'pacman-mirrorlist' "$PROFILE/packages.x86_64" || {
    echo "pacman-mirrorlist must be installed in the live image." >&2
    exit 1
}

for repo in core extra multilib; do
    awk -v section="[$repo]" '
        $0 == section { found=1; next }
        /^\[/ { if (found) exit }
        found && $0 == "Include = /etc/pacman.d/mirrorlist" { valid=1 }
        END { exit !(found && valid) }
    ' "$PROFILE/airootfs/etc/pacman.conf" || {
        echo "Runtime pacman.conf is missing rolling repository [$repo]." >&2
        exit 1
    }
done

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
# Register SDDM using the standard systemd display-manager alias.
ln -sfn /usr/lib/systemd/system/sddm.service \
    "$PROFILE/airootfs/etc/systemd/system/display-manager.service"
ln -sfn /etc/systemd/system/display-manager.service \
    "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/display-manager.service"
ln -sfn /usr/lib/systemd/system/sddm.service \
    "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/sddm.service"

test -L "$PROFILE/airootfs/etc/systemd/system/display-manager.service" || {
    echo "The live image is missing display-manager.service." >&2
    exit 1
}
test "$(readlink "$PROFILE/airootfs/etc/systemd/system/display-manager.service")" = "/usr/lib/systemd/system/sddm.service" || {
    echo "display-manager.service does not resolve to SDDM." >&2
    exit 1
}
test -L "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/display-manager.service" || {
    echo "graphical.target does not enable display-manager.service." >&2
    exit 1
}

test -L "$PROFILE/airootfs/etc/systemd/system/display-manager.service" || {
    echo "The live image is missing display-manager.service." >&2
    exit 1
}
test "$(readlink "$PROFILE/airootfs/etc/systemd/system/display-manager.service")" = "/usr/lib/systemd/system/sddm.service" || {
    echo "display-manager.service does not resolve to SDDM." >&2
    exit 1
}
test -L "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/display-manager.service" || {
    echo "graphical.target does not enable display-manager.service." >&2
    exit 1
}

ln -sfn /usr/lib/systemd/system/NetworkManager.service \
    "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/bluetooth.service \
    "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/bluetooth.service"
ln -sfn /usr/lib/systemd/system/polkit.service \
    "$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/polkit.service"
ln -sfn /etc/systemd/system/minelinux-live-healthcheck.service \
    "$PROFILE/airootfs/etc/systemd/system/graphical.target.wants/minelinux-live-healthcheck.service"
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
    printf 'Firmware packages: linux-firmware (default vendor set), liquidio, marvell, mellanox, nfp, qcom, qlogic, sof-firmware, amd-ucode, intel-ucode\n'
    printf 'MineLinux package: %s\n' "$PACKAGE_NAME"
    printf 'MineLinux package SHA256: %s\n' "$PACKAGE_SHA256"
    printf 'Arch container image digest: %s\n' "${ARCH_CONTAINER_IMAGE_DIGEST:-not-recorded}"
} > "$OUT_DIR/BUILD-MANIFEST.txt"

mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$PROFILE"

AIROOTFS="$WORK_DIR/x86_64/airootfs"
test -f "$AIROOTFS/etc/os-release" || {
    echo "The live image is missing /etc/os-release." >&2
    exit 1
}
if [[ -L "$AIROOTFS/etc/os-release" ]] || ! grep -Fq 'PRETTY_NAME="MineLinux Live Environment"' "$AIROOTFS/etc/os-release"; then
    echo "The generated live rootfs does not contain the MineLinux os-release identity as a regular file." >&2
    exit 1
fi

# Validate the generated live filesystem only. Do not modify it after mkarchiso
# has produced the bootable ISO.
if ! cmp -s "$PROFILE/airootfs/etc/pacman.conf" "$AIROOTFS/etc/pacman.conf"; then
    echo "The generated live rootfs pacman.conf differs from the approved runtime configuration." >&2
    diff -u "$PROFILE/airootfs/etc/pacman.conf" "$AIROOTFS/etc/pacman.conf" || true
    exit 1
fi
for repo in core extra multilib; do
    awk -v section="[$repo]" '
        $0 == section { found=1; next }
        /^\[/ { if (found) exit }
        found && $0 == "Include = /etc/pacman.d/mirrorlist" { valid=1 }
        END { exit !(found && valid) }
    ' "$AIROOTFS/etc/pacman.conf" || {
        echo "The live system is missing rolling repository [$repo]." >&2
        exit 1
    }
done
test -s "$AIROOTFS/etc/pacman.d/mirrorlist" || {
    echo "The live system mirrorlist is missing or empty." >&2
    exit 1
}
if ! awk "/^[[:space:]]*Server[[:space:]]*=[[:space:]]*https:\/\// { found=1 } END { exit !found }" "$AIROOTFS/etc/pacman.d/mirrorlist"; then
    echo "The live system mirrorlist has no active HTTPS Server entry." >&2
    exit 1
fi
if ! grep -Eq '^Server[[:space:]]*=[[:space:]]*https://[^[:space:]]+/\$repo/os/\$arch/?$' "$AIROOTFS/etc/pacman.d/mirrorlist"; then
    echo "The live mirrorlist has no valid Arch repository Server template." >&2
    exit 1
fi
MIRROR_PROBE_URL="https://geo.mirror.pkgbuild.com/core/os/x86_64/core.db"
curl --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 30 --fail --silent --show-error --head "$MIRROR_PROBE_URL" >/dev/null
if grep -q "archive.archlinux.org/repos" "$AIROOTFS/etc/pacman.conf" || grep -Fq "file://$REPO_DIR" "$AIROOTFS/etc/pacman.conf"; then
    echo "A build-only repository URL leaked into the live rootfs." >&2
    exit 1
fi

if [[ -d "$AIROOTFS/var/lib/pacman/local" ]]; then
    pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" \
        --dbpath "$AIROOTFS/var/lib/pacman" -Q > "$OUT_DIR/PACKAGE-MANIFEST.txt"
else
    echo "Archiso did not retain the package database at the expected path." >&2
    exit 1
fi
BUILT_PACKAGE_ID="$(pacman -Qp "$REPO_DIR/$PACKAGE_NAME")"
INSTALLED_PACKAGE_ID="$(pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" --dbpath "$AIROOTFS/var/lib/pacman" -Q minelinux-shell)"
[[ "$INSTALLED_PACKAGE_ID" == "$BUILT_PACKAGE_ID" ]] || {
    echo "The live rootfs MineLinux package does not match the exact validated build artifact." >&2
    printf "Built: %s\\nInstalled: %s\\n" "$BUILT_PACKAGE_ID" "$INSTALLED_PACKAGE_ID" >&2
    exit 1
}
test -x "$AIROOTFS/usr/lib/minelinux/apply-welcome-settings" || {
    echo "Mine Welcome system settings helper is missing from the live rootfs." >&2
    exit 1
}
test -s "$AIROOTFS/usr/share/polkit-1/actions/org.minelinux.apply-welcome-settings.policy" || {
    echo "Mine Welcome PolicyKit action is missing from the live rootfs." >&2
    exit 1
}

ISO="$(find "$OUT_DIR" -maxdepth 1 -type f -name "*.iso" -print -quit)"
test -n "$ISO" || { echo "No ISO was generated." >&2; exit 1; }
if [[ -n "$(find "$OUT_DIR" -maxdepth 1 -type f -name "*.iso" -print | sed -n "2p")" ]]; then
    echo "Expected exactly one ISO in the output directory." >&2
    exit 1
fi

test -x "$AIROOTFS/usr/bin/mine-update" || {
    echo "Preinstalled mine-update command is missing from the live rootfs." >&2
    exit 1
}

(cd "$OUT_DIR" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256")
(cd "$OUT_DIR" && sha256sum -c "$(basename "$ISO").sha256")

command -v xorriso >/dev/null
xorriso -indev "$ISO" -report_el_torito plain > "$OUT_DIR/ELTORITO-REPORT.txt" 2>&1
grep -q "El Torito" "$OUT_DIR/ELTORITO-REPORT.txt"
grep -q "MineLinux" "$PROFILE/syslinux/archiso_sys-linux.cfg" 2>/dev/null || \
    grep -Rqs "MineLinux" "$PROFILE/syslinux" "$PROFILE/efiboot"

# Installer must not be shipped or advertised in this pre-installer image.
if grep -Eq "^[[:space:]]*(archinstall|calamares)[[:space:]]*$" "$PROFILE/packages.x86_64"; then
    echo "Installer package unexpectedly present in packages.x86_64:" >&2
    grep -En "^[[:space:]]*(archinstall|calamares)[[:space:]]*$" "$PROFILE/packages.x86_64" >&2
    exit 1
fi
# Inspect only actual boot-menu directive lines, not explanatory help text.
if grep -RniE "^[[:space:]]*(MENU[[:space:]]+LABEL|title)[[:space:]].*(install|calamares)" "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "Installer-related boot-menu entry unexpectedly present." >&2
    exit 1
fi
if grep -RniE "^[[:space:]]*(MENU[[:space:]]+LABEL|title)[[:space:]].*MineLinux Live Environment" "$PROFILE/syslinux" "$PROFILE/efiboot" | grep -qi "install"; then
    echo "MineLinux live boot entry is incorrectly labelled as an installer." >&2
    exit 1
fi

printf "ISO: %s\\n" "$ISO"
printf "SHA256: %s\\n" "$(cut -d" " -f1 "$ISO.sha256")"
 "$AIROOTFS/etc/os-release"; then
    echo "The live image does not have the MineLinux /etc/os-release override." >&2
    exit 1
fi

test -f "$AIROOTFS/etc/pacman.conf" || {
    echo "Archiso did not place pacman.conf in the live root filesystem." >&2
    exit 1
}

# Validate the generated live filesystem only. Do not modify it after mkarchiso
# has produced the bootable ISO.
if ! cmp -s "$PROFILE/airootfs/etc/pacman.conf" "$AIROOTFS/etc/pacman.conf"; then
    echo "The generated live rootfs pacman.conf differs from the approved runtime configuration." >&2
    diff -u "$PROFILE/airootfs/etc/pacman.conf" "$AIROOTFS/etc/pacman.conf" || true
    exit 1
fi
for repo in core extra multilib; do
    awk -v section="[$repo]" '
        $0 == section { found=1; next }
        /^\[/ { if (found) exit }
        found && $0 == "Include = /etc/pacman.d/mirrorlist" { valid=1 }
        END { exit !(found && valid) }
    ' "$AIROOTFS/etc/pacman.conf" || {
        echo "The live system is missing rolling repository [$repo]." >&2
        exit 1
    }
done
test -s "$AIROOTFS/etc/pacman.d/mirrorlist" || {
    echo "The live system mirrorlist is missing or empty." >&2
    exit 1
}
if ! awk "/^[[:space:]]*Server[[:space:]]*=[[:space:]]*https:\/\// { found=1 } END { exit !found }" "$AIROOTFS/etc/pacman.d/mirrorlist"; then
    echo "The live system mirrorlist has no active HTTPS Server entry." >&2
    exit 1
fi
if ! grep -Eq '^Server[[:space:]]*=[[:space:]]*https://[^[:space:]]+/\$repo/os/\$arch/?$' "$AIROOTFS/etc/pacman.d/mirrorlist"; then
    echo "The live mirrorlist has no valid Arch repository Server template." >&2
    exit 1
fi
MIRROR_PROBE_URL="https://geo.mirror.pkgbuild.com/core/os/x86_64/core.db"
curl --retry 3 --retry-delay 2 --connect-timeout 10 --max-time 30 --fail --silent --show-error --head "$MIRROR_PROBE_URL" >/dev/null
if grep -q "archive.archlinux.org/repos" "$AIROOTFS/etc/pacman.conf" || grep -Fq "file://$REPO_DIR" "$AIROOTFS/etc/pacman.conf"; then
    echo "A build-only repository URL leaked into the live rootfs." >&2
    exit 1
fi

if [[ -d "$AIROOTFS/var/lib/pacman/local" ]]; then
    pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" \
        --dbpath "$AIROOTFS/var/lib/pacman" -Q > "$OUT_DIR/PACKAGE-MANIFEST.txt"
else
    echo "Archiso did not retain the package database at the expected path." >&2
    exit 1
fi
BUILT_PACKAGE_ID="$(pacman -Qp "$REPO_DIR/$PACKAGE_NAME")"
INSTALLED_PACKAGE_ID="$(pacman --config "$AIROOTFS/etc/pacman.conf" --root "$AIROOTFS" --dbpath "$AIROOTFS/var/lib/pacman" -Q minelinux-shell)"
[[ "$INSTALLED_PACKAGE_ID" == "$BUILT_PACKAGE_ID" ]] || {
    echo "The live rootfs MineLinux package does not match the exact validated build artifact." >&2
    printf "Built: %s\\nInstalled: %s\\n" "$BUILT_PACKAGE_ID" "$INSTALLED_PACKAGE_ID" >&2
    exit 1
}
test -x "$AIROOTFS/usr/lib/minelinux/apply-welcome-settings" || {
    echo "Mine Welcome system settings helper is missing from the live rootfs." >&2
    exit 1
}
test -s "$AIROOTFS/usr/share/polkit-1/actions/org.minelinux.apply-welcome-settings.policy" || {
    echo "Mine Welcome PolicyKit action is missing from the live rootfs." >&2
    exit 1
}

ISO="$(find "$OUT_DIR" -maxdepth 1 -type f -name "*.iso" -print -quit)"
test -n "$ISO" || { echo "No ISO was generated." >&2; exit 1; }
if [[ -n "$(find "$OUT_DIR" -maxdepth 1 -type f -name "*.iso" -print | sed -n "2p")" ]]; then
    echo "Expected exactly one ISO in the output directory." >&2
    exit 1
fi

test -x "$AIROOTFS/usr/bin/mine-update" || {
    echo "Preinstalled mine-update command is missing from the live rootfs." >&2
    exit 1
}

(cd "$OUT_DIR" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256")
(cd "$OUT_DIR" && sha256sum -c "$(basename "$ISO").sha256")

command -v xorriso >/dev/null
xorriso -indev "$ISO" -report_el_torito plain > "$OUT_DIR/ELTORITO-REPORT.txt" 2>&1
grep -q "El Torito" "$OUT_DIR/ELTORITO-REPORT.txt"
grep -q "MineLinux" "$PROFILE/syslinux/archiso_sys-linux.cfg" 2>/dev/null || \
    grep -Rqs "MineLinux" "$PROFILE/syslinux" "$PROFILE/efiboot"

# Installer must not be shipped or advertised in this pre-installer image.
if grep -Eq "^[[:space:]]*(archinstall|calamares)[[:space:]]*$" "$PROFILE/packages.x86_64"; then
    echo "Installer package unexpectedly present in packages.x86_64:" >&2
    grep -En "^[[:space:]]*(archinstall|calamares)[[:space:]]*$" "$PROFILE/packages.x86_64" >&2
    exit 1
fi
# Inspect only actual boot-menu directive lines, not explanatory help text.
if grep -RniE "^[[:space:]]*(MENU[[:space:]]+LABEL|title)[[:space:]].*(install|calamares)" "$PROFILE/syslinux" "$PROFILE/efiboot"; then
    echo "Installer-related boot-menu entry unexpectedly present." >&2
    exit 1
fi
if grep -RniE "^[[:space:]]*(MENU[[:space:]]+LABEL|title)[[:space:]].*MineLinux Live Environment" "$PROFILE/syslinux" "$PROFILE/efiboot" | grep -qi "install"; then
    echo "MineLinux live boot entry is incorrectly labelled as an installer." >&2
    exit 1
fi

printf "ISO: %s\\n" "$ISO"
printf "SHA256: %s\\n" "$(cut -d" " -f1 "$ISO.sha256")"
