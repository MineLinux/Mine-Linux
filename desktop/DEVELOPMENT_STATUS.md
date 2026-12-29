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
- Explicit pending-state messaging for settings whose system service integration is not implemented.
- Arch package version 0.5.0.
- Static source checks cover first-run, settings, launcher discovery, system metrics and notes persistence.

## Verified tests

- GitHub Actions run `52319228877` passed on 2026-12-28 for the earlier baseline.
- GitHub Actions run `52487185440` (run #42) passed on 2026-12-29 for the earlier frontend: Arch Linux CMake build, source checks, five-second offscreen QML smoke test and unprivileged Arch package build.
- Mine Monitor, shared preference wiring and Mine Notes were added after run #42. The latest CI run must pass before these additions are marked tested.
- No live Wayland/labwc session has been launched or visually tested.

## Not yet verified

- Latest Mine Monitor and Mine Notes changes have not yet passed a fresh CI run.
- No live Wayland/labwc session or actual user interaction test.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Welcome stores desktop profile preferences only; it does not change system locale, keyboard configuration, timezone, network, users or security settings.
- Mine Settings has a small set of real local preferences. Display, audio, network, Bluetooth, power, users, language, accessibility, security, maintenance and cloud service backends remain pending.
- Custom window management, widgets, notifications and multi-monitor controls remain pending; labwc supplies the underlying window management.

## Architecture boundary

labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
