# MineDE Development Status

Updated: 2026-12-30

## Current direction

MineDE is being developed and packaged for standard Arch Linux first. No MineLinux Archiso backend changes are included in this branch.

## Implemented on `feat/minede-arch-compatible`

- Qt 6/QML shell build target and MineDE-named Wayland session files.
- labwc session startup and per-user autostart configuration.
- Native Wayland foreign-toplevel client using `wlr-foreign-toplevel-management-unstable-v1`.
- Live external-window enumeration, app ID/title/state tracking, and activate/close/minimize/maximize requests.
- Hotbar entries for running external windows and active-window indicators.
- Desktop-file application discovery from system and per-user application directories.
- Direct process launching without shell evaluation.
- Persistent favorites and recent-app ordering.
- Existing system bridge for CPU/memory/storage, Wi-Fi, audio and Bluetooth best-effort controls.
- Arch Linux PKGBUILD and Arch-container CI workflow.
- Source-contract tests and Arch build documentation.

## Pending verification

- Clean Arch Linux CMake configure and compilation for the latest branch head.
- CTest source-contract result on the latest branch head.
- QML runtime validation and screenshot review.
- Real labwc session launch on Arch Linux.
- Window tracking and focus/close/minimize/maximize behavior with multiple native and XWayland applications.
- System control behavior with and without NetworkManager, PipeWire/WirePlumber and BlueZ.
- Package installation/removal and session discovery.

## Not yet implemented

- Dedicated layer-shell desktop/panel surfaces that remain visible above/below normal application windows.
- Independent native Wayland toplevels for Mine Settings, Mine Monitor and other first-party apps.
- Drag-reordering of hotbar slots and a full application icon asset set.
- Full Mine Settings pages, lock/login, panorama studio, multi-monitor policy and complete Mine Welcome hardware setup.
- MineLinux Archiso integration, installer and OS backend changes.

## Release status

**Development branch only — not a release or complete desktop environment.** Do not integrate this into the MineLinux ISO until Arch build and interactive session tests pass.
