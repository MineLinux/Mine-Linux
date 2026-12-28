#!/usr/bin/env bash
set -Eeuo pipefail

# Archiso invokes this hook after pacstrap has installed all packages.
# Modify the package-owned os-release file only after pacman has completed,
# preserving Archiso's IMAGE_ID and IMAGE_VERSION metadata.
sed -i \
  -e 's/^NAME=.*/NAME="MineLinux"/' \
  -e 's/^PRETTY_NAME=.*/PRETTY_NAME="MineLinux"/' \
  -e 's/^ID=.*/ID=minelinux/' \
  -e 's/^ID_LIKE=.*/ID_LIKE=arch/' \
  /usr/lib/os-release
