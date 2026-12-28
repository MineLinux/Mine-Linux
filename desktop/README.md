# MineLinux custom desktop shell

This is the first executable shell component for the approved architecture:
Qt 6/QML on Wayland, with labwc responsible for the compositor and window
management. It is not Plasma, a Plasma fork, or a separate Classic desktop.

## Build on Arch Linux

```bash
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative qt6-wayland gtk3 labwc
makepkg -si
```

## Current implementation

- Full-screen Qt Quick desktop surface.
- Bottom application bar with nine transparent interactive slots.
- Hover labels for every hotbar item.
- Launcher overlay and basic application search.
- Safe desktop-entry launching through `gtk-launch` with validated IDs and argv
  separation (no shell command interpolation).
- labwc session entry and autostart integration.
- Optional asset slots for the authentic Java hotbar texture and panorama.

## Explicitly not complete

The authentic Java hotbar texture and panorama are not bundled because their
redistribution rights have not been verified. The shell does not draw a fake
replacement. Settings, software center, notifications, widgets, workspaces UI,
accessibility controls, multi-monitor polish, and system integrations remain
future implementation work. labwc currently supplies the underlying window
management.

Run `desktop/tests/check-source.sh` for static source checks. A successful
compile and a real Wayland session test are still required before calling this
a working desktop release.
