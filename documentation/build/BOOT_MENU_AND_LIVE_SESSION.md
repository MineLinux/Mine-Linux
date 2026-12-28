# Boot Menu and Live Session Requirements

## Boot choices
The boot menu must clearly distinguish:
- Try MineLinux / live desktop.
- Install / graphical setup.
- Recovery or diagnostics only if implemented and validated.

The setup entry must start the actual graphical Calamares installer. It must not point to a placeholder, shell-only stub, or missing executable. If the installer cannot start, show a visible actionable error and provide a route back to the live session.

## Live environment
- Boot to a usable live system with the approved advanced Wayland/labwc desktop.
- Start SDDM and the intended session reliably.
- Provide network/audio/display services needed for a useful live experience.
- Do not require a Mine Account or cloud connection.
- Make it clear that live-session changes may not persist.
- Provide a safe desktop installer launcher as a secondary entry point.

## Boot robustness
- Validate kernel/initramfs paths and bootloader entries.
- Confirm firmware-mode support and EFI boot files.
- Ensure session startup failures are diagnosable.
- Preserve logs for boot and installer failures.
- Test ISO on disposable UEFI virtual machines before release.
