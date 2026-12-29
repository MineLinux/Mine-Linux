# Custom desktop branch status

**Branch:** `desktop-qt6-qml`  
**Updated:** 2026-12-29

## Implemented in source

- Qt 6/CMake application using Qt Quick/QML.
- Full-screen desktop surface, optional panorama asset loading, and nine interactive hotbar action slots with hover labels.
- Launcher overlay with text filtering and discovery of installed `.desktop` application entries from user and system application directories.
- Desktop-file ID normalization for `gtk-launch`; hidden per-user entries shadow matching system entries.
- Safe application launching through validated desktop IDs and argv separation.
- Mine Welcome first-run wizard with language, keyboard and timezone preference selection, saved progress, and a persistent completion gate.
- Mine Settings hub with searchable categories and shared, locally persisted wallpaper/date preferences applied immediately by the shell.
- Mine Monitor read-only dashboard with live CPU utilisation, logical core count, physical memory usage and uptime sourced from Linux `/proc`.
- Mine Notes editor with automatic local persistence through Qt Settings; no cloud sync is enabled.
- labwc autostart fallback opens a recovery terminal if the shell exits or cannot start.
- Structured service bridge for NetworkManager, PipeWire, BlueZ and wlroots display outputs.
- NetworkManager saved-profile discovery and UUID-validated activation; PipeWire live volume/mute; BlueZ discovery/pair/connect/disconnect; display mode/scale changes with 15-second confirmation and automatic rollback.
- Asynchronous process execution with bounded timeouts and argv-based invocation (no shell interpolation).
- C++ service bridge test harness, mocked command integration test and headless labwc/Qt Wayland smoke test added to CI.
- Package/CMake version: 0.7.0.

## Verified tests

- GitHub Actions run #61 (`52488560566`) passed for earlier package 0.5.0: Arch CMake build, five QML components compiled, source checks, offscreen QML smoke test and unprivileged Arch package build.
- GitHub Actions run #103 (`52493222469`) for 0.7.0 **failed** during compilation of the service test target. The shell target itself compiled; the test target could not locate `ShellBridge.h` because its source include directory was not configured.
- Corrective change: add `desktop/src` as a private include directory for `minelinux-service-bridge-test`. A fresh CI run is required to verify the fix.
- The CI workflow is intended to run mocked service integration, headless labwc/Wayland, source checks, offscreen Qt/QML and package build; none of those later stages ran in failed run #103 because compilation stopped first.

## Not yet verified

- The 0.7.0 system integration and the include-path correction have not yet passed a fresh CI run.
- No physical GPU/monitor, Bluetooth radio, network hardware or real service interaction test has been performed.
- Headless labwc CI, when it passes, will not replace physical hardware validation.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Welcome stores desktop profile preferences only; it does not change system locale, keyboard configuration, timezone, network, users or security settings.
- Mine Settings still lacks the majority of planned system settings backends (power, users, language, accessibility, security, maintenance and cloud integrations).
- Custom window management, widgets and notifications remain pending; labwc supplies the underlying window management.
- Multi-monitor output discovery and per-output mode/scale changes exist; output positioning and rotation are not implemented.

## Architecture boundary

labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
