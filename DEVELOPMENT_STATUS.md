# MLDE Development Status

Updated: 2026-12-30

## MLDE package identity milestone

- Product name standardized as MLDE (MineLinux Desktop Environment).
- Arch package renamed to `mlde` version `0.3.0`.
- Primary executable and Wayland session renamed to `mlde-shell`, `mlde-session` and `mlde.desktop`.
- Compatibility wrappers retain the former `minede-shell` and `minede-session` commands.
- Archiso test environment uses SDDM to start the labwc/MLDE Wayland session; GNOME/GDM are removed from the test package set.
- CI source archive is fetched by the triggering commit SHA rather than a fixed development branch.
- This milestone does not complete the desktop shell or establish VM runtime validation.

## Current direction

MLDE is being developed and packaged for standard Arch Linux first. No MineLinux Archiso backend changes are included in this branch.

## Implemented on `feat/minede-arch-compatible`

- Qt 6/QML shell build target and MLDE-named Wayland session files.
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

## Arch VM test ISO workflow added

- Added an Archiso-based live ISO build to the same GitHub Actions workflow as the MLDE Arch package build.
- The workflow layers the MLDE package into an upstream Archiso releng profile using a temporary local pacman repository.
- The live ISO is configured for SDDM autologin to `mlde.desktop` for the unprivileged `liveuser` and starts the labwc/MLDE Wayland session.
- NetworkManager and Bluetooth services are enabled for the live environment; PipeWire/WirePlumber, XWayland, Mesa, foot and Thunar are included.
- ISO and SHA-256 checksum are uploaded as `minede-arch-vm-iso` with one-day artifact retention.
- The first workflow run for this addition is queued; ISO creation and boot behavior are not yet verified.

## Rolling update service added

- Added a separate `minelinux-update` Arch package with the `mine-update` command.
- Added a root-owned systemd oneshot service running the normal signed-repository `pacman -Syu --noconfirm --needed` operation.
- Added a daily persistent systemd timer with randomized delay.
- Added a narrowly scoped polkit rule allowing an active local user to start only `mine-update.service`; it does not grant passwordless sudo or arbitrary root commands.
- Added the updater package to the MLDE Arch VM ISO build and enabled its timer in the live test image.
- Added source-contract coverage and usage/security documentation.
- Package build, polkit behaviour, timer operation and real update execution remain pending CI/VM verification.

## Pending verification

- Clean Arch Linux CMake configure and compilation for the latest branch head.
- CTest source-contract result on the latest branch head.
- QML runtime validation and screenshot review.
- Real labwc session launch on Arch Linux.
- Window tracking and focus/close/minimize/maximize behavior with multiple native and XWayland applications.
- System control behavior with and without NetworkManager, PipeWire/WirePlumber and BlueZ.
- Package installation/removal and session discovery.
- Complete Archiso profile generation and ISO checksum verification.
- Boot the generated ISO in both UEFI and BIOS VM configurations where runner capabilities permit; user VM testing remains required.

## Not yet implemented

- Dedicated layer-shell desktop/panel surfaces that remain visible above/below normal application windows.
- Independent native Wayland toplevels for Mine Settings, Mine Monitor and other first-party apps.
- Drag-reordering of hotbar slots and a full application icon asset set.
- Full Mine Settings pages, lock/login, panorama studio, multi-monitor policy and complete Mine Welcome hardware setup.
- MineLinux Archiso integration, installer and OS backend changes.

## Release status

**Development branch only — not a release or complete desktop environment.** Do not integrate this into the MineLinux ISO until Arch build and interactive session tests pass.
