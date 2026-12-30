#!/usr/bin/env bash
set -euo pipefail

repo_file="${1:-/etc/pacman.conf}"
grep -q '^\[mine-linux\]$' "$repo_file" || {
  echo "MineLinux stable repository is not configured in $repo_file" >&2
  exit 1
}
grep -Eq '^SigLevel[[:space:]]*=[[:space:]]*Required([[:space:]]|$)' "$repo_file" || {
  echo "MineLinux repository must require package signatures" >&2
  exit 1
}
if grep -Eq 'SigLevel[[:space:]]*=.*(Never|TrustAll)' "$repo_file"; then
  echo "Unsafe pacman signature policy detected" >&2
  exit 1
fi
grep -Eq '^Server[[:space:]]*=.*MineLinux-Repository/stable/\$arch' "$repo_file" || {
  echo "MineLinux stable repository must use the dedicated MLR endpoint" >&2
  exit 1
}
echo "MineLinux repository configuration checks passed."
