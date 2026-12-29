# MineLinux Development Status

**Updated:** 2026-12-30  
**Repository:** `MineLinux/Mine-Linux`  
**Current implementation branch:** `feat/gui-first-development` (GUI-first work; based on `desktop-ui-foundation`)  
**Planning branch:** documentation/reference only; not intended to merge into main.

## Status definitions

Approved = accepted requirement. Pending = no verified implementation. In progress = implementation exists but acceptance evidence is incomplete. Implemented = integrated source/configuration exists. Tested = named test passed with evidence. Blocked = a concrete blocker is recorded.

## Repository and branch policy

- [x] Confirmed official target repository `MineLinux/Mine-Linux`.
- [x] Confirmed `feat/gui-first-development` is the active GUI-first implementation branch; `desktop-qt6-qml` remains an earlier development line.
- [x] Preserved `main`; no merge or main-branch changes were made during desktop work.
- [x] Kept planning documentation on the separate `planning` branch.
- [x] Maintained the GPL-3.0-or-later licensing baseline.

## Feature status

All requirements in `PROJECT_BLUEPRINT.md` remain approved. Documentation and partial frontend code do not imply full feature completion.

| Area | Status | Evidence / next gate |
|---|---|---|
| Arch base / Archiso | Pending | No Archiso profile or ISO workflow exists on this branch; create and validate in a dedicated build branch |
| systemd integration | Pending | Unit review, dependency ordering and boot tests |
| Wayland / labwc | In progress | Session/autostart source; headless labwc session and recovery smoke tests passed in CI #110; real display session pending |
| Qt 6/QML shell | In progress | Full-screen shell, launcher, first-run, settings, monitor and notes; CI #110 passed all build/smoke/package stages for 0.7.0 |
| SDDM | Pending | Branded login and session selection test |
| Java hotbar | In progress | Nine action slots exist; authentic licensed texture and full interaction still pending |
| Mine Welcome | In progress | Resumable local preferences; system locale/timezone/input/network/account integrations pending |
| Mine Settings | In progress | Wallpaper/date preferences work locally; system service backends pending |
| Mine Monitor | In progress | Live CPU, memory and uptime source; expanded GPU/storage/network/process metrics pending |
| Mine Notes | In progress | Local auto-save editor; cloud sync is not enabled |
| Mine Software | Pending | Arch package and Flatpak UI/backend |
| First-party applications | Pending | Launcher discovers installed desktop entries; remaining Mine apps pending |
| Mine Explorer / Ender Chest | Pending | File operations and consent-based provider integrations |
| Mine Terminal / developer tools | Pending | Terminal launch exists; SSH/SFTP and full terminal UI pending |
| Network / Audio / Display / Power / Bluetooth / Connect | In progress | NetworkManager, PipeWire, BlueZ and wlr-randr service controls exist; mocked tests pass; physical hardware validation pending |
| Security / Update / Recovery / Backup | Pending | Privileged actions, signed updates and restore tests |
| Mine Users / optional Mine Account | Pending | Local account UI and optional online account flows |
| Community / skins / achievements / marketplace | Pending | Opt-in services, privacy and moderation |
| Accessibility / Mine Language | Pending | Screen reader, keyboard, contrast, scaling, reduced motion and locale tests |
| Calamares / installer | Pending | Verified upstream package and safe deployment workflow |
| ISO qualification | Pending | UEFI boot, live desktop, install/reboot and full hardware/service matrix |

## Verified tests

- Baseline desktop CI run `52319228877` passed on 2026-12-28.
- GitHub Actions run `52488560566` (run #61) passed for commit `1bbdee7`: 31-step Ninja compile, all five QML components compiled, static source checks, five-second offscreen Qt/QML smoke test and unprivileged Arch package build (0.5.0-1).
- GitHub Actions run #110 / `52499543207` passed for exact commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642` (desktop package 0.7.0):
  - CMake configured and all 36 Ninja compile/link steps passed.
  - Mocked service bridge integration tests and service command safety checks passed.
  - labwc 0.20.3 started in a headless Wayland session; MineLinux shell remained alive.
  - labwc autostart recovery tests and static source checks passed.
  - Five-second offscreen Qt shell smoke test passed.
  - Unprivileged Arch makepkg produced `minelinux-shell 0.7.0-1` and its debug package.
- No physical GPU/display/Bluetooth/network hardware test, Archiso build, UEFI ISO boot, SDDM test, Calamares installation, or full ISO qualification is claimed.

## Blockers and constraints

- The active desktop branch currently contains no Archiso profile, no ISO build workflow, and no installer integration. The desktop package is built successfully but is not yet installed into a live ISO.
- Authentic Minecraft Java hotbar/panorama assets are not bundled until redistribution rights are verified. Do not fabricate replacement textures.
- Mine Welcome and Mine Settings must not present local preference storage as system configuration; missing service backends remain clearly marked.
- The desktop shell is a client running under labwc. Do not add a second compositor or replace the approved architecture without a documented technical reason and approval.
- Preserve safe disk handling, signed updates, least privilege and user data.

## Next engineering gates

1. Complete the GUI-first milestones on `feat/gui-first-development`: shared design system, core interactions, first-party experiences, accessibility and real Wayland/labwc runtime validation.
2. Verify the desktop package in a clean disposable Arch VM, including session startup, recovery and service integration.
3. Only after the desktop candidate passes its GUI gates, create a dedicated Archiso integration/build branch while preserving `main` and existing desktop branches.
4. Inspect and pin official Archiso tooling; add the MineLinux profile and CI ISO build with checksum verification and one-day artifact retention.
5. Integrate the verified desktop package into the live profile and ensure Mine Welcome starts without a blank desktop.
6. Boot the ISO in disposable BIOS/UEFI QEMU; validate the live desktop and installer safety.
7. Qualify install/reboot/login/network/audio/graphics/update/backup/recovery before calling an ISO release-ready.

## Custom desktop system integration (0.6.0)

- Source implemented on branch `desktop-qt6-qml`: asynchronous NetworkManager, PipeWire/WirePlumber, BlueZ and wlroots display status integration.
- Implemented controls: Wi-Fi radio on/off, default PipeWire output mute/unmute and volume setting, Bluetooth power on/off.
- Display output discovery is read-only; no risky output power switching is exposed.
- Desktop status indicators reflect whether each service tool query is available, not whether a network connection or peripheral is active.
- Added required Arch package dependencies and CI source checks.

## Custom desktop service integration (0.7.0)

- Source implementation on `desktop-qt6-qml`: structured NetworkManager, PipeWire, BlueZ and display state; saved-network activation; Bluetooth scan/pair/connect/disconnect; live audio volume and mute; per-output display mode/scale changes with automatic rollback unless confirmed.
- Added mocked service bridge integration tests and a headless labwc Wayland session smoke test to CI.
- Package version 0.7.0 is now tested by GitHub Actions run #110 as detailed above.
- Physical GPU, display, Bluetooth and network hardware validation has not been performed.

## 2026-12-29 — Desktop CI recovery

- Run #107 exposed a container execution restriction when directly executing labwc. The smoke test was changed to invoke the ELF interpreter without relaxing container security.
- Run #109 exposed a Wayland socket-name assumption; commit `dae5e680` now discovers the socket dynamically.
- Run #110 verified the correction and passed the entire desktop CI pipeline.
- See `BUILD_LOG.md` for run IDs, commit SHA and exact stage outcomes.


## 2026-12-29 — GUI-first development branch

- Created `feat/gui-first-development` from the existing `desktop-ui-foundation` branch; no changes were made to `main` and no branch was merged.
- Added `desktop/GUI_FIRST_DEVELOPMENT_ROADMAP.md` defining the approved sequence: build GUI → integrate with Arch Linux → test the complete desktop → package into ISO → validate installation.
- The existing detailed `desktop/GUI_AUDIT_AND_COMPLETION_PLAN.md` remains the subsystem backlog and source-level audit; the new roadmap is the delivery sequence.
- Updated desktop CI push and pull-request branch filters so this branch receives the same desktop checks.
- Current branch work is planning and CI wiring. No new GUI feature implementation or fresh CI success is claimed yet.
- Next: run the desktop CI on this branch, then implement the P0 shared design-system adoption and keyboard-first hotbar/launcher work with test evidence.


## 2026-12-30 — GUI-first implementation update

- Active GUI work is on `feat/gui-first-development`; branch is 12 commits ahead of `desktop-ui-foundation` and has no commits behind it.
- Five implementation commits add desktop-entry metadata discovery, launcher category/search improvements, keyboard navigation, regression assertions and accessible hotbar controls.
- Latest commit: `4f77427f68c3999aed392a2a8375c083ef6e04a0a163bf8357002b98f01dac2c`.
- Workflow run #146 (`52586097173`) passed for exact implementation commit `4f77427f68c3999aed392a2a8375c083ef6e04a0a163bf8357002b98f01dac2c`: 42 Ninja build steps, service bridge tests, command safety checks, headless labwc session, recovery tests, static source checks, offscreen smoke test and Arch package build.
- Source review found and corrected the hard-coded Dolphin assumption: Files now opens the home directory through the registered default handler; `xdg-utils` is declared as a runtime dependency.
- No change to `main`, no merge, no pull request, no ISO build and no hardware validation were performed.


## 2026-12-30 — Next GUI implementation increment

- Replaced the Files hotbar's hard-coded Dolphin desktop ID with `ShellBridge::launchFileManager()`, using Qt's default URL/file handler to open the user's home directory.
- Added `xdg-utils` to `desktop/PKGBUILD` and regression assertions for the generic handler path.
- Adopted shared `MineTheme` tokens across `Main.qml`, `MineSettings.qml`, `MineWelcome.qml`, `MineMonitor.qml` and `MineNotes.qml`; these core screens no longer contain hard-coded hex color literals.
- Added static regression checks for theme injection and absence of local palette literals.
- Launcher now restores focus to its invoking control after closing and displays an explicit empty/no-results state; static assertions cover both behaviors.
- Latest implementation test commit `2e3e2ee305a1429821948a8f2f3213d1507ca0f7654afd816505ca8ed33a1547` is covered by desktop CI run #166 (`52587912272`), pending at the time of this update. Earlier intermediate runs were cancelled as subsequent source commits superseded them; no success is claimed for this increment.
