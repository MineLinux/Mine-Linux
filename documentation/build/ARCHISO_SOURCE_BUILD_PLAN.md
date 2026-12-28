# Archiso Source-Based MineLinux ISO Build Plan

**Status:** Approved approach; execution must occur on a separately authorized build branch.

## Build approach

Use the official Arch Linux archiso profile/source as the starting point for the MineLinux ISO. Do not recreate the live ISO framework from scratch. Inspect the current upstream Archiso profile and tooling, then create a MineLinux-owned derivative profile in the authorized build branch.

The first build milestone is a minimal, reproducible Archiso-derived live ISO with MineLinux branding. Add the custom desktop, SDDM, services, installer and applications in controlled stages after the baseline boots.

## Branding-only Arch-to-MineLinux rename

The requested initial branding pass is a name/identity change:
- Replace user-facing Arch Linux distribution names in the copied profile's labels, menu titles, welcome text, live-session identity, release metadata and relevant artwork with MineLinux.
- Set the distribution name and release metadata consistently to MineLinux.
- Rename the ISO output/artifact to a MineLinux name.
- Update boot menu labels and visible live-session branding.
- Update the operating-system release identity file (such as /etc/os-release), issue/motd and desktop About information where applicable.

This is a branding change, not a claim that Arch Linux's upstream packages, repositories, kernel, package manager, or technical lineage have changed. Keep upstream copyright, attribution, package signatures, license notices and required Archiso references. Do not rewrite upstream source attribution or remove legally required notices. Do not replace every occurrence of the word “Arch” blindly: technical references, package names, repository URLs, copyright notices and upstream attribution must remain accurate. The resulting OS must still correctly identify its Arch Linux base in technical documentation and provenance.

## Profile work

1. Inspect upstream Archiso version, profile structure, hooks, packages, bootloader config, airootfs overlays, services and build dependencies.
2. Pin/record upstream Archiso version and source revision; retain upstream license notices.
3. Copy/adapt the appropriate official profile into the MineLinux build tree; keep modifications reviewable.
4. Change branding metadata and visible strings carefully.
5. Add only the minimum package set needed for a bootable live system.
6. Configure the advanced Wayland/labwc + Qt session and SDDM after baseline boot is confirmed.
7. Add Mine Welcome and other features incrementally.
8. Integrate the real Calamares installer only after its package and deployment workflow are verified.
9. Build with a clean work directory and retain logs/artifacts.
10. Test UEFI boot and the live desktop in QEMU before any installer disk-write tests.

## Commands and safeguards

Do not assume a profile path until the repository has been inspected. Record exact source revision and commands. Example build invocation after a valid profile exists:

```bash
sudo mkarchiso -v -w /var/tmp/mine-linux-work -o ./out ./path/to/mine-profile
```

Use disposable virtual disks for installer tests. Never attach a host disk. Never format, repartition or overwrite real disks as part of validation.

## Acceptance criteria for the first ISO

- ISO builds successfully from the documented Archiso-derived profile.
- SHA-256 checksum is generated and independently verified.
- ISO contains expected UEFI boot files and live root.
- Boot menu visibly identifies MineLinux.
- Live environment boots to the intended MineLinux session.
- SDDM login/session works.
- Network/audio/graphics basics are tested and recorded.
- Technical provenance still accurately identifies Arch Linux as the base.
- No unlicensed artwork/assets or removed upstream notices.

A successful build is not a release qualification. Installer, reboot, update, recovery, security and broader hardware tests remain separate gates.
