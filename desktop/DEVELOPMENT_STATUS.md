# MineLinux Desktop Development Status

**Branch:** `feat/gui-first-development`
**Updated:** 2026-12-30
**Execution focus:** GUI first; Arch integration, ISO packaging and release validation follow the desktop gates.

## Current verified baseline

- Existing desktop source is a Qt 6/CMake + Qt Quick/QML Wayland shell intended to run under labwc.
- Source includes a full-screen shell surface, optional panorama asset loading, nine hotbar action slots, launcher overlay and desktop-entry discovery/launching.
- Mine Welcome, Mine Settings, Mine Monitor and Mine Notes exist in source.
- ShellBridge contains asynchronous integration paths for NetworkManager, PipeWire, BlueZ and wlroots display outputs.
- A labwc recovery-terminal fallback exists if the shell exits or fails to start.
- Shared UI foundation components and a source-level GUI audit/completion plan are present on the base branch.

## Current CI evidence and known issue

- Earlier package 0.5.0 CI run #61 passed build, QML compilation, source checks, offscreen smoke test and unprivileged Arch package build.
- Package 0.7.0's service-test include-path failure from run #103 was corrected; run #110 subsequently passed the 0.7.0 build, mocked service tests, headless labwc smoke, offscreen smoke, static checks and Arch package build on its exact tested commit.
- The current GUI-first branch adds desktop-entry metadata search, category filtering, keyboard-first launcher navigation, accessible hotbar buttons and generic default-file-manager launching.
- Current branch commit `4f77427f68c3999aed392a2a8375c083ef6e04a0a163bf8357002b98f01dac2c` passed workflow run #146 (`52586097173`). The run compiled 42 Ninja steps, passed service-bridge integration and command-safety tests, launched the shell in a headless labwc Wayland session, passed autostart recovery and static source checks, passed the five-second offscreen smoke test, and built the Arch package as an unprivileged user.
- No local CMake build, independent QML compile, visual labwc session or physical hardware test was performed in this review.

## Current milestone

**G1 — Initial keyboard-first launcher/hotbar implementation:** source changes committed on `feat/gui-first-development` (commits `7507be3`, `7b948d6`, `01184c2`, `07499f7`, `4f77427`). CI run #146 passed for exact implementation commit `4f77427f68c3999aed392a2a8375c083ef6e04a0a163bf8357002b98f01dac2c`. This is a verified CI milestone, not a complete GUI or physical hardware validation claim.

## 2026-12-30 — Default file-manager portability and initial theme adoption

- Added `ShellBridge::launchFileManager()` using `QDesktopServices::openUrl(QUrl::fromLocalFile(QDir::homePath()))`; the hotbar no longer hard-codes Dolphin.
- Added `xdg-utils` to the Arch runtime dependencies for desktop URL/file handlers.
- Added static regression assertions for the new API, its QML call site, dependency and absence of the Dolphin-specific ID.
- Began shared design-system adoption in `Main.qml`: instantiated `MineTheme` and replaced shell canvas, text, surface, border, focus and semantic status colors with theme tokens. Other screens still need a systematic token migration.
- CI for these new commits has not yet completed; no new build/test success is claimed.

## 2026-12-30 — Shared theme migration and default file-manager fix

- Replaced the Files hotbar's Dolphin-specific launcher with `ShellBridge::launchFileManager()`, which opens the home directory through `QDesktopServices` and the registered default handler.
- Added `xdg-utils` as a package runtime dependency.
- Adopted `MineTheme` across `Main.qml`, `MineSettings.qml`, `MineWelcome.qml`, `MineMonitor.qml` and `MineNotes.qml`. These core screens no longer contain hard-coded hex color literals; colors are sourced from the shared theme object.
- Added static checks that enforce theme injection, no hard-coded palette literals in those screens, generic file-manager use and the package dependency.
- Latest source commit: `e91c080fd7eaee3f535eeaf46414ce2b78630aa218a8c373101c8eefeeb83c17`; desktop CI run #163 (`52587708193`) was pending when checked. Earlier intermediate runs were cancelled as successive source commits superseded them. No passing result is claimed for this increment yet.

## Next implementation tasks

1. Re-run and fix desktop CI until the current shell and service test targets build successfully.
2. Continue shared design-system adoption in remaining/new UI components and verify token contrast and visual consistency.
3. Complete launcher favorites/recent apps and loading state; replace remaining placeholder hotbar glyphs.
4. Make settings and welcome states truthful, safe and actionable.
5. Implement top panel and quick settings using real service state.
6. Implement shared panorama engine, including user-imported panorama support.
7. Expand the approved first-party application suite.
8. Complete accessibility, responsive, Wayland/labwc and Arch package validation.

## Deferred gates

- Arch Linux integration hardening follows GUI feature completion.
- ISO packaging follows successful desktop validation.
- BIOS/UEFI, installation, reboot, networking, audio, graphics, update and recovery validation follows ISO packaging.
- Quick preview ISOs must remain clearly labelled unvalidated; only full validated release-candidate builds may be treated as release candidates.

## Architecture boundary

labwc remains the compositor/window manager. The MineLinux Qt/QML shell is a Wayland client. Do not introduce Plasma, GNOME or a second compositor. Privileged operations remain outside the shell process.


## 2026-12-30 — Source review findings

- Launcher now searches installed desktop-entry name, generic name, comment, desktop ID, keywords and categories; category filtering is populated from discovered desktop entries.
- Launcher opens with search focus, supports Down to enter the grid, arrow-key grid navigation, Enter activation and Escape dismissal.
- Hotbar actions are now accessible Qt Quick Buttons with accessible names/descriptions, hover labels and visible keyboard focus.
- Static regression checks assert the new metadata and accessibility paths. These are source assertions, not runtime interaction tests.
- Resolved: the Files hotbar action now opens the home directory through `QDesktopServices::openUrl`, delegating to the user's registered default handler rather than assuming Dolphin. `xdg-utils` is declared as a runtime dependency.
- Remaining launcher gaps: favorites/recent apps, focus restoration on close, explicit no-results/loading states and runtime verification. Hotbar running/active-window awareness and pinning remain unimplemented.


## 2026-12-30 — Favorites, hotbar and quick-settings integration

- Persisted favorite applications, recent launches and pinned hotbar order in desktop preferences.
- Added launcher controls to favorite/unfavorite, pin/unpin and move pinned applications up or down. The hotbar is now generated from the saved pinned list.
- Added active-window label and hotbar active indicators from the native labwc tracker state.
- Added quick settings backed by the existing NetworkManager, BlueZ and PipeWire bridge. Added original first-party MineLinux SVG icon artwork and hicolor packaging.
- CI validation is pending; no successful build or visual runtime test is claimed.


## 2026-12-30 — First tracker CI failure and correction

- Desktop CI run #171 (`52590018465`) configured the project, generated the Wayland protocol C/C++ sources, and generated the QML cache sources. Compilation then failed in `src/window-tracker.cpp`: `wl_array_for_each` assigns a `void *` to a typed C++ pointer.
- Corrected the state parser to iterate the byte array with a bounds-checked `uint32_t` read. The fix is committed on this branch.
- Extended the labwc smoke test to start the shell and native tracker together and assert structured window snapshots. The workflow now passes the tracker executable to that test.
- Validation after the correction is pending; run #171 remains a failed result for the earlier source revision.
