# MLDE — Arch Linux development

MLDE is the independent desktop environment being built for MineLinux. This branch is designed to install on a normal Arch Linux system before any MineLinux Archiso backend work begins.

## Architecture

- Qt 6 / QML shell and native C++ system bridge.
- Wayland session managed by labwc.
- XWayland remains available through the compositor/session environment for legacy applications.
- NetworkManager, PipeWire/WirePlumber and BlueZ are optional integrations; absent services are reported as unavailable.
- The hotbar obtains real external-window metadata from labwc through the standard `wlr-foreign-toplevel-management-unstable-v1` Wayland protocol. MLDE does not depend on a fictional labwc IPC socket or Sway IPC.
- The protocol XML is supplied by Arch's `wlr-protocols` package and bindings are generated at build time with `wayland-scanner`.

See [UPSTREAM_COMPONENTS.md](UPSTREAM_COMPONENTS.md) for the upstream dependency licence register, attribution rules and release obligations.

## Build on Arch Linux

Install the development stack:

    sudo pacman -Syu
    sudo pacman -S --needed base-devel git cmake ninja pkgconf qt6-base qt6-declarative qt6-wayland wayland wlr-protocols labwc xorg-xwayland sddm

Build and test:

    cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
    cmake --build build
    ctest --test-dir build --output-on-failure
    sudo cmake --install build

The Arch package is named `mlde` and currently declares version `0.3.0`.

Or build the Arch package from the repository:

    cd packaging/arch
    makepkg -si

Run MLDE as a normal user in a Wayland session:

    mlde-session

A display manager is not required for development; start the session from a TTY or an existing graphical test environment. Do not run the desktop shell as root.

## Display-manager integration

The package installs `mlde.desktop` in `/usr/share/wayland-sessions`, which SDDM and other compatible display managers can discover. The session starts labwc as the logged-in user; the shell refuses to run as root. SDDM is optional because users may choose another compatible display manager.

## MineLinux rolling update service

The `minelinux-update` package provides the `mine-update` command, a systemd oneshot service, and a daily persistent timer. An active local desktop user can start only `mine-update.service` through a narrowly scoped polkit rule, without receiving general passwordless sudo or root command access.

Routine updates use the system pacman's normal repository signature policy and perform a complete `pacman -Syu`; no custom package download path or signature bypass is introduced. The timer runs daily with a randomized delay. Update output and failures are recorded in the system journal:

    mine-update
    mine-update --status
    journalctl -u mine-update.service

This is an initial implementation for integration testing. The service does not promise automatic rollback if an upstream package update is broken, and users should retain a recovery path and backups. The service is deliberately separate from the MLDE shell package.

## MineLinux Repository (MLR) package signing

The development workflow signs its temporary test packages and repository database with a short-lived CI-only key, then builds with pacman's `Required DatabaseRequired` policy. This validates signature enforcement; it is not the MLR release key. Before MLR publication, the release pipeline must sign the final package with the official MineLinux key, publish the matching SHA-256 checksum, and distribute the signing-key fingerprint through the trusted MineLinux channel. Never set pacman's signature policy to `Never` or `TrustAll` for installed repositories.

## Bootable Arch VM test ISO

The `.github/workflows/minede-arch.yml` workflow builds the MLDE package and the `minelinux-update` package, creates a temporary local pacman repository with required package/database signatures, layers both packages into the upstream Archiso releng profile, and produces a bootable x86_64 Arch Linux live ISO. SDDM automatically logs the unprivileged `liveuser` into the `mlde.desktop` Wayland session, which starts labwc and the MLDE shell. The live ISO grants passwordless sudo only to its ephemeral `liveuser`; that rule is not part of the installed updater package.

Download the `mlde-arch-vm-iso` artifact from the latest successful workflow run. Verify the matching SHA-256 file before booting. The ISO artifact is retained for one day and is intended for VM testing only; it is not a MineLinux release or an installer. It does not write to a VM disk automatically.

## Current implementation

- Qt Quick desktop shell with a nine-slot hotbar, launcher, quick settings and first-run welcome surface.
- Native Linux metrics and best-effort NetworkManager, PipeWire and BlueZ controls.
- Native Wayland foreign-toplevel client for real external-window enumeration and state tracking.
- Hotbar integration that displays running external windows and requests activation through the Wayland protocol.
- Desktop-file application discovery, safe direct process launching, persistent favorites and recent-app ordering.
- Arch PKGBUILD and clean Arch Linux CI workflow.
- Separate password-free routine update service package with scoped polkit authorization and daily systemd timer.

## Known limitations — not yet complete

The foreign-toplevel client is a first implementation and still requires a successful Arch build and interactive labwc validation. Its actions are protocol requests; the compositor and target application ultimately decide whether a request can be fulfilled.

The existing in-shell app panels are still shell surfaces, not separate native Wayland application windows. Drag-reordering, independent layer-shell panel placement, multi-monitor policy, lock/login, panorama studio and the full Mine Settings application suite remain staged work. Do not present these as complete.

The update service still requires package-build and runtime tests on an installed Arch VM, including signature-policy verification, polkit authorization from an active local user, timer activation, pacman lock contention and update failure reporting.

## Validation policy

The Arch Linux CI job performs a clean dependency installation, CMake configure/build, source-contract tests and staged install-manifest check. A successful CI build does not replace interactive testing on Arch Linux hardware or a VM. Test window enumeration, activation, closure, minimize/maximize, multi-monitor behavior, suspend/resume and graceful operation when the foreign-toplevel protocol is unavailable.

## Safety and compatibility

- No disk-writing or installer functionality is included.
- The updater is a fixed systemd service; the polkit rule does not authorize arbitrary commands or arbitrary systemd units.
- Routine package updates retain pacman's signature verification; do not set `SigLevel = Never` or disable repository signature checks.
- Third-party application icons and assets are not modified or redistributed.
- Missing system services and optional utilities must remain non-fatal.
