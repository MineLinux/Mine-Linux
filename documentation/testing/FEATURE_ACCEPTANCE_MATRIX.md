# MineLinux Feature Acceptance Matrix

This matrix is the evidence checklist for turning approved scope into tested product features. A feature is not complete merely because a menu entry or mock UI exists.

| Feature group | Minimum acceptance evidence |
|---|---|
| Hotbar and shell | Real launch/active state, hover labels, keyboard use, responsive layout |
| Wallpaper and widgets | Correct scaling; widgets bottom-anchored and never obscure app windows |
| Windows/workspaces | Move, resize, focus, minimize/maximize/close, switch workspaces |
| Mine Welcome | Mandatory first-run, offline completion, resumable state |
| Mine Settings | Settings persist, supported controls work, privileged actions authorize |
| SDDM | Login, correct advanced session, logout/relogin, failure diagnostics |
| Mine Explorer | Safe file operations, removable media, permissions, network locations |
| Ender Chest | Opt-in, selective sync, conflicts, revoke/unlink, no secret leakage |
| Terminal/SSH/SFTP | Terminal workflows, host-key verification, key permissions |
| Mine Monitor | Accurate metrics or explicit unavailable state |
| Mine Software | pacman lock safety, Flatpak permissions, install/update/remove errors |
| Included apps | Launch, core workflows, save/reopen, accessibility |
| Network/Audio/Display/Power/Bluetooth | Platform service integration and hardware absence handling |
| Security | Polkit boundary, secrets redaction, safe defaults |
| Mine Update | Full update path, lock handling, failure reporting, recovery guidance |
| Backup/Recovery | Backup integrity and restore on disposable data |
| Mine Users/Account | Authorized local user actions; optional online account |
| Community/marketplace | Consent, privacy, moderation, provenance/license display |
| Accessibility/language | Keyboard, focus, assistive tech, translation fallback |
| Calamares | Actual installation to disposable UEFI disk |
| Disk safety | Correct target identity, reviewed plan, confirmation, dual-boot preservation |
| ISO/release | Hash verification, live boot, install, reboot, services, updates, recovery |

Record commit, environment, exact procedure, actual result, logs, and retest. Mark unsupported hardware-dependent checks as not tested, not passed.
