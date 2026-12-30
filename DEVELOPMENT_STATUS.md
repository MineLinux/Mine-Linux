# MineDE Development Status

Updated: 2026-12-31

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
- Archiso test-image build with one-day artifacts and SHA-256 verification.

## Latest Arch CI acceptance evidence

Latest inspected run: [MineDE Arch build #135](https://github.com/MineLinux/Mine-Linux/actions/runs/52718736517), run ID `52718736517`, head commit `e00e0d5de1572720ef7323461e926e263662ea7a430786e0481c2060e7d5b307`.

- CMake configure and compile: passed.
- CTest: `1/1` test passed (`source-contracts`), 0.06 seconds.
- QML lint: passed with non-fatal `var`-hoisting warnings in `qml/Main.qml`.
- QML engine smoke test: passed (8-second offscreen run).
- Arch package: built and inspected; package metadata reports `mlde 0.2.0-1`, architecture `x86_64`; required shell/session files were present.
- Updater package: built and checked in the same workflow.
- Archiso profile validation and ISO build: passed.
- ISO structure: ISO9660 bootable image with El Torito BIOS and UEFI boot entries.
- SHA-256: `127836c4913d9bc1f1560a30f3a305115a3b9ecd23c608e9b2b5dcdd7d9abad9`; workflow ran `sha256sum -c` and reported `OK`.
- ISO artifact: `minede-arch-vm-iso`, 1,773,467,902 bytes, one-day retention.
- Package artifact: `minede-arch-package`, 3,196,452 bytes, one-day retention.
- Updater artifact: `minelinux-update-package`, 5,398 bytes, one-day retention.

### Acceptance blocker: package source pin mismatch

The latest branch head is `e00e0d5de1572720ef7323461e926e263662ea7a430786e0481c2060e7d5b307`, but `packaging/arch/PKGBUILD` still fetches source commit `3defd1c20587815334ebbfe392979d1e49802d74`. The workflow's separate source-pin checksum step references yet another commit, `37c831f0383c57c06e4d5183d6403a15c7c7d133150a94b5bcf491ab4433e2a7`. Therefore, the passing CTest run validates the branch workspace, but the produced `mlde` package is built from the older PKGBUILD-pinned source; the source-pin acceptance gate is not satisfied.

The source archive for the intended latest pin could not be retrieved in this execution environment because DNS resolution for `codeload.github.com` failed. No checksum was guessed and no PKGBUILD source pin was changed. Before signing or publishing, align the PKGBUILD source commit and checksum with the intended source and make the workflow fail closed if the package pin differs from the tested source commit.

## VM validation status

The ISO has BIOS and UEFI El Torito boot entries, but this workflow did not run QEMU boot tests. The image is a **development preview**, not a VM-validated image. Interactive boot/session testing remains pending.

## Remaining verification

- Align and verify the PKGBUILD source pin with the exact tested branch source.
- Re-run CTest and package build after pin alignment; inspect package contents and SHA-256.
- Rebuild the Archiso test ISO and verify its structure and SHA-256.
- Boot-test BIOS and UEFI with QEMU or a disposable user VM.
- Verify real labwc session startup, multi-window tracking, package install/removal, and update behavior.

## Not yet implemented

- Dedicated layer-shell desktop/panel surfaces that remain visible above/below normal application windows.
- Independent native Wayland toplevels for Mine Settings, Mine Monitor and other first-party apps.
- Drag-reordering of hotbar slots and a full application icon asset set.
- Full Mine Settings pages, lock/login, panorama studio, multi-monitor policy and complete Mine Welcome hardware setup.
- MineLinux Archiso integration, installer and OS backend changes.

## Release status

**Development branch only — not a release or complete desktop environment.** Do not sign or publish the package until the source pin matches the tested source and all package/ISO acceptance gates pass.
