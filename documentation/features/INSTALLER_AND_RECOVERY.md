# Installer, First Boot, Update and Recovery

Offer clear boot choices to try MineLinux live or install MineLinux. Install must launch real graphical setup, not a placeholder.

## Calamares
Build/package Calamares from verified upstream source. Maintain MineLinux branding/config/modules separately. Validate module order and errors. Integrate actual Arch deployment: target system, bootloader, packages, user, locale, timezone, network and desktop session.

## Disk safety
- Show disk identity, model, capacity and partition layout.
- Require explicit target selection and review before writing.
- Clearly identify erase-disk consequences.
- Support manual partitioning and tested dual-boot safeguards.
- Never resize/delete partitions without explicit confirmation.
- Never infer target from device ordering.
- Explain encryption/passphrase and recovery limitations.
- Validate UEFI system partition and bootloader target.
- Abort safely if selected target changes/disappears.

Mine Welcome is mandatory on first installed boot for language/keyboard, timezone, network, user setup, accessibility, privacy and update readiness. It must be resumable and not lock users out if optional network services are offline.

Mine Update and mine-update use pacman safely, prevent concurrent operations and report actual errors. Mine Backup verifies integrity and supports restore testing. Mine Recovery documents supported repair. Never overwrite user data without explicit confirmation.

Acceptance requires installation to a disposable UEFI VM disk, reboot, login and core service validation. A successful Calamares compile or GUI launch alone is not completion.
