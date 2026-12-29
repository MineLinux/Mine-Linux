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
- Launcher overlay with text filtering and discovery of installed `.desktop`
  application entries from user and system application directories.
- Desktop-file ID normalization before invoking `gtk-launch`; user-hidden
  entries shadow matching system entries.
- Application launch through `gtk-launch`, using validated IDs and argv
  separation (no shell command interpolation).
- Mine Welcome first-run wizard with language, keyboard and timezone preference
  selection, saved progress, and a persistent completion gate.
- Mine Settings hub with searchable categories and locally persisted wallpaper
  and desktop-date preferences that are applied by the shell.
- Mine Monitor dashboard with live CPU utilisation, logical processor count,
  memory usage and system uptime read from Linux `/proc` interfaces. It is
  read-only and does not require elevated permissions.
- Mine Notes editor with automatic local persistence; no cloud sync is enabled.
- labwc autostart fallback: if the shell exits or is unavailable, a recovery
  terminal displays the exit status and safe diagnostic commands rather than
  leaving the user at an unexplained blank desktop.
- Explicit pending-state messaging for settings whose system service integration
  is not implemented; controls do not pretend to change system configuration.

## Known limitations

The authentic Java hotbar texture and panorama are not bundled because their
redistribution rights have not been verified. The shell remains usable without
those assets; hotbar actions are transparent overlays until an authorized
texture is supplied.

Mine Welcome currently saves desktop profile preferences only. It does not
change system locale, keyboard configuration, timezone, network, users or
security settings. Display, audio, network, Bluetooth, power, users, language,
accessibility, security, maintenance and cloud service backends remain pending.
The shell does not yet provide custom window management, widgets, notifications,
multi-monitor controls or a full MineLinux application suite; labwc supplies
the underlying window management.

Run `desktop/tests/check-source.sh` for static source checks. CI compiles the
application, runs a five-second offscreen QML smoke test and builds the Arch
package. A real Wayland/labwc session test is still required before calling
this a working desktop release.

## GUI audit and remaining work

See [GUI Audit and Completion Plan](GUI_AUDIT_AND_COMPLETION_PLAN.md) for the
source-level audit, remaining work by subsystem, safety boundaries, validation
matrix and definition of GUI completion. The plan distinguishes existing
behavior from work that still needs implementation and runtime evidence.


## GUI-first delivery roadmap

The GUI is developed and validated before it is packaged into an ISO. See
[GUI-First Development Roadmap](GUI_FIRST_DEVELOPMENT_ROADMAP.md) for the
end-to-end phases, architecture constraints, milestone gates and immediate
execution order. The detailed [GUI Audit and Completion Plan](GUI_AUDIT_AND_COMPLETION_PLAN.md)
remains the task-level backlog.
