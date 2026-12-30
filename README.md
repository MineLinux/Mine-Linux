# MineLinux

MineLinux is an independent Arch Linux-based operating-system project. Its first major component is **MineDE**, a standalone desktop environment that is developed and tested on standard Arch Linux before integration into the MineLinux ISO.

## MineDE

MineDE uses Qt 6/QML on Wayland with labwc as its compositor. The shell has an original inventory-inspired visual language, a nine-slot hotbar, launcher, settings and monitoring surfaces, and a native system bridge. Its external window tracking uses the standard wlroots foreign-toplevel Wayland protocol supported by labwc.

See [MineDE Arch Linux development](docs/DEVELOPMENT.md) for the exact build dependencies, commands, CI coverage and known limitations.

## Product and licensing

MineLinux is intended to become a complete, general-purpose Linux distribution with a first-party desktop and application ecosystem. Original MineLinux software is licensed under GPL-3.0-or-later; third-party components and assets retain their own licenses.

MineLinux is independent and is not affiliated with, endorsed by, or sponsored by Mojang Studios or Microsoft. No Minecraft game files, protected textures, panorama artwork, fonts, sounds or logos are bundled without documented redistribution permission.

## Platform direction

- Arch Linux, systemd, pacman and Archiso
- Wayland and labwc
- Qt 6/QML and XWayland
- NetworkManager
- PipeWire/WirePlumber
- BlueZ
- Native Arch packages and Flatpak
