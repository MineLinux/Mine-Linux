# MineLinux ISO source

This branch builds a MineLinux live ISO from the official Archiso `releng` profile.

## Build on Arch Linux

```bash
sudo pacman -S --needed git archiso
git clone https://github.com/MineLinux/Mine-Linux.git
cd Mine-Linux
git checkout iso-archiso
sudo ./iso/scripts/build-iso.sh
```

The script fetches the Archiso source at the verified revision recorded in
`iso/ARCHISO_UPSTREAM.md`, copies the upstream `releng` profile into a
temporary work area, applies the MineLinux overlay, and invokes `mkarchiso`.
It does not edit the host's installed Archiso profile or partition any disks.

Build output is written to `out/`. Review the resulting ISO and checksum before
using it. The live desktop is the MineLinux Qt/QML session launched by SDDM.

## Scope and limitations

This is the first reproducible ISO integration layer, not a release-qualified
installer. Calamares, disk partitioning, encryption, dual-boot safeguards,
recovery, and hardware qualification remain separate acceptance items.
