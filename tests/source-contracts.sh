#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
for file in CMakeLists.txt src/main.cpp src/SystemBridge.cpp src/SystemBridge.h \
  src/LabwcWindowTracker.cpp src/LabwcWindowTracker.h \
  src/ApplicationCatalog.cpp src/ApplicationCatalog.h \
  qml/Main.qml qml/WindowFrame.qml qml/SettingsPanel.qml qml/MonitorPanel.qml \
  qml/WelcomePanel.qml qml/ExternalAppPanel.qml packaging/arch/PKGBUILD \
  packaging/arch/minede-session packaging/arch/minede-wayland.desktop packaging/arch/labwc/rc.xml packaging/arch/labwc/minede-autostart \
  packaging/archiso/minede/README.md packaging/archiso/minede/packages.extra \
  packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf \
  packaging/archiso/minede/airootfs/etc/tmpfiles.d/minede-live.conf \
  packaging/archiso/minede/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf \
  packaging/archiso/minede/airootfs/etc/profile.d/minede-session.sh; do
  test -s "$root/$file" || { echo "missing or empty: $file" >&2; exit 1; }
done
grep -q 'qt_add_qml_module' "$root/CMakeLists.txt"
grep -q 'wlr-foreign-toplevel-management-unstable-v1.xml' "$root/CMakeLists.txt"
grep -q 'LabwcWindowTracker' "$root/src/main.cpp"
grep -q 'ApplicationCatalog' "$root/src/main.cpp"
grep -q 'applicationCatalog.search' "$root/qml/Main.qml"
grep -q 'toggleFavorite' "$root/qml/Main.qml"
grep -q 'Q_PROPERTY(QVariantList windows' "$root/src/LabwcWindowTracker.h"
grep -q 'zwlr_foreign_toplevel_handle_v1_activate' "$root/src/LabwcWindowTracker.cpp"
grep -q 'Q_PROPERTY(double cpuUsage' "$root/src/SystemBridge.h"
grep -q 'nmcli' "$root/src/SystemBridge.cpp"
grep -q 'wpctl' "$root/src/SystemBridge.cpp"
grep -q 'bluetoothctl' "$root/src/SystemBridge.cpp"
grep -q 'firstRunComplete' "$root/qml/Main.qml"
grep -q 'model: root.renderedHotbarSlots' "$root/qml/Main.qml"
grep -q 'windowTracker.activateWindow' "$root/qml/Main.qml"
grep -q 'setWifiEnabled' "$root/qml/Main.qml"
grep -q 'labwc' "$root/packaging/arch/minede-session"
grep -q '^minelinux-desktop
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
  echo "protected game asset reference found" >&2
  exit 1
fi
echo "MineDE source contract checks passed."
 "$root/packaging/archiso/minede/packages.extra"
grep -q 'liveuser' "$root/packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf"
grep -q -- '--autologin liveuser' "$root/packaging/archiso/minede/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"
grep -q '/usr/bin/minede-session' "$root/packaging/archiso/minede/airootfs/etc/profile.d/minede-session.sh"
grep -q 'mkarchiso' "$root/.github/workflows/minede-arch.yml"
grep -q 'minede-arch-vm-iso' "$root/.github/workflows/minede-arch.yml"
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
  echo "protected game asset reference found" >&2
  exit 1
fi
echo "MineDE source contract checks passed."
