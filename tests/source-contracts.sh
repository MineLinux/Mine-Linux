#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
for file in CMakeLists.txt src/main.cpp src/SystemBridge.cpp src/SystemBridge.h qml/Main.qml qml/WindowFrame.qml qml/SettingsPanel.qml qml/MonitorPanel.qml qml/WelcomePanel.qml qml/ExternalAppPanel.qml packaging/arch/PKGBUILD packaging/arch/minelinux-session packaging/arch/labwc/rc.xml packaging/arch/labwc/autostart; do
  test -s "$root/$file" || { echo "missing or empty: $file" >&2; exit 1; }
done
grep -q 'qt_add_qml_module' "$root/CMakeLists.txt"
grep -q 'Q_PROPERTY(double cpuUsage' "$root/src/SystemBridge.h"
grep -q 'nmcli' "$root/src/SystemBridge.cpp"
grep -q 'wpctl' "$root/src/SystemBridge.cpp"
grep -q 'bluetoothctl' "$root/src/SystemBridge.cpp"
grep -q 'firstRunComplete' "$root/qml/Main.qml"
grep -q 'model: root.hotbarSlots' "$root/qml/Main.qml"
grep -q 'setWifiEnabled' "$root/qml/Main.qml"
grep -q 'labwc' "$root/packaging/arch/minelinux-session"
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
  echo "protected game asset reference found" >&2
  exit 1
fi
echo "MineLinux source contract checks passed."
