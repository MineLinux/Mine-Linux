# MLDE upstream component and licence register

This register covers the components MLDE directly builds against or integrates with.
It is not a substitute for checking the exact licence metadata and notices in the
Arch package versions selected for a release. MLDE does not copy source code,
themes, icons or artwork from the listed projects unless a separate notice and
source attribution is recorded here.

| Component | MLDE use | Upstream licence / obligations |
|---|---|---|
| Qt 6 Core, Gui, Qml, Quick, Quick Controls | Shell runtime and QML UI | Qt open-source modules are generally LGPL-3.0 or GPL-3.0 depending on module. Confirm each selected module in Qt's module licence matrix; dynamically link the system Qt libraries and provide the required notices/source access. |
| Wayland client | Native Wayland connection and protocol dispatch | MIT Expat. |
| wlr-protocols | Build-time XML definitions for the foreign-toplevel protocol | The XML is consumed from the Arch `wlr-protocols` package and is not vendored. The foreign-toplevel protocol carries a permissive MIT-style notice in its XML copyright block; preserve that notice in generated outputs. |
| labwc | Required Wayland compositor/session | GPL-2.0-only (the upstream repository's LICENSE file is GPL version 2). Installed as a separate Arch package; MLDE does not copy labwc code. |
| SDDM | Optional display manager and Wayland-session discovery | SDDM source is GPL-2.0-or-later. Its upstream QML files and images have separate MIT / CC BY 3.0 terms; MLDE does not bundle SDDM themes or artwork. |
| NetworkManager | Optional network radio/status integration through `nmcli` | GPL-2.0-or-later and LGPL-2.1-or-later components. |
| PipeWire | Optional audio control backend through `wpctl` | Main project sources are MIT; identified modules contain separately licensed code (including LGPL and GPL exceptions). |
| WirePlumber | PipeWire session/policy manager | MIT. |
| BlueZ | Optional Bluetooth integration through `bluetoothctl` | Mixed GPL-2.0 and LGPL-2.1 components; package notices govern the installed files. |
| XWayland | Optional X11 compatibility server provided by the OS | MIT. |
| CMake / Ninja / pkgconf | Build tools | Build-time tools only; no source from them is incorporated into MLDE. |

## Attribution and distribution rules

- MLDE's own source remains GPL-3.0-or-later.
- Runtime dependencies are installed from the user's configured Arch repositories;
  they are not copied into the MLDE package.
- Do not remove copyright, SPDX or licence notices from generated protocol bindings.
- Do not bundle third-party application icons; use the installed icon theme and the
  original desktop-entry icon name supplied by each application.
- Do not bundle Minecraft game files, textures, sounds, fonts, logos or protected
  panorama artwork. Original MineLinux assets must have documented provenance.
- Before publishing an MLR package, record the exact dependency package versions,
  licence metadata, source URLs, package SHA-256 and signing-key fingerprint.
- MLR package signatures and pacman verification must remain enabled. The CI-only local repository is signed with an ephemeral test key to exercise
  pacman's required-signature path. It is not signed by the MLR release key and
  must not be treated as a release package. MLR publication must sign with the
  official release key and publish a matching SHA-256 manifest.

## Upstream references

- Qt licensing: https://doc.qt.io/qt-6/licensing.html
- Wayland FAQ and licence: https://wayland.freedesktop.org/faq.html
- labwc: https://github.com/labwc/labwc
- SDDM: https://github.com/sddm/sddm
- NetworkManager: https://github.com/NetworkManager/NetworkManager
- PipeWire: https://github.com/PipeWire/pipewire
- WirePlumber: https://github.com/PipeWire/wireplumber
- BlueZ: https://github.com/bluez/bluez
- wlr-protocols: https://github.com/swaywm/wlr-protocols
