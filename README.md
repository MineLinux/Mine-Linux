# MineLinux

MineLinux is an independent Arch Linux-based operating-system project. Its first major component is **MLDE (MineLinux Desktop Environment)**, a standalone desktop environment developed and tested on standard Arch Linux before integration into the MineLinux ISO.

## MLDE

MLDE uses Qt 6/QML on Wayland with labwc as its compositor. The shell builds on an original inventory-inspired visual language, a nine-slot hotbar, launcher, settings and monitoring surfaces, application discovery, native window tracking and a system bridge. External-window tracking uses the wlroots foreign-toplevel Wayland protocol supported by labwc.

The Arch package is named `mlde`. It installs the `mlde-shell` executable and the `mlde.desktop` Wayland session entry. The former `minede-session` and `minede-shell` commands remain as compatibility wrappers during the transition.

See [MLDE Arch Linux development](docs/DEVELOPMENT.md) for dependencies, build instructions, CI coverage, packaging and known limitations. The [upstream component register](docs/UPSTREAM_COMPONENTS.md) records third-party licences and attribution requirements.

## Product and licensing

MineLinux is intended to become a complete, general-purpose Linux distribution with a first-party desktop and application ecosystem. Original MineLinux software is licensed under GPL-3.0-or-later; third-party components and assets retain their own licenses.

MineLinux is independent and is not affiliated with, endorsed by, or sponsored by Mojang Studios or Microsoft. No Minecraft game files, protected textures, panorama artwork, fonts, sounds or logos are bundled without documented redistribution permission.

## Platform architecture

- Arch Linux, systemd, pacman and Archiso
- Wayland and labwc
- Qt 6/QML and XWayland
- SDDM-compatible Wayland session
- NetworkManager
- PipeWire/WirePlumber
- BlueZ
- Native Arch packages and Flatpak
