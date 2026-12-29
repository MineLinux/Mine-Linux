# Custom desktop branch status

**Branch:** `desktop-qt6-qml`  
**Updated:** 2026-12-29

## Implemented in source

- Qt 6/CMake application using Qt Quick/QML.
- Full-screen desktop surface, optional panorama asset loading, and nine interactive hotbar action slots with hover labels.
- Launcher overlay with text filtering and discovery of installed `.desktop` application entries from user and system application directories.
- Safe desktop-entry launching through `gtk-launch` with validated IDs and argv separation.
- Mine Welcome first-run wizard with language, keyboard and timezone preference selection, saved progress, and a persistent completion gate.
- Mine Settings hub with searchable categories and locally persisted appearance/desktop preferences.
- Explicit pending-state messaging for categories whose system service integration is not implemented.
- Arch PKGBUILD updated to package version 0.3.0.
- Static source checks cover first-run, settings and installed-application discovery source paths.

## Verified tests

- Previous baseline CI run `52319228877` passed on 2026-12-28: CMake configure, 23 Ninja build steps, static source checks, five-second Qt offscreen smoke test, and unprivileged Arch package build.
- New frontend commits are on this branch. The current implementation still requires a fresh CI build and runtime smoke test; the previous baseline does not validate these changes.

## Not yet verified

- No fresh CI result is recorded for the new QML/C++ application discovery implementation.
- No live Wayland/labwc session has been launched or visually tested.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Welcome stores desktop profile preferences only; it does not change system locale, keyboard configuration, timezone, network, users or security settings.
- Mine Settings persists a limited set of user-level preferences. Display, audio, network, Bluetooth, power, users, language, accessibility, security, maintenance and cloud service backends remain pending.
- Custom window management, widgets, notifications and multi-monitor controls remain pending; labwc supplies the underlying window management.

## Architecture boundary

labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
