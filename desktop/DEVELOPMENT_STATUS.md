# Custom desktop branch status

## Implemented in source
- Qt 6/CMake application using Qt Quick/QML.
- Full-screen desktop surface and a bottom nine-slot application bar.
- Hover labels, launcher overlay, basic search, and safe desktop-entry launch API.
- labwc session definition and shell autostart.
- Optional asset locations for the authentic Java hotbar texture and panorama.
- Arch PKGBUILD and static source-check script.
- GitHub Actions compilation, offscreen runtime smoke test, static checks and package build.

## Verified tests
- GitHub Actions run `52319228877` completed successfully on 2026-12-28.
- CMake configured and all 23 Ninja build steps completed, including QML compilation and executable linking.
- `desktop/tests/check-source.sh` passed.
- `desktop/tests/smoke-offscreen.sh` passed: the Qt/QML shell loaded and remained alive for five seconds using Qt's offscreen/software renderer.
- Arch `makepkg` completed successfully as an unprivileged user and produced the `minelinux-shell` package plus its generated debug package.
- Qt QML entry point is registered at the module root and loaded through `QQmlApplicationEngine::loadFromModule`.

## Not yet verified
- No live Wayland/labwc session has been launched or visually tested.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Settings, Mine Software, widgets, notifications, workspace controls, accessibility, multi-monitor behavior, and full system integrations are not implemented yet.

## Architecture boundary
labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
