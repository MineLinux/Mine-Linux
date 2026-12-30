# MineLinux

MineLinux is an Arch Linux-based operating system with the custom MineDE desktop environment.

## Main-branch layout

The canonical source tree is organized by responsibility: `build/` contains Archiso profiles and image assembly; `core/` contains base system, boot, kernel, systemd and networking; `package-management/`, `packaging/`, `package-builds/` and `repositories/` own package creation and signed repository delivery; `desktop/` and `display-manager/` contain MineDE and login/session integration; `applications/` and `installer/` contain user-facing software and the installation system; `branding/` contains original MineLinux assets; `configs/`, `scripts/`, `tests/`, `docs/` and `releases/` contain configuration, automation, validation, documentation and release records.

## Technical guardrails

- Arch Linux, systemd, pacman and Archiso.
- Wayland, labwc, Qt 6/QML and XWayland for MineDE.
- NetworkManager, PipeWire/WirePlumber and BlueZ.
- Signed packages and repository metadata; never bypass signature checks.
- SHA-256 for package and ISO integrity.
- No automatic disk formatting; destructive installation steps require explicit review and confirmation.
- BIOS and UEFI validation remain independently runnable. Preview ISOs are not release-validated; release candidates require both boot validations and installer acceptance tests.
- Use original or appropriately licensed MineLinux branding assets.

See `CONTRIBUTING.md` and `docs/` for development guidance as those documents are established.