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



## System service integration — source implemented, automated validation pending

- Structured service state is exposed through typed Qt properties for NetworkManager, PipeWire, BlueZ and wlroots display outputs; Mine Settings no longer treats raw command output as its primary state model.
- NetworkManager: parses Wi-Fi enabled state and connection state, lists saved connection profiles, and can activate a selected saved profile by validated UUID. No passwords are requested or stored.
- PipeWire: parses current default-sink volume and mute state; the slider initializes from live volume and refreshes after changes.
- BlueZ: parses controller power state, lists known devices, supports bounded 15-second discovery, pairing, connecting and disconnecting validated device addresses.
- Display: parses connected outputs, supported modes, current mode and scale. A selected output can be changed using a 15-second test window; users must confirm to keep it, otherwise the previous mode and scale are restored. Multiple outputs can be selected and configured individually; output positioning and rotation are not yet implemented.
- Commands are asynchronous, have bounded execution time, and use argument arrays rather than shell interpolation.
- Added a C++ service-bridge integration harness with mocked NetworkManager, PipeWire, BlueZ and wlr-randr command responses. It verifies parsing, device/profile discovery, command argument safety and display rollback.
- Added a headless labwc Wayland session smoke test to CI. This exercises the real compositor + Qt Wayland shell process in CI, but is not equivalent to testing physical GPU, monitor, Bluetooth radio or network hardware.
- Package/CMake version: 0.7.0.
- Latest automated validation for these changes is pending; do not treat this source implementation as tested until the new CI run succeeds.
- Physical hardware validation remains outstanding.
