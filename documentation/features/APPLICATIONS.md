# First-Party Application Specifications

Every app requires purpose, workflows, permission boundary, storage policy, accessibility, packaging metadata and tests. Reuse shared MineLinux UI components.

- **Mine Settings:** Creative Inventory-inspired hub for appearance, themes, hotbar, launcher, widgets, windows, wallpaper, display, network, audio, Bluetooth, power, users, optional Mine Account, language, accessibility, security, updates, backup and recovery.
- **Mine Explorer:** local filesystems, removable media, mounts, network locations and safe file operations.
- **Ender Chest:** opt-in cloud sync, scoped permissions, status, conflicts, quota, pause/selective sync, offline behavior, export and unlink/delete.
- **Mine Terminal:** profiles, tabs/splits, shell integration, SSH, SFTP and developer workflows. Verify host keys; protect private keys.
- **Mine Monitor:** CPU, memory, storage, network, processes and available GPU/temperature sensors; diagnostics. Never fabricate unavailable readings.
- **Mine Software:** Arch packages and Flatpak; show source, publisher, version, license, permissions, size and updates.
- **NoteBlock:** audio/music workflows and user-owned/licensed content.
- **Mine Notes:** local notes, search, organization, autosave, export and optional sync.
- **Calculator:** standard/scientific operations, keyboard input and history.
- **Calendar:** views, events, timezone and optional provider sync.
- **Photos:** image browsing, metadata, viewing and management.
- **Media:** audio/video playback through supported Linux multimedia frameworks.
- **Mine Network, Mine Audio, Mine Display, Mine Power, Mine Bluetooth and Mine Connect:** system connectivity and device workflows.
- **Mine Security, Mine Update, Mine Recovery, Mine Backup, Mine Users and Mine Help:** security posture, maintenance, recovery, backup, local accounts and troubleshooting.

Preserve original third-party icons. Every icon has hover/accessibility labels. Use XDG paths and standard desktop integration. Never expose secrets in logs. Confirm destructive actions and explain recovery.
