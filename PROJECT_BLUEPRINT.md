# MineLinux Master Feature Blueprint

**Status:** Approved requirements baseline. This document is not implementation evidence.

## Vision
MineLinux is a complete, polished, secure, customizable, gaming-capable Arch Linux distribution for general users, developers and gamers. Minecraft inspires an original visual/interaction language; MineLinux remains a real Linux OS with normal Linux application and system compatibility.

## Approved desktop development strategy
Develop MineLinux Desktop as a custom Qt 6/QML desktop environment on Wayland and labwc. Reuse mature KDE libraries/technologies selectively where they improve stability or integration; do not use KDE Plasma as the desktop or create a Plasma fork. Windows/macOS usability patterns may inform workflows, while MineLinux retains its own Minecraft-inspired identity. See documentation/design/MINELINUX_DESKTOP_STRATEGY.md and documentation/design/HOW_TO_DEVELOP_AN_OS_UI.md.

## Approved foundation


The official pacman repositories enabled by default are core, extra and
multilib. The live system uses the standard Arch mirrorlist and follows the
rolling release stream; build-time archive snapshots are not retained as a
runtime pin.

Arch Linux; systemd; pacman; Archiso; Wayland; labwc; Qt 6/QML; XWayland; SDDM; NetworkManager; PipeWire/WirePlumber; BlueZ; native Arch packages and Flatpak. Preserve these choices unless an evidenced technical reason and approved change justify replacement.

## Desktop and visual identity
- One advanced desktop environment. No separate MineLinux Classic desktop or classic GUI.
- SDDM is the graphical login manager for the advanced session; customize its appearance only after reliable integration.
- Desktop shell includes authentic Minecraft Java Edition hotbar texture/interaction as the application bar, launcher, windows, widgets, workspaces and status.
- The hotbar must use the actual Java texture, not a generic rectangle or approximate hand-drawn recreation. Verify redistribution rights and record provenance.
- Mine Settings follows Java Creative Inventory navigation; Mine Software follows Bedrock Marketplace discovery/presentation.
- Minecraft panorama is the default wallpaper; Achievement Unlocked notifications are enabled by default.
- Minecraft-inspired first-party icons, inventory interfaces, themes, sounds and transitions.
- Preserve original third-party application icons unchanged. Every icon has hover labels and accessible names.
- Centralize customization in Mine Settings.
- Widgets remain bottom-anchored in reserved space and must not collide with windows or each other. Wallpaper/images resize proportionally without distortion.

## First boot and shell
Mandatory Mine Welcome wizard for language/keyboard, timezone, network guidance, user/profile setup, privacy/security, accessibility and update readiness. Shell includes application search/launcher, pinned/recent apps, window management, focus, resize, minimize/maximize/close, workspaces, bottom widgets, notifications, system status and multi-monitor behavior.

## Mine Settings
Central configuration for appearance, themes, hotbar, launcher, widgets, windows, wallpaper, display, network, audio, Bluetooth, power, users, optional Mine Account, language, accessibility, security, updates, backup and recovery. Distinguish user-level settings from privileged changes.

## First-party applications
- Mine Explorer: local filesystems, directories, removable media, mounts, network locations and safe file operations.
- Ender Chest: optional cloud storage/sync, status, conflict handling, quota, pause/selective sync and privacy controls.
- Mine Terminal: terminal profiles, tabs/splits, SSH, SFTP and developer workflows.
- Mine Monitor: CPU, memory, storage, network, processes and available GPU/temperature sensors; hardware diagnostics.
- Mine Software: Arch packages and Flatpak; source, publisher, version, license, permissions, size and updates.
- NoteBlock: audio/music workspace and supported user-owned/licensed content.
- Mine Notes: local notes, search, organization, export and optional sync.
- Calculator: standard/scientific operations and keyboard support.
- Calendar: calendar views, events, timezone and optional provider sync.
- Photos: image browsing, metadata and viewing/management.
- Media: audio/video playback via supported Linux components.
- Mine Network, Mine Audio, Mine Display, Mine Power, Mine Bluetooth and Mine Connect for system connectivity/device workflows.
- Mine Security, Mine Update, Mine Recovery, Mine Backup, Mine Users and Mine Help for maintenance, account management and troubleshooting.

## Installer and lifecycle
Boot chooser offers live/try and install/setup. Install launches a real graphical Calamares installer, not a placeholder. Build/package Calamares from verified upstream source; provide MineLinux branding/configuration/modules and a real Arch deployment workflow. Support safe disk selection, explicit partition review, encryption and dual-boot safeguards. Never silently overwrite, format or resize disks. Preinstall a safe mine-update command; provide backup and recovery.

## Gaming and hardware
Plan for Intel, AMD, NVIDIA and hybrid graphics; Wayland/XWayland compatibility; controllers/input; refresh rates; audio and power behavior. Do not claim hardware support or performance without testing.

## Accounts, cloud and community
Local accounts work without online services. Mine Account is optional. Community profiles, skins, achievements, social features and marketplace are opt-in, privacy-controlled and moderated. Cloud access requires scoped permissions, secure credential handling, visible sync state, export/unlink and deletion controls. Marketplace listings disclose publisher, provenance, version, license, permissions and compatibility.

## Accessibility and language
Accessibility Centre covers keyboard navigation, focus, screen readers, high contrast, scaling, reduced motion, captions and input alternatives. Mine Language includes Minecraft-supported language choices plus playful packs such as Pirate Speak, with locale-aware formats, fallback strings and translated-layout testing.

## Ecosystem
Official website, forum, Discord, GitHub releases, GPL licensing, contribution/security guidance, release notes, checksums, signatures and third-party license inventory.

## Security and release quality
Least privilege, polkit-mediated admin actions, signed package verification, secure credentials, privacy-respecting defaults, safe destructive workflows, backup/recovery and vulnerability handling. Qualify ISO integrity, UEFI boot, live desktop, SDDM, installation to disposable UEFI disk, reboot, login, networking, audio, graphics, applications, updates, backup and recovery. A successful build alone is not release qualification.

## Status vocabulary
Approved, proposed, in progress, implemented, tested and blocked are distinct. Documentation never counts as implementation or test evidence.
