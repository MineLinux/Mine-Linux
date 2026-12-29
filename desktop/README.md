# MineLinux custom desktop shell

MineLinux Desktop is a custom Qt 6/QML shell for the approved Wayland + labwc
architecture. It is not Plasma, a Plasma fork, or a separate Classic desktop.

## Build on Arch Linux

```bash
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative qt6-wayland gtk3 labwc
makepkg -si
```

## Implemented in this branch

- Full-screen Qt Quick desktop surface with optional panorama asset loading.
- Nine interactive hotbar action slots with hover labels.
- Launcher overlay with basic command/application matching.
- Safe desktop-entry launching through `gtk-launch` with validated IDs and argv
  separation (no shell command interpolation).
- Mine Welcome first-run wizard with language, keyboard and timezone preference
  selection, local persistence, and a completion gate.
- Mine Settings hub with searchable categories and locally persisted appearance
  and desktop preferences.
- Explicit pending-state messaging for settings whose system service integration
  is not implemented; controls do not pretend to change system configuration.
- labwc session entry and autostart integration remain supplied by the package.

## Known limitations

The authentic Java hotbar texture and panorama are not bundled because their
redistribution rights have not been verified. The shell remains usable without
those assets; hotbar actions are transparent overlays until an authorized
texture is supplied.

Mine Welcome currently saves desktop profile preferences only. It does not
change system locale, keyboard configuration, timezone, network, users or
security settings. Mine Settings currently persists a limited set of user-level
preferences; display, audio, network, Bluetooth, power, users, language,
accessibility, security, maintenance and cloud service backends remain pending.
The shell does not yet provide custom window management, widgets, notifications,
a full installed-application model, or multi-monitor controls; labwc supplies
the underlying window management.

Run `desktop/tests/check-source.sh` for static source checks. A successful
compile, package build, and real Wayland/labwc session test are still required
before calling this a working desktop release.
