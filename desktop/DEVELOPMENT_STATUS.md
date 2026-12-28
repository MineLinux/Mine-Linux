# Custom desktop branch status

## Implemented in source
- Qt 6/CMake application skeleton using Qt Quick/QML.
- Full-screen desktop surface and a bottom nine-slot application bar.
- Hover labels, launcher overlay, basic search, and safe desktop-entry launch API.
- labwc session definition and shell autostart.
- Optional asset locations for the authentic Java hotbar texture and panorama.
- Arch PKGBUILD and static source-check script.

## Not yet verified
- The source has not been compiled in this environment; no local repository checkout or Arch build host is available.
- No Wayland/labwc session has been launched or visually tested.
- Authentic Minecraft Java hotbar and panorama assets are not included pending verified redistribution rights.
- Mine Settings, Mine Software, widgets, notifications, workspace controls, accessibility, multi-monitor behavior, and full system integrations are not implemented yet.

## Architecture boundary
labwc is the compositor/window manager. The MineLinux Qt/QML process is the desktop shell client. Qt Wayland Compositor is not introduced as a second compositor; that would conflict with the approved labwc foundation.
