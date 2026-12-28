# Build and ISO Engineering

Maintain a source-controlled Archiso profile with explicit package lists, bootloader settings, overlays, hooks and scripts. Separate live and installed defaults. Record archiso, kernel, Qt, labwc, SDDM and Calamares versions. Never bundle credentials or machine-specific data.

## Workflow
1. Verify repository, branch, commit and working-tree changes.
2. Review profile, packages, hooks, services and overlays.
3. Run config validation, shell lint and packaging checks.
4. Build to a versioned output path; capture full logs and exit code.
5. Generate and independently verify SHA-256.
6. Boot in a disposable UEFI VM.
7. Test live desktop and real installer.
8. Install to disposable virtual disk, reboot and validate.
9. Archive manifest, logs, checksum and test evidence.

## Calamares gate
A config file or launcher is not an installer. Require a real package/build artifact from verified upstream source, MineLinux branding/config/modules, safe partition review, encryption/dual-boot safeguards and working Arch deployment installing bootloader, packages, user, locale, timezone, network and desktop session. Capture actionable logs.

A successful ISO build is necessary but insufficient. Test live boot, SDDM, desktop, install, reboot, login, networking, audio, graphics, apps, updates, backup and recovery. Never publish an unverified image.
