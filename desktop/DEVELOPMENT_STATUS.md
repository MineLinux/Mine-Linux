# Custom desktop branch status

## Implemented in source
- Qt 6/CMake application using Qt Quick/QML.
- Full-screen desktop surface and a bottom nine-slot application bar.
- Hover labels, launcher overlay, basic search, and safe desktop-entry launch API.
- labwc session definition and shell autostart.
- Optional asset locations for the authentic Java hotbar texture and panorama.
- Arch PKGBUILD and static source-check script.
- GitHub Actions compilation and source-check workflow using an authenticated source archive.

## Verified tests
- GitHub Actions run `52317704849` completed successfully on 2026-12-28.
- CMake configured successfully in Arch Linux.
- Qt 6/QML sources were processed by qmlimportscanner and qmlcachegen.
- All 23 Ninja build steps completed, including final executable link.
- `desktop/tests/check-source.sh` passed.
- CMake emitted non-fatal Qt policy warnings for QTP0001 and QTP0004; these remain cleanup items.

## Package integration fix
- The first ISO integration run exposed a PKGBUILD source-directory overlap during `prepare()`.
- PKGBUILD was corrected to build directly from `$startdir`, avoiding the overlapping copy.
- The corrected package has not yet been verified by a completed ISO build.

## Not yet verified
- No live Wayland/labwc session has been launched or visually tested.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Settings, Mine Software, widgets, notifications, workspace controls, accessibility, multi-monitor behavior, and full system integrations are not implemented yet.

## Architecture boundary
labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
