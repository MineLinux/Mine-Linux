# MineLinux Desktop — Development Notes

## Scope of this milestone

This branch establishes the first source-controlled Qt 6/QML desktop foundation:

- A native Qt Quick shell window with an original nine-slot application bar and launcher.
- Resizable, movable in-shell application surfaces for Settings, Monitor, Explorer hand-off and Terminal hand-off.
- Persistent first-run completion and desktop preferences through Qt Settings.
- Linux metrics from procfs and the root filesystem.
- User-session controls through NetworkManager, PipeWire/WirePlumber and BlueZ command-line interfaces when installed.
- A labwc session wrapper and autostart configuration.
- An Arch PKGBUILD and source-contract test.

This is not yet a complete desktop environment or a release-ready MineLinux ISO. The shell's internal application surfaces are not independent Wayland toplevels; compositor-level window management, layer-shell desktop placement, notifications, multi-monitor policy and full system settings integration remain future work.

## Build

Dependencies: CMake 3.21+, Ninja, a C++20 compiler, Qt 6.5+ modules Core, Gui, Qml, Quick and QuickControls2, labwc.

    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build
    ctest --test-dir build --output-on-failure
    sudo cmake --install build

Run as an ordinary user inside a Wayland session:

    minelinux-shell

The shell is not intended to run as root.

## Hardware integration

The bridge invokes programs directly with argument arrays; it does not build shell command strings. Missing executables and unsupported devices are represented as unavailable. The first pass supports:

- Wi-Fi radio through nmcli radio wifi.
- Default audio sink mute/volume through wpctl.
- Bluetooth adapter power through bluetoothctl.
- CPU and memory through /proc/stat and /proc/meminfo.
- Root filesystem capacity through QStorageInfo.

These commands are best-effort user-session controls. Bluetooth authorization, PipeWire session availability, NetworkManager state and hardware presence vary by machine. No root helper or polkit action is added in this milestone.

## Asset and branding policy

All artwork in this source is original UI geometry and text. No Minecraft game files, textures, panorama, fonts, sounds or logos are bundled. The project planning branch identifies authentic game assets as blocked for redistribution unless exact permission is documented. MineLinux must remain independently branded and must not imply Mojang/Microsoft affiliation.

## Known gaps

- No full native terminal emulator or file manager is embedded; the shell launches installed native applications.
- No package manager, installer, update, backup, recovery or account workflow is represented as complete.
- No actual SDDM theme or display-manager dependency is included.
- No ISO profile is added until the separate Archiso baseline and source provenance are reviewed.
- No screenshot or runtime test is claimed by this change.
- Qt compilation, Wayland/labwc session startup and hardware integration still require validation on an Arch environment.

## Safety

Do not run the desktop as root. Do not add shell-evaluated user input to privileged commands. Do not bundle credentials or protected game assets. Keep pacman signature verification enabled. Test any installer or disk-writing workflow only against disposable virtual disks.
