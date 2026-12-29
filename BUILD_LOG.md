# MineLinux Build Log

Append chronological entries. Record exact commands, environment, exit status, relevant log excerpts, commit/artifact identifiers. Never record credentials or private user data.

## 2026-12-28 — Documentation baseline
- Repository: MineLinux/Mine-Linux
- Branch: planning
- Change: project blueprint, architecture, feature specs, build/release, security, testing, status and licensing docs.
- License reference: previous repository README declares GPL-3.0-or-later; its LICENSE contains GNU GPL v3 text. The same license text is copied here.
- Build/test: no OS build was run; documentation-only change.
- Result: GitHub recursive tree verification passed; all 17 expected Markdown/documentation/license paths exist. LICENSE length matches the previous repository's 35,129-byte file. No OS build was run.
\n## 2026-12-28 — Desktop strategy and Archiso plan\n- Added the user's OS UI development guide as documentation/design/HOW_TO_DEVELOP_AN_OS_UI.md.\n- Added approved custom Qt 6/QML + Wayland + labwc desktop strategy; KDE libraries may be selectively reused, but Plasma is not the desktop.\n- Added an Archiso-source-based ISO build plan with careful user-facing MineLinux rebranding while preserving upstream attribution and technical provenance.\n- Clarified planning is a reference-only branch and is not intended to merge. No additional branch was created.\n- No Archiso build was started because the user requires ISO work on another branch and prohibits creating branches without permission.\n

## 2026-12-28 — ISO branch implementation and CI
- Added a reproducible Archiso build script using upstream revision `8e3ead17e1e5cfde503534d23be918b8787d3dd3` and the official `releng` profile.
- Added MineLinux live identity, SDDM/labwc session setup, a live user, package overlay, and a local repository integration for the companion shell package.
- Initial CI checkout failed because GitHub Actions checkout expected SHA-1 while this repository uses SHA-256 Git objects. Workflows now download authenticated branch archives through the GitHub API.
- The next CI run failed because the ISO script checked for `git` before installing it. Reordered prerequisite installation.
- The following CI run reached package build and exposed a PKGBUILD source-directory self-copy. Corrected the PKGBUILD on `desktop-qt6-qml`; a fresh ISO build is now triggered.
- No successful ISO artifact or boot/install validation exists yet.


## 2026-12-28 — ISO package selection retry
- Archiso build dependencies installed successfully in the isolated Arch container.
- The pinned Archiso source revision was cloned and checked out successfully.
- The companion `minelinux-shell` PKGBUILD compiled successfully, including the QML cache and executable link, and produced its main package.
- The build then stopped because Arch also emitted a split debug package and the ISO script counted both packages as ambiguous.
- Updated ISO package discovery to exclude `minelinux-shell-debug-*`. The next ISO workflow run will verify the local repository and image build.


## 2026-12-28 — ISO package installation conflict fix
- The desktop package compiled and entered the ISO's pacman transaction successfully.
- Pacman then reported conflicts between the profile overlay and files owned by installed packages: `/usr/lib/os-release` and the shell package's session/autostart files.
- Added a build-profile `NoExtract = usr/lib/os-release` rule so the MineLinux identity file remains in the image without a package file conflict.
- Removed duplicate overlay copies of the Wayland session and labwc autostart; those paths are now supplied by the `minelinux-shell` package itself.
- Removed the pre-package chmod operation for the package-owned autostart file.
- A fresh ISO workflow run is needed to validate pacman installation and complete mkarchiso.


## 2026-12-28 — Move OS branding after package installation
- The package-owned session/autostart overlays were removed, but pacman still rejected the pre-install `/usr/lib/os-release` overlay even with `NoExtract` configured.
- Inspected the pinned Archiso source: its `_make_customize_airootfs` phase runs `root/customize_airootfs.sh` after pacstrap has installed packages (the upstream hook is marked deprecated but remains supported in this revision).
- Moved MineLinux `os-release` branding into that post-package hook. It edits only NAME, PRETTY_NAME, ID and ID_LIKE, preserving Archiso IMAGE_ID and IMAGE_VERSION metadata.
- Removed the conflicting pre-pacman `usr/lib/os-release` overlay and the NoExtract workaround. A fresh ISO build must verify the hook and complete the image build.


## 2026-12-29 — Terminal and Mine Update integration
- Repository: MineLinux/Mine-Linux.
- Branches: `desktop-qt6-qml` (Qt/QML shell) and `iso-archiso` (Archiso image integration).
- Added direct Mine Terminal launch through `/usr/bin/foot` and Ctrl+Alt+T to the shell.
- Added Mine Update menu and `mine-update` CLI. `mine-update upgrade` runs the complete `sudo pacman -Syu` transaction; `mine-update check` uses `checkupdates` from `pacman-contrib`.
- Added Mine Update launcher to the live image overlay and ensured executable mode is applied during profile assembly.
- Desktop CI run #25 and ISO build run #27 were queued at the time of this entry. Their outcomes and ISO artifact upload remain unverified.


## 2026-12-29 — Package management verification added
- Repository: MineLinux/Mine-Linux; branch: iso-archiso.
- Enabled [core], [extra], and [multilib] in the Archiso build pacman.conf and the live system pacman.conf. The build-only local repository remains isolated to the build profile.
- Added sudo to the live package set; retained pacman-contrib for checkupdates and the existing mine-update script.
- Added iso/scripts/verify-iso-packages.sh. It validates the ISO checksum, extracts the actual live root filesystem, checks repository configuration and package records, synchronizes repository databases, searches for Firefox, and validates that Mine Update routes upgrades to pacman -Syu using a harmless sudo shim.
- Added the verification step to .github/workflows/iso-build.yml before artifact upload; ISO artifacts retain one-day expiry.
- Static review: shell scripts inspected; full ISO build and package verification remain pending the GitHub Actions run. The verifier's sync/search test mutates only its temporary extracted root filesystem; its updater test does not perform an upgrade.
