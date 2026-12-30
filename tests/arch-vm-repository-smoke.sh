#!/usr/bin/env bash
# Run only inside a disposable Arch Linux VM with MLR configured and its
# independently verified signing key trusted by pacman.
set -euo pipefail

package="${MLR_TEST_PACKAGE:-minede}"
repo_name="${MLR_PACMAN_REPO:-mine-linux}"
expected_version="${MLR_EXPECTED_VERSION:-}"

if [[ $EUID -ne 0 ]]; then
  echo "Run this smoke test as root inside the disposable Arch VM." >&2
  exit 1
fi
if ! grep -Eq "^\[$repo_name\]$" /etc/pacman.conf; then
  echo "Repository [$repo_name] is missing from /etc/pacman.conf." >&2
  exit 1
fi
if grep -Eq 'SigLevel[[:space:]]*=.*(Never|TrustAll)' /etc/pacman.conf; then
  echo "Unsafe pacman signature override found; refusing to test." >&2
  exit 1
fi

echo "== Sync signed MLR database =="
pacman -Syy --noconfirm

echo "== Install $package from MLR =="
pacman -S --noconfirm --needed "$package"
pacman -Q "$package"

installed_before="$(pacman -Q "$package" | awk '{print $2}')"
echo "Installed version before update: $installed_before"

echo "== Apply full system update with MLR enabled =="
pacman -Syu --noconfirm

installed_after="$(pacman -Q "$package" | awk '{print $2}')"
echo "Installed version after update: $installed_after"

if [[ -n "$expected_version" && "$installed_after" != "$expected_version" ]]; then
  echo "Expected $package version $expected_version, got $installed_after." >&2
  exit 1
fi

echo "== Verify package integrity =="
pacman -Qkk "$package"

echo "== Remove test package =="
pacman -Rns --noconfirm "$package"

if pacman -Q "$package" >/dev/null 2>&1; then
  echo "$package is still installed after removal." >&2
  exit 1
fi

echo "MLR Arch VM smoke test passed. Record VM image, repository commit, package versions and pacman logs."
