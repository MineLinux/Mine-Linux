# MineLinux ISO integration

> **Source stability review:** See [ISO_STABILITY_AUDIT.md](ISO_STABILITY_AUDIT.md) for the current source-level findings, severity, remediation order and validation limitations. The audit does not certify a bootable or release-ready ISO.

## Source and provenance

The profile is derived from the official Archiso `configs/releng` profile at
`archlinux/archiso` commit
`8e3ead17e1e5cfde503534d23be918b8787d3dd3`. The build script downloads this
immutable source revision and preserves its boot modes, initramfs and live
media machinery. Only product identity, packages and documented overlays are
changed.

The workflow derives `SOURCE_DATE_EPOCH` from the exact MineLinux commit timestamp
and reads the Arch Linux Archive snapshot, Archiso source commit and expected
Archiso package version from `build-inputs.env`. The resolved Arch container
image digest is recorded and can be pinned there. Package provenance includes
the exact MineLinux package filename and SHA-256 plus the installed package
manifest. Bit-for-bit reproducibility is not claimed until two independent
builds of the same commit are compared.

## Live experience

- UEFI and BIOS boot entries present **MineLinux Live Environment** only.
- The real installer is not integrated, so there is no Install option and the
  upstream `archinstall` package is removed from the image.
- The live system reports `MineLinux Live Environment` through its `/etc/os-release` override.
- The graphical greeter is the original MineLinux SDDM theme, not Breeze.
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
- Mine Welcome applies the selected locale, console/Wayland keyboard layout and
  timezone through a narrowly allowlisted PolicyKit helper. Unsupported
  community language packs are not silently represented as installed.
- NetworkManager and Bluetooth are enabled. PipeWire/WirePlumber user units
  are enabled for the live session.
- Changes in the live session are volatile and are discarded at shutdown.

## ISO build

The GitHub Actions workflow builds the desktop package, creates a temporary
local package repository, derives the profile from the pinned upstream source
and builds the ISO in an Arch Linux container. It verifies SHA-256 and the
El Torito boot catalog, then boots both BIOS and UEFI variants in QEMU. The
QEMU smoke test checks the SDDM greeter, selects the explicit live-session
action and verifies that Mine Welcome appears. A QEMU-only guest health unit
then checks NetworkManager connectivity, PipeWire/WirePlumber user units and
Mine Update's read-only repository transaction. Recovery behavior is exercised
by the desktop autostart regression test. The ISO, checksum, package and build
manifests, and BIOS/UEFI diagnostics are retained as one-day artifacts. ISO
build outputs are confined to `.minelinux-build/`; `ROOT` selects the workspace
and `SOURCE_ROOT` selects the source checkout.

## Release gates

1. SDDM theme QML lint and SDDM test-mode runtime smoke must pass.
2. Build the Archiso image and verify checksum, package set and boot catalog.
3. Boot UEFI and BIOS modes in disposable QEMU guests; verify login, live
   session, Mine Welcome, network connectivity, PipeWire/WirePlumber and a
   read-only Mine Update repository check. Exercise shell-crash recovery in
   the desktop regression suite. Physical GPU acceleration and hardware-specific
   graphics remain separate release qualification checks.
4. Integrate a real installer before adding any Install option.
5. Test installation only against disposable virtual disks, including disk
   review, encryption/dual-boot safeguards, reboot and first login.
6. Verify updates, backup and recovery before calling an ISO release-ready.

An ISO build passing is not a release qualification. Never publish an
unverified ISO.

## Live repositories and Mine Update

The live image enables Arch's official `[core]`, `[extra]` and `[multilib]`
repositories. The build uses a pinned Arch Linux Archive snapshot for package
inputs. Before `mkarchiso` creates the image, the live rootfs overlay receives
a separate runtime `pacman.conf` that uses `/etc/pacman.d/mirrorlist` for all
three repositories. The overlay supplies an active HTTPS Arch geo-mirror and
the build validates its template and probes the repository endpoint. No build
snapshot URL or CI-local package repository is allowed in the live
configuration.

The image includes `/usr/bin/mine-update`. It offers an interactive check/apply
menu, checks the required repositories, requests administrator authorization,
uses pacman's normal signature verification and transaction confirmation,
serializes its own runs, respects pacman's existing database lock, and logs
privileged operations to `/var/log/mine-update.log`. It does not use
`--noconfirm`, remove packages, delete locks, or perform automatic cleanup.
