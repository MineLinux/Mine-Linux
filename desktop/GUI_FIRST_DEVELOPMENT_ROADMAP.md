# MineLinux GUI-First Development Roadmap

**Status:** Approved execution plan; initial launcher/hotbar implementation is committed on `feat/gui-first-development`; latest CI verification is pending.
**Repository:** `MineLinux/Mine-Linux`
**Product target:** A complete custom MineLinux desktop environment, not a static theme or mockup.
**Desktop stack:** Qt 6/QML + Wayland + labwc, with XWayland compatibility.

## Mission

The GUI is the product surface users experience every day. The ISO is only the delivery format. Development therefore proceeds in this order:

1. Build the MineLinux GUI.
2. Integrate it with the Arch Linux system.
3. Test the complete desktop.
4. Package the verified desktop into an ISO.
5. Validate installation and post-install operation.

Do not use repeated ISO rebuilds as a substitute for completing or testing desktop functionality. Keep ISO work limited to the integration and release gates below until the desktop reaches the required maturity.

## Architecture constraints

- Keep the approved Arch Linux, systemd, pacman, Archiso, Wayland, labwc, Qt 6/QML, XWayland, NetworkManager, PipeWire/WirePlumber and BlueZ foundation.
- labwc remains the compositor/window manager. The MineLinux shell is a Wayland client; do not introduce a second compositor.
- Do not replace the custom desktop with KDE Plasma or GNOME.
- Reuse mature KDE technologies selectively only after evaluating compatibility, licensing, footprint and maintenance.
- Keep privileged operations outside the shell process and behind narrow, authorized system interfaces.
- Use real service state. A control is not implemented merely because it looks interactive.
- Keep local desktop operation independent of Mine Account, cloud providers and network access.
- Preserve upstream third-party application names and icons.
- Use original or rights-cleared artwork, fonts, sounds and panorama assets. User-imported panoramas must remain user-controlled.
- Preserve every approved MineLinux feature. Mark features as planned, implemented, tested or blocked; never silently drop them.

## Phase 1 — Build the GUI

### 1.1 Establish a reliable shell foundation
- Retain the existing Qt 6/QML shell, shared design tokens and reusable components.
- Make shared theme and primitives the common language across Main, launcher, Mine Settings, Mine Welcome, Mine Monitor and Mine Notes.
- Establish consistent loading, empty, unavailable, disabled, error and success states.
- Keep the shell responsive and non-blocking; service work must run asynchronously.

**Exit gate:** Qt/CMake build, QML compilation, source checks and offscreen smoke test pass.

### 1.2 Complete core desktop interactions
- Hotbar: nine slots, original icons, labels on hover and accessible equivalents, keyboard navigation, pinned/running/active state only when backed by real task data.
- Launcher: focus management, search, categories/favorites/recent states where persisted data exists, keyboard navigation, launch failure feedback and safe desktop-entry ID validation.
- Shell: top panel, status indicators, workspaces and active-window information only when supported by actual integrations.
- Windows: use labwc for actual window management; add consistent MineLinux first-party window presentation without reimplementing a compositor.
- Widgets and notifications: implement only with real backing services and reserved layout space.
- Panorama: central shared engine for welcome/login/lock/desktop surfaces; support original/licensed defaults and user-imported panorama environments.

**Exit gate:** core shell flows work by keyboard and pointer; no placeholder glyphs or fabricated running/service states remain.

### 1.3 Complete first-party experiences
- Mine Settings: searchable inventory-style navigation, real appearance controls, device/service state, safe confirmations and actionable error feedback.
- Mine Welcome: required first-run flow; detect hardware and available services; clearly distinguish saved preferences from system settings actually applied.
- Mine Monitor: trustworthy read-only hardware/system diagnostics.
- Mine Notes: local-first persistence.
- Continue the approved application roadmap: Mine Explorer, Mine Software, Mine Terminal, Mine Network, Mine Audio, Mine Display, Mine Power, Mine Bluetooth, Mine Connect, Mine Security, Mine Update, Mine Recovery, Mine Backup, Mine Users, Mine Photos, Media, Calendar, Calculator, NoteBlock and accessibility/language tools.
- Do not expose an application as complete until its user workflow and backend behavior exist.

**Exit gate:** each shipped screen has documented behavior, error states, keyboard access and test evidence.

### 1.4 Accessibility and visual quality
- Visible focus, logical tab order, accessible names and keyboard equivalents.
- Consistent Escape and focus restoration behavior.
- Contrast-safe text and UI boundaries; no color-only status.
- Reduced-motion support and non-essential animation.
- Test 1280×720, 1920×1080 and 2560×1440, including 100%, 125%, 150% and 200% scaling.
- Verify icon fallback and labels without relying on hover alone.

**Exit gate:** accessibility checklist and responsive screenshots/test notes are attached to the change.

## Phase 2 — Integrate with Arch Linux

- Build a reproducible Arch package for the desktop shell and its runtime assets.
- Integrate the session with labwc and systemd without showing users an unexplained blank screen if the shell fails.
- Keep a safe recovery path and collect useful diagnostics.
- Integrate NetworkManager, PipeWire/WirePlumber, BlueZ, display configuration and other supported services through validated, narrow interfaces.
- Ensure package dependencies, permissions, desktop entries, icons, QML modules and assets are complete.
- Verify clean installation and upgrade from a fresh Arch environment.
- Confirm XWayland application compatibility and preserve upstream app identity.

**Exit gate:** package installs cleanly in a disposable Arch VM; session starts, exits and recovers predictably; service integrations report truthful states.

## Phase 3 — Test the complete desktop

Run and record:
- Build, static/source checks, QML compile/load and C++ unit/integration tests.
- labwc Wayland session startup, login, shell restart/recovery and shutdown.
- Launcher, hotbar, focus, keyboard navigation and app launching.
- Mine Settings, first-run wizard, preferences and persistence.
- Network, audio, Bluetooth and display state/action/error paths.
- Multi-monitor, scaling, XWayland and common input devices where infrastructure permits.
- Performance, memory use, accessibility and security boundaries.
- Physical hardware checks separately from VM/CI checks.

**Exit gate:** all P0/P1 desktop acceptance criteria pass; failures are fixed or explicitly documented as blockers. CI/offscreen tests must not be represented as physical hardware validation.

## Phase 4 — Package the desktop into the ISO

Only after Phase 3's desktop gate:
- Integrate the verified package and dependencies into the Archiso profile.
- Include the live session, required first-boot experience and safe installer entry.
- Keep live and installed system behavior consistent.
- Ensure install is never offered as functional until the installer is verified.
- Preserve checksum verification and one-day workflow artifact retention.
- Maintain separate quick preview builds and full release-candidate builds; quick previews are never called validated releases.

**Exit gate:** reproducible ISO build and checksum verification pass.

## Phase 5 — Validate installation

In disposable virtual machines and supported hardware where available:
- BIOS and UEFI boot.
- Live desktop and first-run flow.
- Installer review, disk selection, encryption and dual-boot safeguards.
- No automatic or hidden destructive disk operations.
- Install, reboot, login and desktop startup.
- Networking, audio, graphics, applications and updates.
- Recovery and rollback paths.
- Capture logs and evidence for every test.

**Exit gate:** installation and post-install acceptance matrix passes. A successful ISO build alone is not release approval.

## Delivery milestones

| Milestone | Deliverable | Required evidence |
|---|---|---|
| G1 — Shell consistency | Shared design system adopted by all current screens | Build + QML + source tests |
| G2 — Core interaction | Keyboard-first hotbar, launcher and shell navigation | Automated and manual interaction checks |
| G3 — Core settings | Truthful service state, safe operations and first-run flow | Mocked and live integration checks |
| G4 — Desktop candidate | First-party apps, accessibility and responsive behavior | VM/hardware test report |
| G5 — Arch integration | Installable desktop package and working labwc session | Clean Arch VM install/session logs |
| G6 — ISO candidate | Archiso containing verified desktop | ISO checksum + BIOS/UEFI smoke tests |
| G7 — Installation candidate | Safe install and verified post-install system | Full installation acceptance report |

## Project tracking rules

- Keep `desktop/GUI_AUDIT_AND_COMPLETION_PLAN.md` as the detailed subsystem audit and task backlog; this roadmap defines the end-to-end delivery sequence.
- Update `desktop/DEVELOPMENT_STATUS.md`, root `DEVELOPMENT_STATUS.md` and `BUILD_LOG.md` with actual outcomes as work progresses.
- Record exact commands, CI run IDs, failures, root causes, fixes and retest results.
- Preserve user changes and existing branches. Work on this feature branch; do not merge it or change the default branch without explicit approval.
- Never report planned work as implemented, a successful compile as a complete GUI, or a built ISO as a validated release.
- If a stage is blocked, continue independent safe work and record the blocker.

## Immediate execution order

1. Review the current QML screens and ShellBridge against the existing GUI audit.
2. Keep the 0.7.0 service-test include-path fix protected by the successful run #110 baseline; verify every new GUI commit with CI.
3. Complete launcher behavior: generic file-manager launch, favorites/recent apps, empty/loading states and focus restoration.
4. Adopt shared design tokens across Main, launcher, Settings, Welcome, Monitor and Notes.
5. Complete keyboard-first hotbar behavior and replace placeholder glyphs with original/licensed icons.
6. Improve Mine Settings and Mine Welcome state correctness.
7. Implement the real top panel/quick settings and shared panorama engine.
8. Expand first-party applications in approved priority order; run the complete desktop validation matrix before returning to ISO work.
