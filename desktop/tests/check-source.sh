#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

for source in CMakeLists.txt src/main.cpp src/ApplicationCatalog.cpp src/ApplicationCatalog.h src/ShellBridge.cpp src/ShellBridge.h Main.qml MineTheme.qml MineHotbar.qml MineWelcome.qml MineSettings.qml MineMonitor.qml MineNotes.qml session/autostart session/minelinux.desktop tests/check-autostart.sh tests/service-bridge-test.cpp tests/application-catalog-test.cpp tests/application-catalog-smoke.sh tests/service-integration-smoke.sh tests/live-labwc-smoke.sh tests/check-welcome-settings.sh scripts/apply-welcome-settings polkit/org.minelinux.apply-welcome-settings.policy; do
    test -s "$ROOT/$source"
done

sh -n "$ROOT/session/autostart"
bash "$ROOT/tests/check-autostart.sh"
bash "$ROOT/tests/check-welcome-settings.sh"
bash -n "$ROOT/scripts/apply-welcome-settings"

grep -q 'visibility: Window.FullScreen' "$ROOT/Main.qml"
grep -q 'ToolTip.text: modelData.label' "$ROOT/MineHotbar.qml"
grep -q 'MineHotbar {' "$ROOT/Main.qml"
grep -q 'QT_QML_SINGLETON_TYPE TRUE' "$ROOT/CMakeLists.txt"
grep -q 'MineTheme.qml' "$ROOT/CMakeLists.txt"
grep -q 'Accessible.name: modelData.label' "$ROOT/MineHotbar.qml"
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
grep -q 'QStandardPaths::ApplicationsLocation' "$ROOT/src/ApplicationCatalog.cpp"
grep -q 'parseCpuStatLine' "$ROOT/src/ShellBridge.cpp"
grep -q 'calculateCpuUsagePercent' "$ROOT/src/ShellBridge.cpp"
grep -q 'minelinux-cpu-usage-test' "$ROOT/CMakeLists.txt"
grep -q 'm_applicationCatalog.discover()' "$ROOT/src/ShellBridge.cpp"
grep -q 'QSettings desktopEntry' "$ROOT/src/ApplicationCatalog.cpp"
grep -q 'shellBridge.applications' "$ROOT/Main.qml"
grep -q 'desktopId.chop(8)' "$ROOT/src/ApplicationCatalog.cpp"
grep -q 'QFile statFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'QFile memoryFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'QFile uptimeFile' "$ROOT/src/ShellBridge.cpp"
grep -q 'systemStatsChanged' "$ROOT/src/ShellBridge.cpp"
grep -q 'QProcess::startDetached' "$ROOT/src/ShellBridge.cpp"
grep -q 'MineLinux-Recovery' "$ROOT/session/autostart"
grep -q 'MINELINUX_SHELL_EXIT' "$ROOT/session/autostart"
grep -q 'qt_policy(SET QTP0001 NEW)' "$ROOT/CMakeLists.txt"
grep -q 'applyWelcomeSettings' "$ROOT/src/ShellBridge.cpp"
grep -q 'welcomeSettingsStatusChanged' "$ROOT/src/ShellBridge.h"
grep -q 'applyWelcomeSettings' "$ROOT/MineWelcome.qml"
grep -q 'bridge: shellBridge' "$ROOT/Main.qml"

if grep -R -n -E 'PlasmaShell|plasmashell' \
    "$ROOT/src" "$ROOT/Main.qml" "$ROOT/MineWelcome.qml" \
    "$ROOT/MineSettings.qml" "$ROOT/MineMonitor.qml" "$ROOT/MineNotes.qml" "$ROOT/MineHotbar.qml" "$ROOT/MineTheme.qml" "$ROOT/CMakeLists.txt"; then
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
printf 'MineLinux desktop static source checks passed.\n'

# The ISO QEMU health gate must distinguish a missing virtual Bluetooth
# controller from a broken BlueZ daemon; hardware-present guests still require
# the service to become active.
healthcheck="$ROOT/../iso/overlay/airootfs/usr/lib/minelinux/live-healthcheck"
test -s "$healthcheck"
grep -Fq 'if [[ -d /sys/class/bluetooth ]]; then' "$healthcheck"
grep -Fq 'BlueZ installed/enabled without a QEMU controller' "$healthcheck"
grep -Fq 'bluetooth.service with controller present' "$healthcheck"
grep -Fq 'MINELINUX_QEMU_BLUETOOTH=SKIP_NO_CONTROLLER_BLUEZ_INSTALLED' "$healthcheck"
