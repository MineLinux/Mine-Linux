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
- Qt QML resource policy QTP0001 is explicitly configured.
- Arch package version 0.5.1.
- Static source checks cover first-run, settings, launcher discovery, system metrics, notes persistence and recovery startup.

## Verified tests

- GitHub Actions run `52319228877` passed on 2026-12-28 for the earlier baseline.
- GitHub Actions run `52488560566` (run #61) passed on 2026-12-29 for desktop commit `1bbdee7` / package 0.5.0: Arch Linux CMake build (31 Ninja steps), all five QML components compiled, static source checks, five-second offscreen QML smoke test and unprivileged Arch package build.
- Recovery startup, QTP0001 policy and package 0.5.1 were committed after run #61. A new CI run is required for those latest changes.
- No live Wayland/labwc session has been launched or visually tested.

## Not yet verified

- Latest recovery-startup and 0.5.1 changes have not yet passed a fresh CI run.
- No live Wayland/labwc session or actual user interaction test.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Welcome stores desktop profile preferences only; it does not change system locale, keyboard configuration, timezone, network, users or security settings.
- Mine Settings has a small set of real local preferences. Display, audio, network, Bluetooth, power, users, language, accessibility, security, maintenance and cloud service backends remain pending.
- Custom window management, widgets, notifications and multi-monitor controls remain pending; labwc supplies the underlying window management.

## Architecture boundary

labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.


## System service integration — source implemented, CI pending

- Added asynchronous service command execution through QProcess with a six-second execution bound and visible failure/unavailable states.
- NetworkManager: reads Wi-Fi radio and general connection state with nmcli; Mine Settings can enable or disable the Wi-Fi radio. It does not yet manage saved networks or credentials.
- PipeWire/WirePlumber: reads the default output volume with wpctl and provides mute/unmute and volume controls. The slider currently applies an explicitly selected value; it does not yet initialize from the live volume.
- BlueZ: reads controller information with bluetoothctl and provides Bluetooth power on/off controls.
- labwc/wlroots display: reads connected output information through wlr-randr. Resolution, scaling and output power changes remain deliberately read-only until safe selection and recovery behavior is implemented.
- Desktop status area reports whether each command-backed service query is available; it does not claim that a network is connected or that an audio device is playing.
- Added package dependencies for NetworkManager, PipeWire, WirePlumber, BlueZ tools and wlr-randr. Package/CMake version is 0.6.0.
- CI static source assertions were expanded for the new service integrations. A fresh CI run is required before these changes can be marked tested.
- No real hardware/service interaction or live labwc session has yet been verified.
