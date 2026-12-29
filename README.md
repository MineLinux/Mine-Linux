# MineLinux

MineLinux is an independent Arch Linux-based operating-system project. Its product direction is a complete, general-purpose Linux distribution with an original desktop and first-party application ecosystem.

> MineLinux is independent and is not affiliated with, endorsed by, or sponsored by Mojang Studios or Microsoft. Minecraft is a trademark of its respective owners; references to its interfaces describe design inspiration only.

## Desktop direction

The approved architecture is a custom Qt 6/QML desktop environment on Wayland and labwc. KDE technologies may be reused selectively, but KDE Plasma is not the desktop shell. The desktop design uses an original inventory-inspired visual language, a nine-slot application bar, a Creative Inventory-inspired settings hub, and achievement-style feedback.

Protected game textures, panorama artwork, fonts, sounds, logos and game files are not bundled unless redistribution rights for the exact assets are documented. MineLinux first-party artwork is independently created.

## Repository status

The default branch currently contains the project identity and license baseline. The implementation branch establishes an initial Qt 6/QML shell foundation. It is not a complete desktop environment, installer, ISO or release.

See [Desktop development notes](docs/DEVELOPMENT.md) for architecture, build instructions and current limitations.

## Platform direction

- Arch Linux, systemd, pacman and Archiso
- Wayland and labwc
- Qt 6/QML and XWayland
- NetworkManager
- PipeWire/WirePlumber
- BlueZ
- Native Arch packages and Flatpak

## License

Original MineLinux software is intended to be licensed under GPL-3.0-or-later. Third-party dependencies and assets retain their own licenses. See LICENSE.
