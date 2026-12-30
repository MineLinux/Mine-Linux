# MineDE — Arch Linux development

MineDE is the independent desktop environment being built for MineLinux. This branch is designed to install on a normal Arch Linux system before any MineLinux Archiso backend work begins.

## Architecture

- Qt 6 / QML shell and native C++ system bridge.
- Wayland session managed by labwc.
- XWayland remains available through the compositor/session environment for legacy applications.
- NetworkManager, PipeWire/WirePlumber and BlueZ are optional integrations; absent services are reported as unavailable.
- The hotbar obtains real external-window metadata from labwc through the standard `wlr-foreign-toplevel-management-unstable-v1` Wayland protocol. MineDE does not depend on a fictional labwc IPC socket or Sway IPC.
- The protocol XML is supplied by Arch's `wlr-protocols` package and bindings are generated at build time with `wayland-scanner`.

labwc intentionally uses Wayland protocols rather than compositor-specific IPC. Its [integration guide](https://labwc.github.io/integration.html) identifies foreign-toplevel management as the mechanism used by taskbars and docks.

## Build on Arch Linux

Install the development stack:

    sudo pacman -Syu
    sudo pacman -S --needed base-devel cmake ninja pkgconf qt6-base qt6-declarative qt6-wayland wayland wlr-protocols labwc

Build and test:

    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
    cmake --build build
    ctest --test-dir build --output-on-failure
    sudo cmake --install build

Or build the Arch package from the repository:

    cd packaging/arch
    makepkg -si

Run MineDE as a normal user in a Wayland session:

    minede-session

A display manager is not required for development; start the session from a TTY or an existing graphical test environment. Do not run the desktop shell as root.

The Arch CI workflow also builds an x86_64 Arch package. Download the `minede-arch-package` artifact from the latest successful workflow run, verify it with `sha256sum -c SHA256SUMS`, and install it with:

    sudo pacman -U minelinux-desktop-0.2.0-1-x86_64.pkg.tar.zst

The test package artifact is retained for one day. It is a development build, not an official MineLinux release.

## Current implementation

- Qt Quick desktop shell with a nine-slot hotbar, launcher, quick settings and first-run welcome surface.
- Native Linux metrics and best-effort NetworkManager, PipeWire and BlueZ controls.
- Native Wayland foreign-toplevel client for real external-window enumeration and state tracking.
- Hotbar integration that displays running external windows and requests activation through the Wayland protocol.
- Desktop-file application discovery, safe direct process launching, persistent favorites and recent-app ordering.
- Arch PKGBUILD and clean Arch Linux CI workflow.

## Bootable Arch VM test ISO

The `.github/workflows/minede-arch.yml` workflow builds the MineDE package, creates a temporary local pacman repository, layers the MineDE package into the upstream Archiso releng profile, and produces a bootable x86_64 Arch Linux live ISO. The ISO automatically logs in as the unprivileged `liveuser` on tty1 and starts the MineDE labwc session.

Download the `minede-arch-vm-iso` artifact from the latest successful workflow run. Verify the matching SHA-256 file before booting. The ISO artifact is retained for one day and is intended for VM testing only; it is not a MineLinux release or an installer. It does not write to a VM disk automatically.

## Known limitations — not yet complete

The foreign-toplevel client is a first implementation and still requires a successful Arch build and interactive labwc validation. Its actions are protocol requests; the compositor and target application ultimately decide whether a request can be fulfilled.

The existing in-shell app panels are still shell surfaces, not separate native Wayland application windows. Drag-reordering, independent layer-shell panel placement, multi-monitor policy, lock/login, panorama studio and the full Mine Settings application suite remain staged work. Do not present these as complete.

## Validation policy

The Arch Linux CI job performs a clean dependency installation, CMake configure/build, source-contract tests and staged install-manifest check. A successful CI build does not replace interactive testing on Arch Linux hardware or a VM. Test window enumeration, activation, closure, minimize/maximize, multi-monitor behavior, suspend/resume and graceful operation when the foreign-toplevel protocol is unavailable.

## Safety and compatibility

- No disk-writing or installer functionality is included.
- No privileged helper is installed and no system service is enabled automatically.
- Third-party application icons and assets are not modified or redistributed.
- Missing system services and optional utilities must remain non-fatal.
