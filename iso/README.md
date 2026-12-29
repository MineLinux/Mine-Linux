# MineLinux ISO source

This branch builds a MineLinux live ISO from the official Archiso `releng` profile.

## Build on Arch Linux

Install the build prerequisites first:

```bash
sudo pacman -S --needed git archiso rsync base-devel cmake ninja qt6-base qt6-declarative qt6-wayland gtk3 labwc xorg-server xorg-xauth
git clone https://github.com/MineLinux/Mine-Linux.git
cd Mine-Linux
git checkout iso-archiso
git fetch origin desktop-qt6-qml
sudo bash iso/scripts/build-iso.sh
```

The script fetches the Archiso source at the verified revision recorded in
`iso/ARCHISO_UPSTREAM.md`, copies the upstream `releng` profile into a
temporary work area, builds the shell package from the separate
`desktop-qt6-qml` branch, applies the MineLinux overlay, and invokes the
upstream `mkarchiso` script. It does not edit the host's installed Archiso
profile or partition any disks.

Build output is written to `out/`. Review the resulting ISO and checksum before
using it. The live desktop is the MineLinux Qt/QML session launched by SDDM.

## Scope and limitations

This is the first reproducible ISO integration layer, not a release-qualified
installer. Calamares, disk partitioning, encryption, dual-boot safeguards,
recovery, and hardware qualification remain separate acceptance items.


## Package management verification

The ISO profile enables the official Arch repositories \`[core]\`, \`[extra]\`, and
\`[multilib]\` in both the build profile and the live system's
\`/etc/pacman.conf\`. The live image includes \`pacman\`, \`pacman-contrib\`,
\`checkupdates\`, \`sudo\`, and the \`mine-update\` command.

After building, CI runs \`iso/scripts/verify-iso-packages.sh\` against the actual
ISO before uploading it. The verifier checks the ISO checksum, extracts the
SquashFS root filesystem, verifies repository activation and installed package
records, synchronizes repository databases, searches for Firefox, and tests
that \`mine-update upgrade\` routes to the complete \`pacman -Syu\` transaction.
The updater test uses a temporary harmless sudo shim; it does not upgrade the
runner or extracted image. The repository synchronization modifies only the
temporary extracted root filesystem.

Run the same check locally with:

\`\`\`bash
sudo pacman -S --needed xorriso squashfs-tools docker
bash iso/scripts/verify-iso-packages.sh out/minelinux-x86_64.iso
\`\`\`
