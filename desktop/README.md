# MineLinux custom desktop shell

MineLinux Desktop is a custom Qt 6/QML shell for the approved Wayland + labwc
architecture. It is not Plasma, a Plasma fork, or a separate Classic desktop.

## Build on Arch Linux

```bash
sudo pacman -S --needed base-devel cmake ninja qt6-base qt6-declarative qt6-wayland gtk3 labwc
makepkg -si
```

## Frontend architecture

The QML frontend is being decomposed into reusable components rather than growing the root window into a monolith. Mine Inventory and the launcher now consume the same typed application catalogue model. `MineTheme.qml` is the central singleton for design tokens (color, spacing and radius); `MineHotbar.qml` owns the nine-slot application bar, accessible names, hover labels, focus feedback and action signals. `Main.qml` coordinates application state and delegates slot actions to the C++ shell bridge. The C++ `ApplicationCatalog` component owns freedesktop `.desktop` discovery, precedence, filtering and ordering; `ShellBridge` exposes its results to QML while retaining the system-service boundary. New visual components should consume the shared tokens and expose typed signals instead of reaching into system services directly.

## Implemented in this branch

- Full-screen Qt Quick desktop surface with optional panorama asset loading.
- Nine interactive hotbar action slots with hover labels, keyboard focus feedback and accessible names, isolated in `MineHotbar.qml`.
- `ApplicationCatalog` backend component separated from the QML-facing bridge, with explicit user-over-system precedence and filtering for hidden, `NoDisplay`, non-application, nameless and invalid-ID entries.
- Desktop-entry IDs are restricted to the same 128-character ASCII allowlist used by `ShellBridge` before any launcher metadata reaches QML. Regression tests cover valid single-character/digit-leading IDs, whitespace, command-like IDs, leading punctuation, non-ASCII IDs, overlong IDs and hidden user overrides.
- Centralized initial MineDE design tokens in `MineTheme.qml`.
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

## Login integration

An original Qt Quick SDDM theme is now packaged at
`/usr/share/sddm/themes/minelinux`. It uses SDDM/PAM for authentication and
does not handle or persist passwords. The package selects this theme through
`/etc/sddm.conf.d/10-minelinux-theme.conf`; SDDM is the authentication
backend, not the user-facing stock greeter.

The theme is an early integration foundation. It still needs target-runtime
greeter testing and a full login UX pass (user profiles, session selection,
accessibility, power controls and original/rights-cleared panorama artwork).
Do not enable SDDM in a release ISO until the custom theme is tested and a
theme-load failure cannot expose the stock greeter.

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
