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
| Wayland / labwc | In progress | Session/autostart source and recovery terminal fallback; live session test pending |
| Qt 6/QML shell | In progress | Full-screen shell, launcher, first-run, settings, monitor and notes; CI #61 passed for 0.5.0 |
| SDDM | Pending | Branded login and session selection test |
| Java hotbar | In progress | Nine action slots exist; authentic licensed texture and full interaction still pending |
| Mine Welcome | In progress | Resumable local preferences; system locale/timezone/input/network/account integrations pending |
| Mine Settings | In progress | Wallpaper/date preferences work locally; system service backends pending |
| Mine Monitor | In progress | Live CPU, memory and uptime source; CI #61 passed |
| Mine Notes | In progress | Local auto-save editor; CI #61 passed |
| Mine Software | Pending | Arch package and Flatpak UI/backend |
| First-party applications | Pending | Launcher discovers installed desktop entries; remaining Mine apps pending |
| Mine Explorer / Ender Chest | Pending | File operations and consent-based provider integrations |
| Mine Terminal / developer tools | Pending | Terminal launch exists; SSH/SFTP and full terminal UI pending |
| Network / Audio / Display / Power / Bluetooth / Connect | Pending | Real service integration and hardware tests |
| Security / Update / Recovery / Backup | Pending | Privileged actions, signed updates and restore tests |
| Mine Users / optional Mine Account | Pending | Local account UI and optional online account flows |
| Community / skins / achievements / marketplace | Pending | Opt-in services, privacy and moderation |
| Accessibility / Mine Language | Pending | Screen reader, keyboard, contrast, scaling, reduced motion and locale tests |
| Calamares / installer | Pending | Verified upstream package and safe deployment workflow |
| ISO qualification | Pending | UEFI boot, live desktop, install/reboot and full hardware/service matrix |

## Verified tests

- Baseline desktop CI run `52319228877` passed on 2026-12-28.
- GitHub Actions run `52488560566` (run #61) passed for commit `1bbdee7`: 31-step Ninja compile, all five QML components compiled, static source checks, five-second offscreen Qt/QML smoke test and unprivileged Arch package build (0.5.0-1).
- Recovery terminal startup, QTP0001 policy and package 0.5.1 were added after run #61; a fresh CI result is pending.
- No live Wayland/labwc session, installer run or full ISO qualification is claimed.

## Blockers and constraints

- Authentic Minecraft Java hotbar/panorama assets are not bundled until redistribution rights are verified. Do not fabricate replacement textures.
- Mine Welcome and Mine Settings must not present local preference storage as system configuration; missing service backends remain clearly marked.
- The desktop shell is a client running under labwc. Do not add a second compositor or replace the approved architecture without a documented technical reason and approval.
- Preserve safe disk handling, signed updates, least privilege and user data.

## Next engineering gates

1. Complete CI for package 0.5.1 and recovery startup.
2. Run the desktop in a real Wayland/labwc session and validate first boot, launcher, application discovery, monitor, notes, preferences and fallback behavior.
3. Integrate the desktop package into the Archiso profile and validate UEFI live boot.
4. Continue real system service backends and first-party applications.
5. Qualify installation, reboot, login, networking, audio, graphics, updates, backup and recovery before calling an ISO release-ready.


## Custom desktop system integration (0.6.0)

- Source implemented on branch `desktop-qt6-qml`: asynchronous NetworkManager, PipeWire/WirePlumber, BlueZ and wlroots display status integration.
- Implemented controls: Wi-Fi radio on/off, default PipeWire output mute/unmute and volume setting, Bluetooth power on/off.
- Display output discovery is read-only; no risky output power switching is exposed.
- Desktop status indicators reflect whether each service tool query is available, not whether a network connection or peripheral is active.
- Added required Arch package dependencies and CI source checks.
- Verification status: fresh CI for 0.6.0 is pending; no live Wayland/labwc or real hardware validation has been performed.

 
## Custom desktop service integration (0.7.0)

- Source implementation on `desktop-qt6-qml`: structured NetworkManager, PipeWire, BlueZ and display state; saved-network activation; Bluetooth scan/pair/connect/disconnect; live audio volume and mute; per-output display mode/scale changes with automatic rollback unless confirmed.
- Added mocked service bridge integration tests and a headless labwc Wayland session smoke test to CI.
- Automated validation for 0.7.0 is pending. Physical GPU, display, Bluetooth and network hardware validation has not been performed.


## 2026-12-29 — Desktop CI recovery (0.7.0)
- Run #107 / `52498329775`: CMake configure, all 36 compile/link steps, mocked service bridge integration and service command safety checks passed.
- Run #107 failed when the Docker-contained CI runner attempted to execute the installed labwc ELF: `Operation not permitted` (exit 126). The file was mode 0755 on an overlay mount without a `noexec` option. This is currently classified as a CI execution restriction; it is not evidence of a shell/QML defect.
- Commits `d427921` and `f5846df` adjust the headless labwc smoke launcher to invoke labwc through its ELF interpreter and remove a direct-execution diagnostic that would otherwise fail before the smoke test.
- CI validation of this correction is pending. Do not mark 0.7.0 tested until the current-head workflow completes all stages.
- The offscreen QML smoke test, source checks and unprivileged package build remain unverified for 0.7.0 because run #107 stopped before those stages.

- Follow-up run #108 / `52498728094` failed at the old workflow's direct `labwc --version` diagnostic, before reaching the revised smoke script. It does not test the ELF-loader workaround. Current-head run #109 / `52498732751` is the first run using the revised workflow and remains pending final log inspection.

- Run #109 / `52498732751`: the ELF-loader workaround worked and labwc started its headless output, but the test expected a preselected socket name while labwc created `wayland-0`. Commit `dae5e680` now discovers the socket dynamically. Current-head validation is pending; no 0.7.0 full CI pass is claimed.
