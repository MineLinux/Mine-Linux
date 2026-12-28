# Testing, ISO Qualification and Release Gates

## Test levels
1. Static: formatting, shell lint, QML/C++ checks, package metadata and config.
2. Unit: application logic, models, settings persistence and service adapters.
3. Integration: DBus, NetworkManager, PipeWire, BlueZ, polkit, SDDM and session.
4. VM: live boot, installer, install-to-disk, reboot, login and updates.
5. Hardware: graphics, Wi-Fi, audio, Bluetooth, suspend, displays and gaming.
6. Release: checksum/signature, package manifest, source commit, notes and recovery plan.

## Mandatory ISO qualification
| Gate | Evidence required |
|---|---|
| Integrity | SHA-256 and artifact size |
| Boot | UEFI live boot and boot chooser |
| Login | SDDM launches advanced session |
| Desktop | Hotbar, launcher, windows, widgets, workspaces |
| Installer | Real Calamares UI and deployment |
| Disk safety | Target review, destructive confirmation, encryption/dual boot |
| Install | Disposable UEFI VM installation |
| Reboot | Installed system boots and logs in |
| Network | NetworkManager connection/recovery |
| Audio | PipeWire playback and input |
| Graphics | Display modes, scaling, rendering, XWayland |
| Apps | First-party apps launch and core workflows |
| Updates | mine-update success/failure handling |
| Recovery | Backup integrity and restore/recovery |
| Security | Privilege, signature, secrets and destructive-operation review |
| Accessibility | Keyboard, focus, labels and screen-reader checks |

Record date, tester, environment, commit, profile revision, exact commands, exit codes, ISO name/size/hash, results, logs, defects and retests.

A successful build is not proof of bootability. A live boot is not proof of installability. An installer window is not proof of successful installation. VM testing is not physical qualification. Do not publish with unresolved critical security/data-loss defects. Publish checksums, signatures, source, package manifest and known issues.
