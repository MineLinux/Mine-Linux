#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
source_root="$tmp/source"
mkdir -p "$source_root/iso"
cp "$ROOT/iso/build-inputs.env" "$source_root/iso/build-inputs.env"
if SOURCE_ROOT="$source_root" ROOT="$source_root/nested-build" SOURCE_DATE_EPOCH=1 \
    bash "$ROOT/iso/build-iso.sh" >"$tmp/stdout" 2>"$tmp/stderr"; then
    echo "Unsafe custom build root inside source tree was accepted." >&2
    exit 1
fi
grep -Fq "A custom ROOT inside the source tree is unsafe" "$tmp/stderr"
test ! -e "$source_root/nested-build/.minelinux-build"
echo "MineLinux configurable ISO build path safety checks passed."
