#!/usr/bin/env bash
set -euo pipefail
repo_file="${1:-/etc/pacman.conf}"
grep -q '^\[mine-linux\]$' "$repo_file" || {
  echo "MineLinux stable repository is not configured in $repo_file" >&2
  exit 1
}
grep -Eq '^SigLevel[[:space:]]*=[[:space:]]*Required' "$repo_file" || {
  echo "MineLinux repository must require package signatures" >&2
  exit 1
}
if grep -Eq 'SigLevel[[:space:]]*=.*(Never|TrustAll)' "$repo_file"; then
  echo "Unsafe pacman signature policy detected" >&2
  exit 1
fi
echo "MineLinux repository configuration checks passed."
