# MineLinux Build Log

Append chronological entries. Record exact commands, environment, exit status, relevant log excerpts, commit/artifact identifiers. Never record credentials or private user data.

## 2026-12-28 — Documentation baseline
- Repository: MineLinux/Mine-Linux
- Branch: planning
- Change: project blueprint, architecture, feature specs, build/release, security, testing, status and licensing docs.
- License reference: previous repository README declares GPL-3.0-or-later; its LICENSE contains GNU GPL v3 text. The same license text is copied here.
- Build/test: no OS build was run; documentation-only change.
- Result: GitHub recursive tree verification passed; all 17 expected Markdown/documentation/license paths exist. LICENSE length matches the previous repository's 35,129-byte file. No OS build was run.

## 2026-12-28 — Desktop strategy and Archiso plan
- Added the user's OS UI development guide as documentation/design/HOW_TO_DEVELOP_AN_OS_UI.md.
- Added approved custom Qt 6/QML + Wayland + labwc desktop strategy; KDE libraries may be selectively reused, but Plasma is not the desktop.
- Added an Archiso-source-based ISO build plan with careful user-facing MineLinux rebranding while preserving upstream attribution and technical provenance.
- Clarified planning is a reference-only branch and is not intended to merge. No additional branch was created. No Archiso build was started.

## 2026-12-28 — Custom desktop first build
- Added the first Qt 6/QML desktop shell client for labwc, including a full-screen surface, bottom nine-slot launcher bar, hover labels, basic app launcher/search, and validated gtk-launch calls.
- GitHub Actions run 52317704849 passed: CMake configure, all 23 Ninja build steps, executable link, and static source checks.
- Qt emitted non-fatal QTP0001/QTP0004 policy warnings.
- ISO integration identified and fixed a PKGBUILD source-directory overlap; package integration awaits a successful ISO build.
- No live Wayland/labwc session test has been performed. Authentic Minecraft texture assets are still not included pending verified redistribution rights.

## 2026-12-28 — QML runtime smoke and package build passed
- GitHub Actions run 52319228877 passed in Arch Linux.
- CMake configured cleanly; all 23 Ninja build steps completed.
- Static source checks passed.
- The executable started and remained alive for the five-second Qt offscreen/software-renderer smoke test.
- makepkg successfully produced minelinux-shell and its automatically generated debug package as an unprivileged user.
- This validates compilation, QML module loading in offscreen mode, and package creation; it does not validate a real labwc/Wayland session or visual behavior.

## 2026-12-29 — Desktop frontend expansion
- Added MineWelcome.qml: first-run language, keyboard and timezone preference selection with a completion gate.
- Added MineSettings.qml: searchable settings categories and locally persisted appearance/desktop preferences. Categories without service backends are explicitly marked pending and cannot masquerade as functional system controls.
- Reworked Main.qml to integrate the wizard/settings hub, launcher actions, local clock and visible launch-failure feedback.
- Registered the new QML components in CMake and bumped the Arch package version to 0.3.0.
- Corrected and expanded static source checks.
- GitHub commits: Mine Welcome 606b8f7; Mine Settings 4986fc5; shell integration 5a1e89d; QML registration ed57d18; test correction pending CI.
- Validation: no new build/test result is claimed until the corresponding GitHub Actions run completes.
