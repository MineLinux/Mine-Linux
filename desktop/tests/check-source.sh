#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

for source in CMakeLists.txt src/main.cpp src/ShellBridge.cpp src/ShellBridge.h src/window-tracker.cpp Main.qml MineTheme.qml MineSurface.qml MineActionButton.qml MineWelcome.qml MineSettings.qml MineMonitor.qml MineNotes.qml UI_DESIGN_REFERENCE.md session/autostart session/minelinux.desktop tests/check-autostart.sh tests/service-bridge-test.cpp tests/service-integration-smoke.sh tests/live-labwc-smoke.sh assets/icons/minelinux-launcher.svg assets/icons/minelinux-terminal.svg assets/icons/minelinux-explorer.svg assets/icons/minelinux-settings.svg assets/icons/minelinux-notes.svg assets/icons/minelinux-monitor.svg assets/icons/minelinux-update.svg assets/icons/minelinux-workspaces.svg; do
    test -s "$ROOT/$source"
done

sh -n "$ROOT/session/autostart"
bash "$ROOT/tests/check-autostart.sh"

grep -q 'visibility: Window.FullScreen' "$ROOT/Main.qml"
grep -q 'ToolTip.text: modelData.label' "$ROOT/Main.qml"
grep -q 'MineWelcome' "$ROOT/Main.qml"
grep -q 'MineSettings' "$ROOT/Main.qml"
grep -q 'MineMonitor' "$ROOT/Main.qml"
grep -q 'MineNotes' "$ROOT/Main.qml"
grep -q 'welcomeComplete' "$ROOT/Main.qml"
grep -q 'wallpaperModeSelected' "$ROOT/MineSettings.qml"
grep -q 'showDateSelected' "$ROOT/MineSettings.qml"
grep -q 'category: "DesktopPreferences"' "$ROOT/Main.qml"
grep -q 'signal finished()' "$ROOT/MineWelcome.qml"
grep -q 'category: "MineNotes"' "$ROOT/MineNotes.qml"
grep -q 'onTextChanged: noteStorage.content = text' "$ROOT/MineNotes.qml"
grep -q 'QStandardPaths::ApplicationsLocation' "$ROOT/src/ShellBridge.cpp"
grep -q 'QSettings desktopEntry' "$ROOT/src/ShellBridge.cpp"
grep -q 'shellBridge.applications' "$ROOT/Main.qml"
grep -q 'Accessible.name: modelData.label' "$ROOT/Main.qml"
grep -q 'categoryFilter' "$ROOT/Main.qml"
grep -q 'keyNavigationEnabled: true' "$ROOT/Main.qml"
grep -q 'launcherFocusReturnItem' "$ROOT/Main.qml"
grep -q 'focusTarget.forceActiveFocus()' "$ROOT/Main.qml"
grep -q 'No applications match your search.' "$ROOT/Main.qml"
grep -q 'app.genericName' "$ROOT/Main.qml"
grep -q 'Keywords' "$ROOT/src/ShellBridge.cpp"
grep -q 'Categories' "$ROOT/src/ShellBridge.cpp"
grep -q 'desktopId.chop(8)' "$ROOT/src/ShellBridge.cpp"
grep -q 'QFile statFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'QFile memoryFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'QFile uptimeFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'systemStatsChanged' "$ROOT/src/ShellBridge.cpp"
grep -q 'QProcess::startDetached' "$ROOT/src/ShellBridge.cpp"
grep -q 'QDesktopServices::openUrl' "$ROOT/src/ShellBridge.cpp"
grep -q 'launchFileManager' "$ROOT/src/ShellBridge.h"
grep -q 'shellBridge.launchFileManager()' "$ROOT/Main.qml"
if grep -q 'org.kde.dolphin' "$ROOT/Main.qml"; then
    echo "The Files hotbar action must not assume Dolphin is installed." >&2
    exit 1
fi
grep -q 'MineLinux-Recovery' "$ROOT/session/autostart"
grep -q 'MINELINUX_SHELL_EXIT' "$ROOT/session/autostart"
grep -q 'qt_policy(SET QTP0001 NEW)' "$ROOT/CMakeLists.txt"

grep -q 'readonly property color accent: "#65C879"' "$ROOT/MineTheme.qml"
grep -q 'readonly property color accentText: "#101820"' "$ROOT/MineTheme.qml"
grep -q 'readonly property int controlHeight: 44' "$ROOT/MineTheme.qml"
grep -q 'Math.max(theme.controlHeight, theme.hitTarget)' "$ROOT/MineActionButton.qml"
grep -q 'return theme.accentText' "$ROOT/MineActionButton.qml"
grep -q 'required property QtObject theme' "$ROOT/MineSurface.qml"
grep -q 'required property QtObject theme' "$ROOT/MineSettings.qml"
grep -q 'required property QtObject theme' "$ROOT/MineWelcome.qml"
grep -q 'required property QtObject theme' "$ROOT/MineMonitor.qml"
grep -q 'required property QtObject theme' "$ROOT/MineNotes.qml"
grep -q 'theme: mineTheme' "$ROOT/Main.qml"
if grep -n -E '#[0-9A-Fa-f]{6,8}' "$ROOT/Main.qml" "$ROOT/MineSettings.qml" "$ROOT/MineWelcome.qml" "$ROOT/MineMonitor.qml" "$ROOT/MineNotes.qml"; then
    echo "Core desktop screens must use shared MineTheme color tokens." >&2
    exit 1
fi
grep -q 'required property QtObject theme' "$ROOT/MineActionButton.qml"
grep -q 'WCAG AA' "$ROOT/UI_DESIGN_REFERENCE.md"
grep -q 'labwc owns Wayland compositing' "$ROOT/UI_DESIGN_REFERENCE.md"

if grep -R -n -E 'PlasmaShell|plasmashell' \
    "$ROOT/src" "$ROOT/Main.qml" "$ROOT/MineWelcome.qml" \
    "$ROOT/MineSettings.qml" "$ROOT/MineMonitor.qml" "$ROOT/MineNotes.qml" "$ROOT/CMakeLists.txt"; then
    echo "Unexpected Plasma dependency in MineLinux desktop production source." >&2
    exit 1
fi

grep -q 'serviceStatusChanged' "$ROOT/src/ShellBridge.cpp"
grep -q 'startBluetoothDiscovery' "$ROOT/src/ShellBridge.cpp"
grep -q 'displayChangePending' "$ROOT/src/ShellBridge.h"
grep -q 'Keep changes' "$ROOT/MineSettings.qml"
grep -q 'Scan 15s' "$ROOT/MineSettings.qml"
grep -q 'connectNetwork' "$ROOT/src/ShellBridge.cpp"
grep -q 'applyDisplayConfiguration' "$ROOT/src/ShellBridge.cpp"
grep -q 'rollbackDisplayConfiguration' "$ROOT/src/ShellBridge.cpp"
grep -q 'networkConnections' "$ROOT/src/ShellBridge.h"
grep -q 'bluetoothDevices' "$ROOT/src/ShellBridge.h"
grep -q 'audioStatus' "$ROOT/src/ShellBridge.h"
grep -q 'displayOutputs' "$ROOT/src/ShellBridge.h"
grep -q 'service-bridge-test' "$ROOT/CMakeLists.txt"
grep -q 'minelinux-window-tracker' "$ROOT/CMakeLists.txt"
grep -q 'wlr-foreign-toplevel-management-unstable-v1.xml' "$ROOT/CMakeLists.txt"
grep -q 'runningWindows' "$ROOT/src/ShellBridge.h"
grep -q 'activeWindowAppId' "$ROOT/src/ShellBridge.h"
grep -q 'zwlr_foreign_toplevel_manager_v1' "$ROOT/src/window-tracker.cpp"
grep -q 'pinnedApplicationIds' "$ROOT/Main.qml"
grep -q 'favoriteApplicationIds' "$ROOT/Main.qml"
grep -q 'recentApplicationIds' "$ROOT/Main.qml"
grep -q 'quickSettingsPanel' "$ROOT/Main.qml"
grep -q 'function appForId' "$ROOT/Main.qml"
grep -q 'function movePinned' "$ROOT/Main.qml"
grep -q 'Open quick settings' "$ROOT/Main.qml"
grep -q 'minelinux-settings' "$ROOT/Main.qml"
grep -q 'refreshServiceStatus' "$ROOT/src/ShellBridge.cpp"
grep -q 'setWifiEnabled' "$ROOT/src/ShellBridge.cpp"
grep -q 'setBluetoothEnabled' "$ROOT/src/ShellBridge.cpp"
grep -q 'setAudioMuted' "$ROOT/src/ShellBridge.cpp"
grep -q 'setAudioVolume' "$ROOT/src/ShellBridge.cpp"
grep -q 'QStandardPaths::findExecutable' "$ROOT/src/ShellBridge.cpp"
grep -q 'NetworkManager' "$ROOT/MineSettings.qml"
grep -q 'PipeWire' "$ROOT/MineSettings.qml"
grep -q 'BlueZ' "$ROOT/MineSettings.qml"
grep -q 'wlr-randr' "$ROOT/MineSettings.qml"
grep -q 'serviceAvailable' "$ROOT/Main.qml"
grep -q 'return !!state.available' "$ROOT/Main.qml"
grep -q 'bridge: shellBridge' "$ROOT/Main.qml"
grep -q 'networkmanager' "$ROOT/PKGBUILD"
grep -q 'pipewire' "$ROOT/PKGBUILD"
grep -q 'bluez-utils' "$ROOT/PKGBUILD"
grep -q 'wlr-randr' "$ROOT/PKGBUILD"
grep -q 'xdg-utils' "$ROOT/PKGBUILD"
grep -q 'wlr-protocols' "$ROOT/PKGBUILD"
grep -q 'wayland' "$ROOT/PKGBUILD"
printf 'MineLinux desktop static source checks passed.\n'
