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
- Added MineWelcome.qml: first-run language, keyboard and timezone preference selection with saved progress and a persistent completion gate.
- Added MineSettings.qml: searchable categories and shared, locally persisted wallpaper/date preferences applied immediately by the shell.
- Reworked Main.qml to integrate the wizard/settings hub, launcher actions, installed-app discovery, local clock and visible launch-failure feedback.
- Added ShellBridge discovery of installed .desktop entries, normalized desktop-file IDs for gtk-launch, and respected hidden per-user overrides.
- Added MineMonitor.qml and read-only live CPU utilisation, logical core count, physical memory usage and uptime from Linux /proc files.
- Added MineNotes.qml with local automatic persistence; cloud sync is not enabled.
- Added labwc autostart recovery terminal behavior if the shell exits or cannot start.
- Registered monitor and notes components in CMake, set QTP0001 explicitly and bumped the Arch package to 0.5.1.
- GitHub Actions run #61 / 52488560566 passed commit 1bbdee7 (package 0.5.0): CMake generated and compiled 31 Ninja steps; all five QML components compiled; static source checks passed; five-second offscreen Qt/QML smoke test passed; makepkg produced minelinux-shell and debug packages successfully.
- Recovery startup, QTP0001 policy and package 0.5.1 were committed after run #61; their CI result is pending.
- No live Wayland/labwc visual session test has been performed.

## 2026-12-29 — Real desktop system service integration (0.6.0)
- Added an asynchronous QProcess-backed system service layer to ShellBridge with bounded command execution and explicit unavailable/error reporting.
- Integrated NetworkManager status and Wi-Fi radio enable/disable controls using nmcli.
- Integrated PipeWire/WirePlumber default output status, mute/unmute and volume setting using wpctl. Volume is applied after slider release to avoid spawning a process for every drag event.
- Integrated BlueZ controller status and Bluetooth power controls using bluetoothctl.
- Integrated read-only Wayland display output discovery using wlr-randr. Display power/resolution/scale controls are intentionally withheld until output-selection safeguards are implemented.
- Added compact command-availability indicators to the desktop status area and connected Mine Settings to the shared ShellBridge service state.
- Added runtime dependencies: networkmanager, pipewire, wireplumber, bluez-utils and wlr-randr. Bumped desktop package/CMake version to 0.6.0.
- Added CI source assertions for the service APIs, settings panels and dependencies. Corrected the NetworkManager field selection to supported WIFI,STATE general fields.
- Tests: pending fresh GitHub Actions run for this commit. No live hardware or Wayland service tests have been run.

## 2026-12-29 — Structured service integration and safe device/display controls (0.7.0)
- Replaced plain command-output service status with structured Qt state maps and dedicated properties for audio, saved network profiles, Bluetooth devices and display outputs.
- Added current PipeWire default-output volume/mute parsing and live slider initialization.
- Added saved NetworkManager profile listing and UUID-validated connection activation.
- Added BlueZ device discovery (bounded 15 seconds), pairing, connecting and disconnecting with strict MAC address validation.
- Added per-output wlr-randr mode/scale selection with a 15-second confirm-or-rollback safety window.
- Added a C++ integration test executable with mocked command tools and a shell harness checking structured parsing and command arguments.
- Added a headless labwc + Qt Wayland smoke test to the Arch CI workflow.
- Bumped package version to 0.7.0.
- Initial CI run #103 / 52493222469 failed during compilation: service test source included ShellBridge.h but its CMake target lacked the desktop/src include path. The main shell target compiled; downstream tests did not run.
- Corrective CMake change adds desktop/src to the service test target include directories. A fresh CI run is required; no successful validation is claimed yet.

## 2026-12-29 — Desktop CI compositor execution failure and corrective attempt
- GitHub Actions run #107 / `52498329775` tested commit `d93cdba` and failed in the headless labwc stage.
- Verified from the job log: Arch package installation completed; CMake configured; all 36 Ninja build steps compiled and linked; mocked service bridge integration passed; service command safety checks passed.
- First failing operation: executing `/usr/sbin/labwc` returned `Operation not permitted` (exit 126). Diagnostics showed a regular x86-64 ELF executable with mode 0755 on the container overlay filesystem; the mount options did not include `noexec`. The log does not establish a MineLinux compositor or QML defect.
- Corrective attempt: commit `d427921` updates the headless smoke script to invoke the installed labwc ELF through its declared dynamic loader, avoiding a direct execve of the labwc file without relaxing container security. Commit `f5846df` removes the earlier direct `labwc --version` diagnostic from the workflow so the test can exercise this path.
- Run #108 / `52498728094` tested the intermediate commit but still hit the old workflow's direct `labwc --version` diagnostic; it did not evaluate the loader workaround.
- Run #109 / `52498732751` successfully launched labwc through its ELF interpreter and initialized its headless output, but the smoke test expected a preselected socket name while labwc created `wayland-0`.
- Commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642` unsets WAYLAND_DISPLAY before launching labwc and discovers the compositor-created `wayland-*` socket dynamically.

## 2026-12-29 — Desktop CI 0.7.0 fully passed
- Workflow run #110 / `52499543207`, tested exact commit `dae5e680d9afe9af068c2e0aa408a4faf9adf44ae50106cd3d7c4d855407f642`: **success**.
- Environment: GitHub Actions Ubuntu runner with an `archlinux:base-devel` container; installed current Arch Qt 6, labwc and supporting packages.
- CMake configured and all 36 Ninja build/link steps passed for `minelinux-shell` and `minelinux-service-bridge-test`.
- Mocked service bridge integration tests passed.
- Service command safety checks passed.
- labwc 0.20.3 started via its ELF interpreter, created `wayland-0`, and the MineLinux shell remained alive in the headless Wayland session.
- labwc autostart recovery tests passed.
- Desktop static source checks passed.
- Five-second offscreen Qt shell smoke test passed.
- Unprivileged Arch `makepkg` completed successfully and produced `minelinux-shell 0.7.0-1` and its debug package.
- This is verified desktop CI evidence only. It does not establish physical hardware compatibility, an Archiso build, UEFI boot, SDDM integration, Calamares installation, installed-system boot, or ISO release qualification.
- Main branch was not modified or merged.


## 2026-12-29 — GUI-first development branch created
- Created `feat/gui-first-development` from `desktop-ui-foundation` in `MineLinux/Mine-Linux`.
- Added `desktop/GUI_FIRST_DEVELOPMENT_ROADMAP.md` with five gated phases: GUI, Arch integration, complete desktop testing, ISO packaging and installation validation.
- Updated `desktop/DEVELOPMENT_STATUS.md` and root `DEVELOPMENT_STATUS.md` to record the branch and distinguish planning/CI setup from GUI implementation.
- Updated `.github/workflows/desktop-ci.yml` so push and pull-request events on `feat/gui-first-development` run the desktop validation workflow.
- Verification: GitHub confirmed the branch and committed files. Workflow run lookup for the latest commit returned no run at the time of checking; CI is therefore not yet reported as passed.
- No merge, force-push, destructive operation or ISO build was performed.


## 2026-12-30 — GUI-first launcher and hotbar implementation review
- Repository: `MineLinux/Mine-Linux`; branch: `feat/gui-first-development`.
- Compared branch with `desktop-ui-foundation`: 12 commits ahead, 0 behind; branch includes the GUI-first roadmap/status setup plus five GUI implementation commits.
- Reviewed commits: `7507be3` (desktop-entry metadata), `7b948d6` (keyboard-first launcher/hotbar), `01184c2` (source regression assertions), `07499f7` (hotbar focus and QML delegate correction), `4f77427` (semicolon-separated desktop-entry Keywords/Categories parsing).
- Source changes: launcher search covers name, generic name, comment, desktop ID, keywords and categories; categories are dynamically populated; search receives focus on open; Down enters the result grid; grid supports arrow navigation, Enter launch and Escape close. Hotbar uses accessible Buttons with names/descriptions, hover labels and visible focus.
- Static checks were inspected and include assertions for accessibility, categories, keyboard navigation and metadata parsing. No independent local CMake/QML build or GUI runtime test was performed in this review.
- GitHub Actions desktop CI run #146 / `52586097173` was still `in_progress` when checked; do not mark this commit tested until a final conclusion is available.
- Source review finding: `Files` hotbar action hard-codes `org.kde.dolphin`; Dolphin is not a dependency in `desktop/PKGBUILD`. This may fail on a minimal installation and is queued for correction.
- No main-branch changes, merge, PR, ISO build or destructive operation.


## 2026-12-30 — GUI-first implementation CI #146 passed
- Workflow run #146 / `52586097173` completed successfully for exact source commit `4f77427f68c3999aed392a2a8375c083ef6e04a0a163bf8357002b98f01dac2c`.
- Environment: GitHub Actions Ubuntu runner; build and test steps executed inside `archlinux:base-devel` with current Arch Qt 6 and labwc packages.
- CMake configured and all 42 Ninja compile/link steps passed, including QML cache generation/compilation for Main, MineTheme, MineSurface, MineActionButton, MineWelcome, MineSettings, MineMonitor and MineNotes.
- MineLinux service bridge integration tests passed; service command safety checks passed.
- labwc 0.20.3 started and created `wayland-0`; MineLinux shell remained alive in the headless Wayland session.
- labwc autostart recovery tests and desktop static source checks passed.
- Five-second offscreen shell smoke test passed.
- Unprivileged `makepkg` successfully produced `minelinux-shell 0.7.0-1` and its debug package.
- This validates the source commit in CI. It does not establish pointer/keyboard interaction behavior in a real visual session, physical hardware compatibility, installed-system behavior or ISO readiness.


## 2026-12-30 — Default file-manager portability fix and shell theme adoption
- Branch: `feat/gui-first-development`.
- Replaced `org.kde.dolphin` launch in the Files hotbar with `ShellBridge::launchFileManager()`, implemented using `QDesktopServices::openUrl(QUrl::fromLocalFile(QDir::homePath()))`. This delegates to the user's registered default file handler and avoids imposing Dolphin as a dependency.
- Added `xdg-utils` to the desktop package runtime dependencies.
- Extended `desktop/tests/check-source.sh` to assert the C++ API, QML call site, xdg-utils dependency and absence of the Dolphin-specific ID.
- Began MineTheme adoption in `Main.qml`, replacing shell-level canvas, text, surface, border, focus and semantic status colors with centralized theme tokens. Other QML screens remain to be migrated.
- CI is triggered by the latest branch pushes; no test result is claimed in this entry until GitHub reports the run conclusion.


## 2026-12-30 — Core desktop theme migration and file-manager integration
- Replaced the Files hotbar's Dolphin-specific desktop-entry launch with `ShellBridge::launchFileManager()`, implemented through `QDesktopServices::openUrl(QUrl::fromLocalFile(QDir::homePath()))` so the user's registered default handler is used.
- Declared `xdg-utils` in `desktop/PKGBUILD` for default URL/file handler integration.
- Injected the shared `MineTheme` object into Mine Settings, Mine Welcome, Mine Monitor and Mine Notes; migrated their palette literals to theme tokens. `Main.qml` now uses theme tokens for its remaining canvas, gradient, text, surface, hover, border, focus and status colors.
- Extended static checks to verify the generic file-manager API and package dependency, theme injection into all five core screens, and absence of hard-coded hex color literals in those screens.
- Latest implementation source commit: `e91c080fd7eaee3f535eeaf46414ce2b78630aa218a8c373101c8eefeeb83c17`.
- GitHub Actions run #163 / `52587708193` was pending when checked. Intermediate runs #152, #155, #157 and #162 were cancelled as rapid successive source commits superseded them. Do not infer a test pass; wait for run #163's final conclusion.
- No local CMake/QML build, real visual labwc session or hardware test was run in this session.


## 2026-12-30 — Launcher dismissal and empty-state improvements
- Added `launcherFocusReturnItem` tracking to `Main.qml`. Opening from the hotbar remembers the invoking button; opening with Meta/Super remembers the current active-focus item. Closing the launcher schedules focus restoration when the target remains visible and enabled.
- Added an explicit launcher empty state that distinguishes no search matches from an empty selected category.
- Extended `desktop/tests/check-source.sh` to assert focus-return behavior and the empty-state message.
- Latest implementation/test commit: `2e3e2ee305a1429821948a8f2f3213d1507ca0f7654afd816505ca8ed33a1547`.
- GitHub Actions desktop CI run #166 / `52587912272` was cancelled before job execution. Intermediate runs #152, #155, #157, #162, #163 and #165 were also cancelled while successive source commits were pushed. No CI pass is claimed for the latest changes.
- No local build or visual runtime test was run in this session.


## 2026-12-30 — Favorites, recent apps, hotbar, active window and quick settings

- Added persistent favorites and recent application lists, pin/unpin and ordered hotbar controls.
- Added native active-window state display and indicators; the Wayland tracker is a separate protocol client.
- Added real-state quick settings controls for Wi-Fi, Bluetooth and audio.
- Added seven original MineLinux SVG icon assets and package installation into hicolor scalable apps.
- Tests remain pending for this commit; do not treat the feature set as validated until desktop CI and labwc runtime tests pass.


## 2026-12-30 — CI failure diagnosis and tracker test correction

- Run #171 (`52590018465`) failed at the native tracker C++ compile step. The exact compiler diagnostic was an invalid conversion from `void*` to `uint32_t*` caused by the C-oriented `wl_array_for_each` macro.
- Replaced the macro with a bounds-checked iteration over `wl_array::data` and `wl_array::size`, preserving the protocol state parsing behavior.
- Added a headless labwc integration smoke test that launches the shell and verifies the tracker produces JSON snapshots containing availability and app IDs.
- A fresh CI run is required; the failure is not being represented as a pass.
