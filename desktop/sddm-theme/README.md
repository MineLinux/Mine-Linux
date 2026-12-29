# MineLinux SDDM theme

This is an original Qt Quick greeter theme for SDDM. SDDM remains only the
authentication/display-manager backend; this theme replaces the stock greeter
presentation. It delegates authentication to SDDM/PAM and never reads, stores,
or logs passwords.

The current theme is an integration foundation, not a release-qualified login
experience. It provides username/password entry and SDDM session selection via
the last selected session. It does not yet provide user avatars, a player model,
power controls, or the approved panorama. Those must be implemented with
original or rights-cleared assets.

## Validation gate

Before this theme can be enabled in an ISO:
- Install the matching SDDM greeter runtime and Qt Quick Controls.
- Run the greeter in test mode with this theme on the target Qt major version.
- Verify keyboard navigation, failed authentication, successful PAM login,
  session selection and multi-display behavior.
- Verify no Breeze/default greeter is shown if this theme fails to load.
- Verify the live ISO enters Mine Welcome after successful live-session login.

Do not configure automatic login or a passwordless root desktop as a workaround.


## Runtime preview test

On Arch Linux with `sddm`, `qt6-declarative` and `xorg-server-xvfb`
installed, run:

```sh
/usr/lib/qt6/bin/qmllint desktop/sddm-theme/Main.qml
xvfb-run -a sddm-greeter-qt6 --test-mode --theme desktop/sddm-theme
```

The CI smoke test runs the same greeter in a bounded Xvfb session and fails
when the theme exits unexpectedly or emits QML load/runtime errors. The
metadata explicitly selects `QtVersion=6`; without it SDDM can select the
Qt 5 greeter even when the theme imports Qt 6-compatible QML.
