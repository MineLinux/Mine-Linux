#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

required_files=(
  CMakeLists.txt
  src/main.cpp
  src/SystemBridge.cpp
  src/SystemBridge.h
  src/LabwcWindowTracker.cpp
  src/LabwcWindowTracker.h
  src/ApplicationCatalog.cpp
  src/ApplicationCatalog.h
  qml/Main.qml
  qml/WindowFrame.qml
  qml/SettingsPanel.qml
  qml/MonitorPanel.qml
  qml/WelcomePanel.qml
  qml/ExternalAppPanel.qml
  packaging/arch/PKGBUILD
  packaging/arch/minede-session
  packaging/arch/minede-wayland.desktop
  packaging/arch/labwc/rc.xml
  packaging/arch/labwc/minede-autostart
  packaging/archiso/minede/README.md
  packaging/archiso/minede/packages.extra
  packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf
  packaging/archiso/minede/airootfs/etc/tmpfiles.d/minede-live.conf
  packaging/archiso/minede/airootfs/etc/gdm/custom.conf
  packaging/archiso/minede/airootfs/etc/sudoers.d/10-liveuser
  packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
  packaging/update/PKGBUILD
  packaging/update/mine-update
  packaging/update/mine-update.service
  packaging/update/mine-update.timer
  packaging/update/50-mine-update.rules
)
for file in "${required_files[@]}"; do
  test -s "$root/$file" || { echo "missing or empty: $file" >&2; exit 1; }
done

check() {
  local pattern="$1" file="$2"
  grep -q -- "$pattern" "$root/$file" || {
    echo "contract failed: '$pattern' not found in $file" >&2
    exit 1
  }
}

check 'qt_add_qml_module' CMakeLists.txt
check 'wlr-foreign-toplevel-management-unstable-v1.xml' CMakeLists.txt
check 'LabwcWindowTracker' src/main.cpp
check 'ApplicationCatalog' src/main.cpp
check 'applicationCatalog.search' qml/Main.qml
check 'toggleFavorite' qml/Main.qml
check 'Q_PROPERTY(QVariantList windows' src/LabwcWindowTracker.h
check 'zwlr_foreign_toplevel_handle_v1_activate' src/LabwcWindowTracker.cpp
check 'Q_PROPERTY(double cpuUsage' src/SystemBridge.h
check 'nmcli' src/SystemBridge.cpp
check 'wpctl' src/SystemBridge.cpp
check 'bluetoothctl' src/SystemBridge.cpp
check 'firstRunComplete' qml/Main.qml
check 'model: root.renderedHotbarSlots' qml/Main.qml
check 'windowTracker.activateWindow' qml/Main.qml
check 'setWifiEnabled' qml/Main.qml
check 'labwc' packaging/arch/minede-session
check '^mlde$' packaging/archiso/minede/packages.extra
check 'liveuser' packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf
check 'AutomaticLogin=liveuser' packaging/archiso/minede/airootfs/etc/gdm/custom.conf
check 'enable gdm.service' packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
check 'gnome-shell' packaging/archiso/minede/packages.extra
check 'gdm' packaging/archiso/minede/packages.extra
check 'mkarchiso' .github/workflows/minede-arch.yml
check 'minede-arch-vm-iso' .github/workflows/minede-arch.yml
check 'pacman -Syu --noconfirm --needed' packaging/update/mine-update.service
check 'mine-update.service' packaging/update/50-mine-update.rules
check 'subject.active' packaging/update/50-mine-update.rules
check 'OnCalendar=daily' packaging/update/mine-update.timer
check 'mine-update.timer' .github/workflows/minede-arch.yml
check 'sha256sum' .github/workflows/minede-arch.yml

if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
  echo "protected game asset reference found" >&2
  exit 1
fi

echo "MineDE source contract checks passed."
 packaging/archiso/minede/packages.extra
check 'liveuser' packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf
check 'AutomaticLogin=liveuser' packaging/archiso/minede/airootfs/etc/gdm/custom.conf
check 'enable gdm.service' packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
check 'gnome-shell' packaging/archiso/minede/packages.extra
check 'gdm' packaging/archiso/minede/packages.extra
check 'mkarchiso' .github/workflows/minede-arch.yml
check 'minede-arch-vm-iso' .github/workflows/minede-arch.yml
check 'pacman -Syu --noconfirm --needed' packaging/update/mine-update.service
check 'mine-update.service' packaging/update/50-mine-update.rules
check 'subject.active' packaging/update/50-mine-update.rules
check 'OnCalendar=daily' packaging/update/mine-update.timer
check 'mine-update.timer' .github/workflows/minede-arch.yml
check 'sha256sum' .github/workflows/minede-arch.yml

if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
  echo "protected game asset reference found" >&2
  exit 1
fi

echo "MineDE source contract checks passed."
