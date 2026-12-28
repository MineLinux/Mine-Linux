#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
test -s "$ROOT/CMakeLists.txt"
test -s "$ROOT/src/main.cpp"
test -s "$ROOT/src/ShellBridge.cpp"
test -s "$ROOT/qml/Main.qml"
grep -q 'visibility: Window.FullScreen' "$ROOT/qml/Main.qml"
grep -q 'ToolTip.text: modelData.label' "$ROOT/qml/Main.qml"
grep -q 'QProcess::startDetached' "$ROOT/src/ShellBridge.cpp"
! grep -R -n 'PlasmaShell\|plasmashell' "$ROOT"
printf 'MineLinux desktop static source checks passed.\n'
