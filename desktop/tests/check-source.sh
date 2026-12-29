#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

test -s "$ROOT/CMakeLists.txt"
test -s "$ROOT/src/main.cpp"
test -s "$ROOT/src/ShellBridge.cpp"
test -s "$ROOT/Main.qml"

grep -q 'visibility: Window.FullScreen' "$ROOT/Main.qml"
grep -q 'ToolTip.text: modelData.label' "$ROOT/Main.qml"
grep -q 'launchTerminal' "$ROOT/Main.qml"
grep -q 'launchUpdater' "$ROOT/Main.qml"
grep -q 'QProcess::startDetached' "$ROOT/src/ShellBridge.cpp"

# Inspect production source only. The test itself documents the legacy
# desktop names and must not cause a self-matching false positive.
if grep -R -n -E 'PlasmaShell|plasmashell' \
    "$ROOT/src" "$ROOT/Main.qml" "$ROOT/CMakeLists.txt"; then
    echo "Unexpected Plasma dependency in MineLinux desktop production source." >&2
    exit 1
fi

printf 'MineLinux desktop static source checks passed.\n'
