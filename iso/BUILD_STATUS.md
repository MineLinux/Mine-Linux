# ISO branch status

## Implemented in source
- Reproducible Archiso source checkout pinned to a recorded upstream revision.
- Copies the official `releng` profile intact before applying MineLinux overlays.
- MineLinux ISO metadata and narrowly scoped boot-menu label branding.
- Build-only local pacman repository for the companion desktop package.
- Companion desktop source fetched from the separate `desktop-qt6-qml` branch and built as an Arch package.
- Live package set includes labwc, SDDM, Qt 6/QML, the MineLinux shell, NetworkManager, PipeWire and Bluetooth.
- Live user, OS identity, SDDM autologin and labwc session configuration.
- ISO SHA-256 sidecar generation.
- GitHub Actions ISO build in an isolated Arch Linux container, using authenticated source archives to support this repository's SHA-256 Git object format.

## CI history
- First CI attempts failed before the ISO build because the initial checkout action could not fetch this SHA-256-object-format repository. Replaced checkout with authenticated GitHub source archives.
- The next build reached Arch package preparation but failed in the desktop PKGBUILD: makepkg's default `$srcdir` overlapped the source tree, causing a self-copy error.
- Corrected the desktop PKGBUILD on `desktop-qt6-qml` to build directly from `$startdir`, then moved CMake's build directory outside the source tree for clean packaging. The package compiled and was created successfully, but Arch also generated a separate debug package; the ISO script initially counted both and stopped before image creation. Updated package selection to exclude `minelinux-shell-debug-*`; a fresh ISO build is required to verify the fix.

## Not yet verified
- A later CI run successfully resolved the local repository and selected `minelinux-shell`, but package installation stopped on three overlay conflicts: `/usr/lib/os-release` was owned by the base filesystem package, while the session and labwc autostart files were already owned by `minelinux-shell`.
- Removed the two duplicate shell-owned overlay files; the `minelinux-shell` package now owns its session and autostart paths. Pacman still rejected the pre-install `os-release` overlay despite `NoExtract`, so branding has been moved into Archiso's post-package `customize_airootfs.sh` hook, which edits `/usr/lib/os-release` after package installation while preserving image metadata. A fresh ISO build is required to verify the corrected profile.
- No ISO build has completed successfully yet.
- No UEFI/BIOS QEMU boot, SDDM login, live desktop launch, installer, or hardware tests have run.
- Calamares installer and disk-operation safeguards remain unimplemented.

## Release gate
Do not publish or call this ISO complete until it builds, boots in UEFI, launches the graphical session, and passes disposable-disk install/reboot/network/audio/graphics/update/recovery tests.
