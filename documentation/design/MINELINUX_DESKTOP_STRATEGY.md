# MineLinux Desktop Development Strategy

**Decision status:** Approved project direction.

## Core decision

Develop **MineLinux Desktop as a completely custom desktop environment using Qt 6/QML, Wayland, and labwc**. Reuse mature KDE technologies, libraries, and proven Linux components selectively where they improve stability, accessibility, performance, or integration. Do not use KDE Plasma as the MineLinux desktop, and do not build a Plasma fork. GNOME may be studied for interaction and usability ideas, but its GTK architecture is not the chosen foundation.

The goal is an independent, polished, lightweight and complete desktop environment designed specifically for MineLinux—not another existing desktop with a Minecraft theme.

## Product experience

Combine familiar usability principles found in Windows and macOS with the approved Minecraft-inspired identity:
- Minecraft Java Edition hotbar as the desktop application bar, using authentic assets only when lawful redistribution is established.
- Creative Inventory-inspired Mine Settings.
- Bedrock Marketplace-inspired Mine Software.
- Minecraft Panorama wallpaper.
- Achievement Unlocked notifications.
- Consistent first-party applications and reusable UI components.
- Window management, resizing, workspaces, launcher, widgets, notifications and system controls.
- Centralized customization, accessibility and language controls.
- Preserve original third-party application icons.

## Technology

- Qt 6/QML for the custom shell and first-party UI.
- Wayland as the display protocol.
- labwc as compositor/window manager foundation.
- XWayland for X11 application compatibility.
- SDDM as graphical login manager.
- systemd and standard Linux service interfaces.
- NetworkManager, PipeWire/WirePlumber and BlueZ.
- KDE libraries/technologies selectively, after evaluating dependency, license, API stability, runtime footprint and maintenance cost.

## Engineering principles

1. Build a coherent desktop shell and shared component library rather than disconnected mock applications.
2. Integrate controls with real system services; visual-only controls are not complete features.
3. Prefer stable, documented Linux/freedesktop interfaces and mature upstream components.
4. Keep privileged operations in narrow polkit-authorized helpers, never in the desktop process as root.
5. Test responsiveness, accessibility, keyboard navigation, multi-monitor behavior, scaling, resource use and XWayland compatibility.
6. Keep the desktop independent of mandatory cloud services or online accounts.
7. Do not claim a component is implemented until its source and runtime behavior are verified.

## Development lifecycle

Research user workflows and upstream technology; define requirements; design and prototype interactions; implement reusable shell services/components; integrate actual Linux APIs; test on supported hardware and virtual machines; profile and optimize; document behavior and compatibility. This direction complements the broader OS UI development guide in `HOW_TO_DEVELOP_AN_OS_UI.md`.
