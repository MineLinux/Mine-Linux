# MineLinux Desktop Development Status

**Branch:** `feat/gui-first-development`
**Updated:** 2026-12-29
**Execution focus:** GUI first; Arch integration, ISO packaging and release validation follow the desktop gates.

## Current verified baseline

- Existing desktop source is a Qt 6/CMake + Qt Quick/QML Wayland shell intended to run under labwc.
- Source includes a full-screen shell surface, optional panorama asset loading, nine hotbar action slots, launcher overlay and desktop-entry discovery/launching.
- Mine Welcome, Mine Settings, Mine Monitor and Mine Notes exist in source.
- ShellBridge contains asynchronous integration paths for NetworkManager, PipeWire, BlueZ and wlroots display outputs.
- A labwc recovery-terminal fallback exists if the shell exits or fails to start.
- Shared UI foundation components and a source-level GUI audit/completion plan are present on the base branch.

## Current CI evidence and known issue

- Earlier package 0.5.0 CI run #61 passed build, QML compilation, source checks, offscreen smoke test and unprivileged Arch package build.
- Package 0.7.0 CI run #103 failed while compiling the service-bridge test because the test target could not locate `ShellBridge.h`.
- The source branch records a corrective include-directory change, but a fresh successful CI run is still required.
- No physical hardware, full real Wayland session, complete service integration or ISO installation validation is claimed by this status.

## Current milestone

**G0 — GUI-first execution plan and isolated branch:** branch created from `desktop-ui-foundation`; end-to-end roadmap added. This is a planning/documentation milestone, not a GUI completion claim.

## Next implementation tasks

1. Re-run and fix desktop CI until the current shell and service test targets build successfully.
2. Refactor all existing screens to consume the shared design system.
3. Complete keyboard/pointer hotbar and launcher workflows; remove placeholder icons/glyphs.
4. Make settings and welcome states truthful, safe and actionable.
5. Implement top panel and quick settings using real service state.
6. Implement shared panorama engine, including user-imported panorama support.
7. Expand the approved first-party application suite.
8. Complete accessibility, responsive, Wayland/labwc and Arch package validation.

## Deferred gates

- Arch Linux integration hardening follows GUI feature completion.
- ISO packaging follows successful desktop validation.
- BIOS/UEFI, installation, reboot, networking, audio, graphics, update and recovery validation follows ISO packaging.
- Quick preview ISOs must remain clearly labelled unvalidated; only full validated release-candidate builds may be treated as release candidates.

## Architecture boundary

labwc remains the compositor/window manager. The MineLinux Qt/QML shell is a Wayland client. Do not introduce Plasma, GNOME or a second compositor. Privileged operations remain outside the shell process.
