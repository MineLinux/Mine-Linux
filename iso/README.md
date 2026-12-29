# MineLinux ISO integration

## Source and provenance

The profile is derived from the official Archiso `configs/releng` profile at
`archlinux/archiso` commit
`8e3ead17e1e5cfde503534d23be918b8787d3dd3`. The build script downloads this
immutable source revision and preserves its boot modes, initramfs and live
media machinery. Only product identity, packages and documented overlays are
changed.

The workflow derives `SOURCE_DATE_EPOCH` from the MineLinux commit timestamp and
uses the last completed UTC day's immutable Arch Linux Archive snapshot for both the
build container toolchain and the packages installed into the ISO. The
Archiso package version, snapshot date, source commits and complete installed
package manifest are recorded. This pins package inputs for a given commit;
bit-for-bit reproducibility is still not claimed until two independent builds
of the same commit are compared.

## Live experience

- UEFI and BIOS boot entries present **MineLinux Live Environment** only.
- The real installer is not integrated, so there is no Install option and the
  upstream `archinstall` package is removed from the image.
- The live system reports `MineLinux Live Environment` through its `/etc/os-release` override.\n- The graphical greeter is the original MineLinux SDDM theme, not Breeze.
- SDDM remains the PAM authentication/display-manager backend.
- The greeter offers an explicit **Try MineLinux (Live)** action. It logs into
  a dedicated, unprivileged `mine-live` account. That account is not root,
  is not in wheel and has no sudo rights. Only that exact account receives
  passwordless authentication through the live-image SDDM PAM rule. Other
  root authentication is explicitly denied by the SDDM stack; other accounts
  continue through the normal Arch PAM stack. This is a user-selected
  live-session action, not automatic login.
- The session starts labwc and the Qt 6/QML shell; the shell autostart retains
  its recovery-terminal behavior.
- NetworkManager and Bluetooth are enabled. PipeWire/WirePlumber user units
  are enabled for the live session.
- Changes in the live session are volatile and are discarded at shutdown.

## ISO build

The GitHub Actions workflow builds the desktop package, creates a temporary
local package repository, derives the profile from the pinned upstream source
and builds the ISO in an Arch Linux container. It verifies SHA-256 and the
El Torito boot catalog, then boots both BIOS and UEFI variants in QEMU. The
QEMU smoke test checks the SDDM greeter, selects the explicit live-session
action and verifies that Mine Welcome appears. The ISO, checksum, package and
build manifests, and QEMU diagnostics are retained as one-day artifacts.

## Release gates

1. SDDM theme QML lint and SDDM test-mode runtime smoke must pass.
2. Build the Archiso image and verify checksum, package set and boot catalog.
3. Boot UEFI and BIOS modes in disposable QEMU guests; verify login, live
   session, Mine Welcome, networking, audio, graphics and recovery.
4. Integrate a real installer before adding any Install option.
5. Test installation only against disposable virtual disks, including disk
   review, encryption/dual-boot safeguards, reboot and first login.
6. Verify updates, backup and recovery before calling an ISO release-ready.

An ISO build passing is not a release qualification. Never publish an
unverified ISO.


## Live repositories and Mine Update

The live system enables the official Arch repositories `[core]`, `[extra]`
and `[multilib]`. Image construction uses one immutable Arch Linux Archive
snapshot for consistent package inputs, then restores the standard
`/etc/pacman.d/mirrorlist` in the booted image so Mine Update follows Arch's
rolling repositories. The temporary CI-only `[minelinux-local]` repository is
removed before the image is finalized; no CI filesystem path or snapshot pin
is left in the live system's pacman configuration.

The image includes `/usr/bin/mine-update` through the MineLinux desktop
package. It provides an interactive check/apply menu, uses pacman signature
verification, serializes its own runs with a lock, respects pacman's existing
database lock, asks pacman to display and confirm the full upgrade transaction,
and records privileged update output in `/var/log/mine-update.log`. It never
uses `--noconfirm`, deletes package locks, or performs cleanup operations.
Administrator authorization is required for package operations.
