#!/usr/bin/env bash
set -euo pipefail

theme_dir="${1:-desktop/sddm-theme}"
log_file="${TMPDIR:-/tmp}/minelinux-sddm-greeter.log"

if command -v sddm-greeter-qt6 >/dev/null; then
    greeter="$(command -v sddm-greeter-qt6)"
elif command -v sddm-greeter >/dev/null; then
    greeter="$(command -v sddm-greeter)"
else
    echo "No SDDM greeter executable found." >&2
    exit 127
fi
command -v xvfb-run >/dev/null
command -v timeout >/dev/null
test -s "$theme_dir/Main.qml"
test -s "$theme_dir/metadata.desktop"
test -s "$theme_dir/theme.conf"
grep -qx "QtVersion=6" "$theme_dir/metadata.desktop"
grep -Fq 'usernameField.text.trim() === "mine-live"' "$theme_dir/Main.qml"
grep -Fq 'Qt.callLater(function()' "$theme_dir/Main.qml"

set +e
timeout --signal=TERM --kill-after=2s 12s \
    xvfb-run -a "$greeter" --test-mode --theme "$theme_dir" \
    >"$log_file" 2>&1
status=$?
set -e

# A healthy greeter remains open until the bounded timeout terminates it.
if [[ "$status" -ne 124 && "$status" -ne 0 ]]; then
    cat "$log_file"
    echo "SDDM greeter exited unexpectedly: $status" >&2
    exit "$status"
fi

if grep -Eiq 'QQmlApplicationEngine failed to load|module .* is not installed|ReferenceError:|TypeError:|Unable to assign|qrc:.*Error' "$log_file"; then
    cat "$log_file"
    echo "SDDM theme emitted a QML load/runtime error." >&2
    exit 1
fi

grep -q 'MineLinux' "$theme_dir/metadata.desktop"
echo "MineLinux SDDM greeter loaded in SDDM test mode under Xvfb."
