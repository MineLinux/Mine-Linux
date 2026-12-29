#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
ISO="${1:-}"
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
[[ -n "$ISO" && -f "$ISO" ]] || die "Usage: $0 path/to/minelinux.iso"
command -v xorriso >/dev/null 2>&1 || die "xorriso is required."
command -v unsquashfs >/dev/null 2>&1 || die "squashfs-tools (unsquashfs) is required."
command -v docker >/dev/null 2>&1 || die "Docker is required for isolated package database/network checks."
ISO="$(realpath "$ISO")"
CHECKSUM="$ISO.sha256"
[[ -f "$CHECKSUM" ]] || die "ISO checksum file is missing: $CHECKSUM"
(cd "$(dirname "$ISO")" && sha256sum -c "$(basename "$CHECKSUM")")

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SQUASHFS="$TMP/airootfs.sfs"
ROOTFS="$TMP/rootfs"
mkdir -p "$ROOTFS"
xorriso -osirrox on -indev "$ISO" -extract /arch/x86_64/airootfs.sfs "$SQUASHFS" >/dev/null 2>&1 ||
  die "Could not extract /arch/x86_64/airootfs.sfs from ISO."
unsquashfs -no-progress -d "$ROOTFS" "$SQUASHFS" >/dev/null

PACMAN_CONF="$ROOTFS/etc/pacman.conf"
[[ -s "$PACMAN_CONF" ]] || die "ISO root filesystem has no /etc/pacman.conf."
for repo in core extra multilib; do
  grep -Eq "^[[:space:]]*\[$repo\][[:space:]]*$" "$PACMAN_CONF" ||
    die "ISO pacman.conf is missing active [$repo] repository."
done

[[ -x "$ROOTFS/usr/bin/mine-update" ]] || die "mine-update is missing or not executable."
bash -n "$ROOTFS/usr/bin/mine-update"
"$ROOTFS/usr/bin/mine-update" --version | grep -q '^mine-update '

docker run --rm --privileged -v "$ROOTFS:/mnt/rootfs" archlinux:base-devel bash -euc '
  root=/mnt/rootfs
  cp -L /etc/resolv.conf "$root/etc/resolv.conf"
  repos="$(chroot "$root" pacman-conf --config /etc/pacman.conf --repo-list)"
  for repo in core extra multilib; do
    printf "%s\n" "$repos" | grep -Fxq "$repo" || {
      echo "pacman-conf did not activate [$repo]" >&2
      exit 1
    }
  done
  chroot "$root" pacman -Q pacman pacman-contrib sudo
  chroot "$root" /usr/bin/bash -c "command -v checkupdates"
  chroot "$root" pacman -Sy --noconfirm
  chroot "$root" pacman -Ss firefox | grep -q "extra/firefox"

  # Exercise the updater upgrade path with a harmless sudo shim. This verifies
  # the exact full-upgrade command without changing packages in the extracted ISO.
  mkdir -p "$root/tmp/mine-update-test-bin"
  cat > "$root/tmp/mine-update-test-bin/sudo" <<'SH'
#!/bin/sh
printf "%s\n" "$@" > /tmp/mine-update-test-args
SH
  chmod 0755 "$root/tmp/mine-update-test-bin/sudo"
  chroot "$root" env PATH=/tmp/mine-update-test-bin:/usr/bin:/bin mine-update upgrade
  printf "pacman\n-Syu\n" > "$root/tmp/mine-update-expected"
  cmp "$root/tmp/mine-update-expected" "$root/tmp/mine-update-test-args"
'
printf 'PASS: ISO checksum, pacman repositories, pacman packages, repository sync/search, and Mine Update command routing.\n'
