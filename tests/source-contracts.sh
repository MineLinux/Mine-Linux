#!/usr/bin/env bash
set -euo pipefail
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
required_files=(
 CMakeLists.txt src/main.cpp src/SystemBridge.cpp src/SystemBridge.h
 src/LabwcWindowTracker.cpp src/LabwcWindowTracker.h src/ApplicationCatalog.cpp src/ApplicationCatalog.h
 qml/Main.qml qml/WindowFrame.qml qml/SettingsPanel.qml qml/MonitorPanel.qml qml/WelcomePanel.qml qml/ExternalAppPanel.qml
 packaging/arch/PKGBUILD packaging/arch/mlde-session packaging/arch/mlde-wayland.desktop
 packaging/arch/minede-session packaging/arch/minede-shell-compat
 packaging/arch/labwc/rc.xml packaging/arch/labwc/mlde-autostart
 packaging/archiso/minede/README.md packaging/archiso/minede/packages.extra
 docs/UPSTREAM_COMPONENTS.md packaging/archiso/minede/airootfs/etc/sysusers.d/minede-live.conf
 packaging/archiso/minede/airootfs/etc/tmpfiles.d/minede-live.conf
 packaging/archiso/minede/airootfs/etc/sddm.conf.d/10-mlde-autologin.conf
 packaging/archiso/minede/airootfs/etc/sudoers.d/10-liveuser
 packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
 packaging/update/PKGBUILD packaging/update/mine-update packaging/update/mine-update.service
 packaging/update/mine-update.timer packaging/update/50-mine-update.rules
)
for file in "${required_files[@]}"; do
 test -s "$root/$file" || { echo "missing or empty: $file" >&2; exit 1; }
done
check() { grep -q -- "$1" "$root/$2" || { echo "contract failed: '$1' not found in $2" >&2; exit 1; }; }
check '^pkgname=mlde
check 'project(MLDE VERSION 0.3.0' CMakeLists.txt
check 'qt_add_qml_module(mlde-shell URI MLDE.Shell' CMakeLists.txt
check 'wlr-foreign-toplevel-management-unstable-v1.xml' CMakeLists.txt
check 'setApplicationName(QStringLiteral("MLDE"))' src/main.cpp
check 'setDesktopFileName(QStringLiteral("mlde"))' src/main.cpp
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
check 'Name=MineLinux Desktop Environment' packaging/arch/mlde-wayland.desktop
check 'Exec=/usr/bin/mlde-session' packaging/arch/mlde-wayland.desktop
check 'XDG_CURRENT_DESKTOP=MLDE' packaging/arch/mlde-session
check 'labwc' packaging/arch/mlde-session
check 'mlde-shell' packaging/arch/labwc/mlde-autostart
check '^mlde$' packaging/archiso/minede/packages.extra
check 'sddm' packaging/archiso/minede/packages.extra
check 'Session=mlde.desktop' packaging/archiso/minede/airootfs/etc/sddm.conf.d/10-mlde-autologin.conf
check 'enable sddm.service' packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
check 'usr/bin/mlde-shell' .github/workflows/minede-arch.yml
check 'usr/bin/mlde-session' .github/workflows/minede-arch.yml
check 'wayland-sessions/mlde.desktop' .github/workflows/minede-arch.yml
check 'LGPL-3.0' docs/UPSTREAM_COMPONENTS.md
check 'GITHUB_SHA' .github/workflows/minede-arch.yml
check 'gpg --batch --yes --detach-sign' .github/workflows/minede-arch.yml
check 'SigLevel = Required DatabaseRequired' .github/workflows/minede-arch.yml
check 'mlde-arch-vm-iso' .github/workflows/minede-arch.yml
check 'mkarchiso' .github/workflows/minede-arch.yml
check 'pacman -Syu --noconfirm --needed' packaging/update/mine-update.service
check 'mine-update.service' packaging/update/50-mine-update.rules
check 'subject.active' packaging/update/50-mine-update.rules
check 'OnCalendar=daily' packaging/update/mine-update.timer
check 'mine-update.timer' .github/workflows/minede-arch.yml
check 'sha256sum' .github/workflows/minede-arch.yml
if grep -Eqi 'gnome|gdm' "$root/packaging/archiso/minede/packages.extra" "$root/.github/workflows/minede-arch.yml"; then
 echo "GNOME/GDM must not be part of the MLDE test environment" >&2; exit 1
fi
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
 echo "protected game asset reference found" >&2; exit 1
fi
if grep -R -E 'SigLevel[[:space:]]*=[[:space:]]*Never' "$root/packaging"; then
 echo "package signature verification must not be disabled" >&2; exit 1
fi
echo "MLDE source contract checks passed."
 packaging/arch/PKGBUILD
check '^pkgver=0.3.0
check 'project(MLDE VERSION 0.3.0' CMakeLists.txt
check 'qt_add_qml_module(mlde-shell URI MLDE.Shell' CMakeLists.txt
check 'wlr-foreign-toplevel-management-unstable-v1.xml' CMakeLists.txt
check 'setApplicationName(QStringLiteral("MLDE"))' src/main.cpp
check 'setDesktopFileName(QStringLiteral("mlde"))' src/main.cpp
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
check 'XDG_CURRENT_DESKTOP=MLDE' packaging/arch/mlde-session
check 'labwc' packaging/arch/mlde-session
check 'mlde-shell' packaging/arch/labwc/mlde-autostart
check '^mlde$' packaging/archiso/minede/packages.extra
check 'sddm' packaging/archiso/minede/packages.extra
check 'Session=mlde.desktop' packaging/archiso/minede/airootfs/etc/sddm.conf.d/10-mlde-autologin.conf
check 'enable sddm.service' packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
check 'usr/bin/mlde-shell' .github/workflows/minede-arch.yml
check 'usr/bin/mlde-session' .github/workflows/minede-arch.yml
check 'wayland-sessions/mlde.desktop' .github/workflows/minede-arch.yml
check 'LGPL-3.0' docs/UPSTREAM_COMPONENTS.md
check 'GITHUB_SHA' .github/workflows/minede-arch.yml
check 'gpg --batch --yes --detach-sign' .github/workflows/minede-arch.yml
check 'SigLevel = Required DatabaseRequired' .github/workflows/minede-arch.yml
check 'mlde-arch-vm-iso' .github/workflows/minede-arch.yml
check 'mkarchiso' .github/workflows/minede-arch.yml
check 'pacman -Syu --noconfirm --needed' packaging/update/mine-update.service
check 'mine-update.service' packaging/update/50-mine-update.rules
check 'subject.active' packaging/update/50-mine-update.rules
check 'OnCalendar=daily' packaging/update/mine-update.timer
check 'mine-update.timer' .github/workflows/minede-arch.yml
check 'sha256sum' .github/workflows/minede-arch.yml
if grep -Eqi 'gnome|gdm' "$root/packaging/archiso/minede/packages.extra" "$root/.github/workflows/minede-arch.yml"; then
 echo "GNOME/GDM must not be part of the MLDE test environment" >&2; exit 1
fi
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
 echo "protected game asset reference found" >&2; exit 1
fi
if grep -R -E 'SigLevel[[:space:]]*=[[:space:]]*Never' "$root/packaging"; then
 echo "package signature verification must not be disabled" >&2; exit 1
fi
echo "MLDE source contract checks passed."
 packaging/arch/PKGBUILD
check "'git'" packaging/arch/PKGBUILD
check 'xorg-xwayland' packaging/arch/PKGBUILD
check 'project(MLDE VERSION 0.3.0' CMakeLists.txt
check 'qt_add_qml_module(mlde-shell URI MLDE.Shell' CMakeLists.txt
check 'wlr-foreign-toplevel-management-unstable-v1.xml' CMakeLists.txt
check 'setApplicationName(QStringLiteral("MLDE"))' src/main.cpp
check 'setDesktopFileName(QStringLiteral("mlde"))' src/main.cpp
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
check 'XDG_CURRENT_DESKTOP=MLDE' packaging/arch/mlde-session
check 'labwc' packaging/arch/mlde-session
check 'mlde-shell' packaging/arch/labwc/mlde-autostart
check '^mlde$' packaging/archiso/minede/packages.extra
check 'sddm' packaging/archiso/minede/packages.extra
check 'Session=mlde.desktop' packaging/archiso/minede/airootfs/etc/sddm.conf.d/10-mlde-autologin.conf
check 'enable sddm.service' packaging/archiso/minede/airootfs/usr/lib/systemd/system-preset/90-minede.preset
check 'usr/bin/mlde-shell' .github/workflows/minede-arch.yml
check 'usr/bin/mlde-session' .github/workflows/minede-arch.yml
check 'wayland-sessions/mlde.desktop' .github/workflows/minede-arch.yml
check 'LGPL-3.0' docs/UPSTREAM_COMPONENTS.md
check 'GITHUB_SHA' .github/workflows/minede-arch.yml
check 'gpg --batch --yes --detach-sign' .github/workflows/minede-arch.yml
check 'SigLevel = Required DatabaseRequired' .github/workflows/minede-arch.yml
check 'mlde-arch-vm-iso' .github/workflows/minede-arch.yml
check 'mkarchiso' .github/workflows/minede-arch.yml
check 'pacman -Syu --noconfirm --needed' packaging/update/mine-update.service
check 'mine-update.service' packaging/update/50-mine-update.rules
check 'subject.active' packaging/update/50-mine-update.rules
check 'OnCalendar=daily' packaging/update/mine-update.timer
check 'mine-update.timer' .github/workflows/minede-arch.yml
check 'sha256sum' .github/workflows/minede-arch.yml
if grep -Eqi 'gnome|gdm' "$root/packaging/archiso/minede/packages.extra" "$root/.github/workflows/minede-arch.yml"; then
 echo "GNOME/GDM must not be part of the MLDE test environment" >&2; exit 1
fi
if grep -R -E 'Minecraft.*(texture|panorama)|assets/minecraft' "$root/qml" "$root/packaging"; then
 echo "protected game asset reference found" >&2; exit 1
fi
if grep -R -E 'SigLevel[[:space:]]*=[[:space:]]*Never' "$root/packaging"; then
 echo "package signature verification must not be disabled" >&2; exit 1
fi
echo "MLDE source contract checks passed."
