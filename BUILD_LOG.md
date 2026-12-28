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

## 2026-12-28 — Custom desktop first build
- Added the first Qt 6/QML desktop shell client for labwc, including a full-screen surface, bottom nine-slot launcher bar, hover labels, basic app launcher/search, and validated `gtk-launch` calls.
- Added an Arch PKGBUILD and CI workflow using authenticated branch archives to avoid Git SHA-256 checkout incompatibility.
- GitHub Actions run `52317704849` passed: CMake configure, all 23 Ninja build steps, executable link, and static source checks.
- Qt emitted non-fatal QTP0001/QTP0004 policy warnings.
- ISO integration identified and fixed a PKGBUILD source-directory overlap; package integration awaits a successful ISO build.
- No live Wayland/labwc session test has been performed. Authentic Minecraft texture assets are still not included pending verified redistribution rights.


## 2026-12-28 — QML runtime smoke and package build passed
- GitHub Actions run `52319228877` passed in Arch Linux.
- CMake configured cleanly; all 23 Ninja build steps completed.
- Static source checks passed.
- The executable started and remained alive for the five-second Qt offscreen/software-renderer smoke test.
- `makepkg` successfully produced `minelinux-shell` and its automatically generated debug package as an unprivileged user.
- This validates compilation, QML module loading in offscreen mode, and package creation; it does not yet validate a real labwc/Wayland session or visual behavior.
