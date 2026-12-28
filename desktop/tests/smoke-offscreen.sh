#!/usr/bin/env bash
set -Eeuo pipefail
APP="${1:?usage: smoke-offscreen.sh /path/to/minelinux-shell}"
[[ -x "$APP" ]] || { echo "Shell executable not found: $APP" >&2; exit 1; }
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

set +e
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software timeout --signal=TERM 5s "$APP" >"$LOG" 2>&1
status=$?
set -e

if [[ $status -ne 124 ]]; then
    cat "$LOG" >&2
    echo "Expected shell to remain running for the smoke-test window; exit status: $status" >&2
    exit 1
fi

if grep -E 'QQmlApplicationEngine failed to load component|module .* is not installed|ReferenceError:|TypeError:' "$LOG"; then
    cat "$LOG" >&2
    exit 1
fi

echo "MineLinux shell started and remained alive for the 5-second offscreen smoke test."
