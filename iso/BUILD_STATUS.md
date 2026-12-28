# ISO branch status

## Implemented in source
- Reproducible profile bootstrap from official Archiso `releng` at a recorded upstream revision.
- MineLinux ISO metadata and limited boot-menu label branding.
- Live-session package list for labwc, SDDM, Qt 6/QML and core system services.
- MineLinux live OS identity and temporary live-user configuration.
- SDDM session entry for labwc and shell autostart.
- Build script checksum generation.

## Not yet verified
- No ISO has been built in this execution environment: it has no checked-out repository, Arch Linux build host, root package-management access, or QEMU test environment.
- The desktop package must be built and made available to the ISO build before the live session can start successfully.
- SDDM autologin, live user provisioning, boot labels, and service presets require an actual Archiso build and boot test.
- Calamares installer and all disk-operation safeguards remain unimplemented.

## Release gate
Do not publish or call this ISO complete until it boots in UEFI and BIOS where supported, launches the graphical session, and passes the disposable-disk install/reboot/network/audio/graphics/update/recovery test matrix.
