#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

for source in CMakeLists.txt src/main.cpp src/ShellBridge.cpp src/ShellBridge.h Main.qml MineWelcome.qml MineSettings.qml; do
    test -s "$ROOT/$source"
done

grep -q 'visibility: Window.FullScreen' "$ROOT/Main.qml"
grep -q 'ToolTip.text: modelData.label' "$ROOT/Main.qml"
grep -q 'MineWelcome' "$ROOT/Main.qml"
grep -q 'MineSettings' "$ROOT/Main.qml"
grep -q 'welcomeComplete' "$ROOT/Main.qml"
grep -q 'import Qt.labs.settings' "$ROOT/Main.qml"
grep -q 'category: "DesktopPreferences"' "$ROOT/MineSettings.qml"
grep -q 'signal finished()' "$ROOT/MineWelcome.qml"
grep -q 'QStandardPaths::ApplicationsLocation' "$ROOT/src/ShellBridge.cpp"
grep -q 'QSettings desktopEntry' "$ROOT/src/ShellBridge.cpp"
grep -q 'shellBridge.applications' "$ROOT/Main.qml"
grep -q 'QProcess::startDetached' "$ROOT/src/ShellBridge.cpp"

# Inspect production source only; legacy desktop names are not allowed.
if grep -R -n -E 'PlasmaShell|plasmashell' \
    "$ROOT/src" "$ROOT/Main.qml" "$ROOT/MineWelcome.qml" \
    "$ROOT/MineSettings.qml" "$ROOT/CMakeLists.txt"; then
    echo "Unexpected Plasma dependency in MineLinux desktop production source." >&2
    exit 1
fi

printf 'MineLinux desktop static source checks passed.\n'
