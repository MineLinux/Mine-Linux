#!/usr/bin/env bash
set -Eeuo pipefail

binary="${1:?usage: smoke-offscreen.sh /path/to/minelinux-shell}"
tmp="$(mktemp -d)"
cleanup() {
  if [[ -n "${shell_pid:-}" ]]; then
    kill "$shell_pid" 2>/dev/null || true
    wait "$shell_pid" 2>/dev/null || true
  fi
  rm -rf "$tmp"
}
trap cleanup EXIT

export QT_QPA_PLATFORM=offscreen
export QT_QUICK_BACKEND=software
"$binary" >"$tmp/shell.log" 2>&1 &
shell_pid=$!
for attempt in $(seq 1 120); do
  grep -q 'MineLinux shell: root QML window loaded.' "$tmp/shell.log" && break
  if ! kill -0 "$shell_pid" 2>/dev/null; then
    set +e
    wait "$shell_pid"
    shell_status=$?
    set -e
    cat "$tmp/shell.log" >&2
    echo "MineLinux shell exited before loading its root QML window (status $shell_status)." >&2
    exit 1
  fi
  sleep 0.1
done
grep -q 'MineLinux shell: root QML window loaded.' "$tmp/shell.log" || {
  cat "$tmp/shell.log" >&2
  echo "MineLinux shell did not create its root QML window under offscreen Qt." >&2
  exit 1
}
if grep -E 'QQmlApplicationEngine failed|Error loading QML|Failed to create.*(window|context)|Could not create.*window' "$tmp/shell.log"; then
  cat "$tmp/shell.log" >&2
  exit 1
fi
printf 'MineLinux offscreen QML root-window smoke test passed.\n'
