# MineLinux Technical Architecture

## Layers
1. Distribution/image: Arch Linux, Archiso, bootloader and live environment.
2. Base: Linux kernel, systemd, udev, pacman, polkit, users and filesystem.
3. Services: NetworkManager, PipeWire/WirePlumber, BlueZ, power management and graphics drivers.
4. Session: SDDM launches the single advanced Wayland session; labwc manages surfaces; XWayland supports X11 applications.
5. UI platform: Qt 6/QML, shared components and accessible design tokens.
6. Shell: hotbar, launcher, windows, widgets, workspaces, notifications and system status.
7. Apps: Mine Settings, Explorer, Software, Terminal, Monitor and first-party suite.
8. Optional online services: Mine Account, Ender Chest, community, social and marketplace.

## Custom desktop strategy
MineLinux Desktop is developed as an independent Qt 6/QML desktop environment on Wayland/labwc. KDE technologies may be reused selectively; KDE Plasma is not the desktop shell. Follow the staged research, design, prototype, implementation and testing process in the desktop strategy documents.

## Fixed technology choices
| Concern | Component |
|---|---|
| Distribution | Arch Linux |
| Init | systemd |
| Packages | pacman |
| Image | Archiso |
| Display | Wayland |
| Compositor | labwc |
| UI | Qt 6/QML |
| X11 compatibility | XWayland |
| Login | SDDM |
| Network | NetworkManager |
| Audio | PipeWire/WirePlumber |
| Bluetooth | BlueZ |
| Apps | Arch packages and Flatpak |

Do not replace foundational components without a documented problem, alternatives analysis, security/compatibility impact, migration plan and project approval.

## Boundaries and integration
Keep privileged operations outside GUI processes. Use polkit or narrow audited services. Validate all privileged arguments. Never construct shell commands from untrusted input. Optional cloud/account services cannot be boot/login dependencies. Treat archives, media metadata, network content and marketplace packages as untrusted.

Use freedesktop standards where practical: desktop entries, notifications, portals, MIME associations and XDG directories. The shell owns global desktop state; apps own domain workflows. Settings persist through documented APIs. Widgets reserve bottom-edge space. Preserve third-party icons. Package-owned units and desktop entries must uninstall cleanly.

Use structured logs without secrets, clear errors, safe failure and recoverable updates. Define DBus/API boundaries and avoid duplicating system services.
