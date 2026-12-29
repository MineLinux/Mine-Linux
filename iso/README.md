# MineLinux ISO integration

## Source and provenance

The ISO profile is derived from the official Archiso `configs/releng` profile.
The initial integration source is pinned to Archiso commit
`8e3ead17e1e5cfde503534d23be918b8787d3dd3` from
`archlinux/archiso`. The upstream profile's boot, initramfs, live-media and
systemd configuration must be preserved unless a specific MineLinux change is
documented. Keep upstream copyright and license notices.

Arch Linux package repositories are rolling. Pinning the Archiso source alone
does not make an ISO bit-for-bit reproducible. Each build must record the
Archiso commit, Archiso package version, repository snapshot/date, package
manifest, source commit and SHA-256. Do not claim reproducibility until two
independent builds have been compared.

## Required live experience

- Boot into the MineLinux-branded live environment.
- Present the original MineLinux graphical login experience, not the stock
  SDDM/Breeze theme.
- After live login, start labwc and the Qt 6/QML MineLinux shell.
- Mine Welcome must be the first-run entry point and must never leave a blank
  screen if the shell fails; preserve the existing recovery-terminal behavior.
- Do not configure passwordless root graphical login or silent automatic login
  as a shortcut.
- Do not show an Install choice in any boot menu or desktop launcher until a
  real installer is integrated and its safe disk-selection flow has passed
  disposable-VM testing.

## ISO release gates

1. Build the desktop package and verify that its SDDM theme is installed.
2. Run the theme with the same SDDM/Qt runtime used in the image; verify
   authentication failure/success, keyboard navigation, selected session and
   fallback behavior.
3. Build from the pinned upstream Archiso releng profile and the MineLinux
   overlay. Keep the upstream boot modes and attribution.
4. Verify ISO contents, package manifest and SHA-256 checksum.
5. Boot UEFI and BIOS modes in disposable QEMU guests; verify the login screen,
   live session, Mine Welcome and recovery behavior.
6. Only after the installer is real: test installation to a disposable virtual
   disk, including disk review, encryption/dual-boot safeguards, reboot and
   first login.
7. Verify networking, audio, graphics, update safety, backup and recovery.

An ISO build passing is not a release qualification. Never publish an
unverified ISO. GitHub Actions artifacts for ISO builds must expire after one
day, and checksum files must be retained alongside their matching ISO for the
same artifact lifetime.

## Current state

The Archiso source revision has been inspected and recorded, but a MineLinux
profile and ISO workflow have not yet been added. The custom SDDM theme is an
initial implementation and is awaiting CI/runtime validation. No installer is
integrated. Therefore no ISO build or Install boot option is currently
authorized for release use.
