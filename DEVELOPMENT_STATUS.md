# MineLinux Development Status

**Updated:** 2026-12-29  
**Repository:** `MineLinux/Mine-Linux`  
**Current implementation branch:** `desktop-qt6-qml`  
**Planning branch:** documentation/reference only; not intended to merge into main.

## Status definitions

Approved = accepted requirement. Pending = no verified implementation. In progress = implementation exists but acceptance evidence is incomplete. Implemented = integrated source/configuration exists. Tested = named test passed with evidence. Blocked = a concrete blocker is recorded.

## Repository and branch policy

- [x] Confirmed official target repository `MineLinux/Mine-Linux`.
- [x] Confirmed `desktop-qt6-qml` is the active desktop implementation branch.
- [x] Preserved `main`; no merge or main-branch changes were made during desktop work.
- [x] Kept planning documentation on the separate `planning` branch.
- [x] Maintained the GPL-3.0-or-later licensing baseline.

## Feature status

All requirements in `PROJECT_BLUEPRINT.md` remain approved. Documentation and partial frontend code do not imply full feature completion.

| Area | Status | Evidence / next gate |
|---|---|---|
| Arch base / Archiso | Pending | Reproducible profile build and live boot |
| systemd integration | Pending | Unit review, dependency ordering and boot tests |
| Wayland / labwc | In progress | Session/autostart package source exists; live session stability test pending |
| Qt 6/QML shell | In progress | Full-screen shell, launcher, application discovery, first-run and settings source; fresh CI verification pending |
| SDDM | Pending | Branded login and session selection test |
| Java hotbar | In progress | Nine action slots exist; authentic licensed texture and full interaction still pending |
| Mine Welcome | In progress | First-run flow and resumable local preferences; system locale/timezone/input/network/account integrations pending |
| Mine Settings | In progress | Searchable categories and limited local preferences; real system service backends pending |
| Mine Software | Pending | Arch package and Flatpak UI/backend |
| First-party applications | Pending | Launcher discovers installed desktop entries; Mine apps themselves remain pending |
| Mine Explorer / Ender Chest | Pending | File operations and consent-based provider integrations |
| Mine Terminal / developer tools | Pending | Terminal launch exists; SSH/SFTP and full terminal UI pending |
| Mine Monitor | Pending | Hardware/process/sensor collection and diagnostics |
| Network / Audio / Display / Power / Bluetooth / Connect | Pending | Real service integration and hardware tests |
| Security / Update / Recovery / Backup | Pending | Privileged actions, signed updates and restore tests |
| Mine Users / optional Mine Account | Pending | Local account UI and optional online account flows |
| Community / skins / achievements / marketplace | Pending | Opt-in services, privacy and moderation |
| Accessibility / Mine Language | Pending | Screen reader, keyboard, contrast, scaling, reduced motion and locale tests |
| Calamares / installer | Pending | Verified upstream package and safe deployment workflow |
| ISO qualification | Pending | UEFI boot, live desktop, install/reboot and full hardware/service matrix |

## Verified tests

- Baseline desktop CI run `52319228877` passed on 2026-12-28: CMake configure, Ninja build, static source checks, five-second offscreen Qt/QML smoke test and unprivileged Arch package build. This predates the 2026-12-29 changes.
- New frontend source changes are committed to `desktop-qt6-qml`; a fresh GitHub Actions run is queued/in progress and must pass before the new code is marked tested.
- No live Wayland/labwc session, installer run or full ISO qualification is claimed.

## Blockers and constraints

- Authentic Minecraft Java hotbar/panorama assets are not bundled until redistribution rights are verified. Do not fabricate replacement textures.
- Mine Welcome and Mine Settings must not present local preference storage as system configuration; missing service backends remain clearly marked.
- The desktop shell is a client running under labwc. Do not add a second compositor or replace the approved architecture without a documented technical reason and approval.
- Preserve safe disk handling, signed updates, least privilege and user data.

## Next engineering gates

1. Complete a clean CI build and QML runtime smoke test for the latest desktop branch.
2. Fix any actual compiler, QML or package errors shown by CI.
3. Run the desktop in a real Wayland/labwc session and validate first boot, launcher, application discovery and preferences.
4. Integrate the desktop package into the Archiso profile and validate UEFI live boot.
5. Continue real system service backends and first-party applications.
6. Qualify installation, reboot, login, networking, audio, graphics, updates, backup and recovery before calling an ISO release-ready.
