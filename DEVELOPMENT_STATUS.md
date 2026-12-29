# MineLinux Development Status

**Date:** 2026-12-28 | **Branch:** planning (documentation/reference only; not intended for merge)

## Status definitions
Approved = accepted requirement; Pending = not verified implemented; In progress = work started; Implemented = integrated code/config exists; Tested = named test passed with evidence; Blocked = concrete blocker recorded.

## Repository baseline
- [x] Confirmed official target repository MineLinux/Mine-Linux.
- [x] Confirmed planning branch based on main.
- [x] Inspected planning branch root; it contained only initial README before this documentation work.
- [x] Previous repository README declares GPL-3.0-or-later; previous LICENSE contains GNU GPL v3 text.
- [x] Verify expected documentation paths exist in the planning branch recursive Git tree.\n- [ ] Run a Markdown link checker/rendering CI when repository CI is established.
- [ ] Establish source/build tree and CI.
- [ ] Review/port implementation only after inspecting source, history and licenses.

## Feature status
All features in PROJECT_BLUEPRINT.md are approved requirements. No implementation is inferred from this documentation.

| Area | Status | Next evidence gate |
|---|---|---|
| Arch base/Archiso | Pending | Reproducible profile build |
| systemd | Pending | Unit review and boot test |
| Wayland/labwc | Pending | Session launch/stability |
| Qt 6/QML shell | Pending | Source integration and UI tests |
| SDDM | Pending | Login/session test |
| Java hotbar | Pending | Authentic authorized texture and functional interaction |
| Mine Welcome/Settings | Pending | First-boot and settings persistence tests |
| First-party apps | Pending | Per-app implementation/tests |
| Calamares | Pending | Real package artifact and deployment |
| Installer | Pending | Disposable UEFI VM install |
| mine-update | Implemented in ISO profile; verification pending | ISO package, repository sync/search, and safe-upgrade routing checks |
| Backup/recovery | Pending | Verified restore |
| Accounts/cloud/community | Pending | Privacy/security review |
| Accessibility/language | Pending | Keyboard/screen-reader/locale tests |
| ISO qualification | Pending | Full release matrix |

## Branch policy\nThe planning branch is a documentation and planning reference. It is not intended to be merged into main. Do not merge it or create additional branches without explicit user authorization. Actual ISO implementation/build work must happen in a separate branch explicitly approved by the user.\n\n## Verified work
This branch is establishing documentation and product requirements. No OS build or runtime test is claimed by this documentation change.

## Blockers
No new implementation blocker has been tested in this documentation-only task. Previous ISO/installer failures are not fixed by writing documentation.

## Next engineering gates
1. Inspect source state and preserve changes.
2. Establish repeatable Archiso build and CI.
3. Integrate single advanced Wayland/labwc session and SDDM.
4. Build a real Calamares package artifact and integrate Arch deployment.
5. Test install to disposable UEFI VM.
6. Complete system, app, security and release qualification.


## 2026-12-29 — Functional terminal and rolling updater integration
- Implemented the `mine-update` command in the ISO profile overlay with `check`, `upgrade`, `status`, `help`, and interactive `menu` actions.
- The upgrade path uses `sudo pacman -Syu` as a full rolling-release transaction; it does not perform unsupported partial upgrades.
- Added `pacman-contrib` for the `checkupdates` utility and added a Mine Update desktop launcher.
- Updated the Qt/QML shell branch to launch `foot` directly for Mine Terminal and Mine Update; added the Ctrl+Alt+T shortcut and visible launcher actions.
- Added explicit executable permissions for the updater during ISO profile assembly.
- Status: source changes committed; desktop CI and ISO build are pending. No new ISO or runtime validation is claimed yet.


## 2026-12-29 — ISO package-management verification gate
- Updated the Archiso build profile to enable active [core], [extra], and [multilib] sections in both the build configuration and live-image /etc/pacman.conf.
- Added sudo to the live package set; pacman-contrib remains included for checkupdates. The mine-update script remains a profile overlay and its upgrade action uses the complete pacman -Syu transaction.
- Added an ISO verifier that validates the checksum, extracts the actual airootfs SquashFS, checks installed pacman/pacman-contrib and mine-update, checks active repositories, synchronizes repository databases, searches for Firefox, and tests updater command routing through a harmless sudo shim.
- Wired the verifier into the ISO workflow before artifact upload. Artifact retention remains one day.
- Status: implementation committed to iso-archiso. GitHub Actions verification must pass before these components are marked Tested. No ISO package/runtime test is claimed from source inspection alone.
