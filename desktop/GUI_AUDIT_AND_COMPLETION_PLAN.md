# MineLinux Desktop GUI Audit and Completion Plan

**Status:** Source-level audit and implementation backlog  
**Target:** Qt 6/QML desktop running as a Wayland client under labwc  
**Related UI foundation:** PR #1 — reusable design system  
**Scope:** Existing desktop shell, launcher, hotbar, settings, first-run flow, first-party utilities, accessibility and runtime validation.

This document records the remaining GUI work after the shared UI foundation. It is deliberately explicit about what exists, what is incomplete, and what must not be represented as implemented. It is not a claim that the items below have already been built or runtime-tested.

## 1. Audit scope and confidence

The audit reviewed the source and build configuration for `Main.qml`, `MineSettings.qml`, `MineWelcome.qml`, `MineMonitor.qml`, `MineNotes.qml`, `ShellBridge`, CMake registration, packaging, session startup and existing smoke/static tests.

**Audit type:** source-level review. No live screenshot capture, physical hardware session, multi-monitor test, accessibility tooling run or ISO boot test is claimed by this report. Runtime and visual findings therefore remain validation tasks unless a source-level behavior is explicitly described.

## 2. Current foundation — retain these strengths

- Qt 6/QML shell is an independent Wayland client under labwc; do not replace it with Plasma or introduce a second compositor.
- Application launch uses validated desktop-entry IDs and argument-separated process invocation.
- Desktop-entry discovery respects hidden entries and discovers installed applications.
- Mine Welcome honestly describes its locally saved preferences rather than claiming to apply system settings.
- Mine Monitor reads system statistics from `/proc` without elevated permissions.
- Mine Notes persists locally and does not silently enable cloud sync.
- Display changes have a timed rollback path.
- Missing integrations are generally disclosed as pending instead of being represented as successful system changes.
- labwc startup has a recovery-terminal fallback if the shell exits.

These behaviors should be treated as regression-protected contracts during the GUI work.

## 3. Remaining work by subsystem

### P0 — shared design system adoption

**Observed gap:** PR #1 introduces `MineTheme.qml`, `MineSurface.qml` and `MineActionButton.qml`, but the existing screens still contain extensive one-off colors, dimensions, radii and typography. The primitives are not yet the common language of the whole shell.

**Work required**
- Instantiate one theme object at the shell root and pass it consistently to child views.
- Refactor Main, Settings, Welcome, Monitor and Notes to use shared tokens and primitives.
- Add missing reusable components only where repeated patterns justify them: icon button, text field, sidebar item, section header, toggle row, dialog, toast and window frame.
- Remove duplicated literal colors and sizing values from screen files, except documented semantic or asset-specific cases.
- Define clear unavailable, disabled, loading, empty, error and success presentation states.

**Acceptance**
- All first-party screens use the same visual tokens.
- Focus, hover, pressed and disabled states are visually consistent.
- No control reports success without a confirmed backend result.
- QML module registration and package contents include every new component.

### P0 — hotbar and shell navigation

**Observed gap:** the nine-slot bar is primarily a row of placeholder Unicode glyphs and click handlers. It is not yet a task-aware application switcher.

**Work required**
- Replace placeholders with original, legally distributable MineLinux SVG/PNG icons. Do not bundle Minecraft assets without documented rights.
- Add keyboard focus, arrow-key navigation, activation and visible focus labels; hover must not be the only way to discover a control.
- Distinguish pinned apps, running apps and the active app. Do not display a running state until it is backed by a real window/task source.
- Add configurable pinning and safe reordering only when persistence and behavior are implemented.
- Ensure the bar reserves a safe area and scales down gracefully on small displays.
- Remove or clearly label entries whose target application is not installed; avoid presenting a placeholder as a working first-party app.

**Acceptance**
- Every slot has a meaningful accessible name and keyboard equivalent.
- Icons are original or properly licensed.
- No false running/active indicators.
- Layout remains usable at 1280×720 and high-DPI scale factors.

### P0 — launcher

**Observed gap:** the launcher discovers and filters applications by name and desktop ID, but does not yet meet the intended desktop launcher interaction model.

**Work required**
- Focus the search field on open and restore focus to the invoking control on close.
- Support Escape, arrow-key navigation and Enter to launch.
- Add favorites, recent apps and categories with a transparent empty state when no recent/favorite data exists.
- Search generic name, keywords and categories in addition to name and desktop ID; extend desktop-entry metadata safely in ShellBridge.
- Preserve validated desktop-file IDs as the only launch identifiers.
- Show loading, no-results and launch-failure states.
- Ensure the close button and all app tiles have accessible labels and visible keyboard focus.

**Acceptance**
- Launcher is fully usable without a pointer.
- Search and filtering work on metadata fields that are actually discovered.
- Launch failures are visible and actionable.
- Hidden/NoDisplay entries remain excluded.

### P1 — top panel and quick settings

**Observed gap:** current shell indicators are compact text labels and availability markers, not a complete status panel or quick-settings experience. Availability is not the same as connection/operational state.

**Work required**
- Create a coherent top panel with app/menu entry, active-window/workspace information when a supported source exists, clock/date and grouped status controls.
- Build a keyboard-accessible quick-settings surface for network, audio, Bluetooth and power.
- Distinguish unavailable, disconnected, connecting, connected, muted and error states using both text and accessible descriptions.
- Provide operation feedback based on command completion and refreshed service state.
- Keep status polling asynchronous and avoid blocking the QML UI.
- Do not invent workspace or active-window information where no integration exists.

**Acceptance**
- Every displayed state is backed by a current service result.
- No color-only status communication.
- Controls expose disabled/unavailable explanations.
- Panel does not obscure application windows or hotbar safe areas.

### P1 — Mine Settings

**Observed gap:** settings categories include several pending placeholders. Some controls need stronger state validation and feedback; selections can become stale when device lists change. Audio values must remain bounded and unavailable states must not look like successful toggles.

**Work required**
- Adopt the shared settings layout: searchable navigation, concise page description, grouped surfaces and consistent controls.
- Keep implemented settings distinct from pending categories; mark unavailable functionality clearly and avoid inert controls that resemble working toggles.
- Revalidate selected network UUID, Bluetooth address and display output whenever source lists change.
- Clamp and display audio volume consistently to 0–100; distinguish unavailable audio backend from unmuted.
- Show operation progress, failure and refreshed result for network/Bluetooth/audio actions.
- Preserve the existing display rollback confirmation flow and make its remaining time/status clear.
- Add an Appearance page with honest preview behavior and reset-to-default only when persistence is implemented.
- Do not add privileged system changes to the shell process; use a narrow, authorized helper for privileged operations.

**Acceptance**
- Stale device selections cannot trigger actions.
- A successful state is shown only after backend confirmation.
- Pending pages are visibly pending and do not imply functionality.
- Display rollback remains safe and tested.

### P1 — Mine Welcome

**Observed gap:** the wizard records language, keyboard and timezone as user preferences, but these values do not configure the system.

**Work required**
- Detect and show the current system locale, keyboard layout and timezone separately from proposed preferences.
- Clearly distinguish “saved desktop preference” from “applied system setting.”
- Provide a revisit path after first run.
- If actual system configuration is later implemented, use authorized system services, validate results and provide rollback/error feedback.
- Preserve the current honest disclosure until system integration exists.

**Acceptance**
- The wizard never claims system configuration from local preference persistence alone.
- Users can revisit profile choices.
- Missing system backends are disclosed.

### P1 — accessibility and input

**Observed gap:** hover-driven labels and mouse-centric controls leave keyboard access, focus restoration and semantic descriptions incomplete.

**Work required**
- Audit all interactive controls for accessible names, roles and descriptions.
- Add visible focus rings and logical tab order.
- Provide keyboard equivalents for hover-only information and actions.
- Define Escape behavior consistently across overlays and dialogs.
- Restore focus after launcher/settings/dialog closure.
- Respect reduced-motion preferences and keep animations non-essential.
- Check text and UI-boundary contrast against WCAG AA targets.
- Test at 100%, 125%, 150% and 200% scaling.

**Acceptance**
- All core workflows are keyboard-operable.
- Focus is always visible.
- Service state is not conveyed by color alone.
- Contrast and scaling checks are recorded with evidence.

### P2 — first-party apps, windows and notifications

**Observed gap:** Mine Monitor and Mine Notes exist, but the desktop does not yet provide a complete first-party app suite, consistent window frames, notification center or widgets. labwc remains the window manager.

**Work required**
- Refactor Monitor and Notes to shared surfaces, typography, spacing and keyboard focus conventions.
- Define a reusable window frame for first-party QML apps without taking over labwc window management.
- Add notifications only with a real notification service integration, queueing, dismissal and urgency handling.
- Add widgets only with reserved layout space and user-controlled visibility.
- Do not label third-party Dolphin as Mine Explorer or otherwise rebrand upstream apps as MineLinux products.
- Do not expose a feature in the launcher until its behavior is implemented and tested.

**Acceptance**
- First-party apps share consistent visual and accessibility behavior.
- labwc remains responsible for compositing and external window management.
- Notifications and widgets are backed by real behavior, not mock UI.

## 4. System integration and safety boundaries

- QML owns presentation; ShellBridge owns narrow, validated integration.
- Never execute privileged operations inside the desktop shell process.
- Validate all external identifiers and pass process arguments separately; never interpolate UI input into shell command strings.
- Keep preferences local by default. Cloud/account features are opt-in and must not be prerequisites for desktop operation.
- Keep pending backend states explicit. Do not use a successful-looking toggle when a service is absent.
- Retain upstream application names/icons for third-party software.
- Preserve licensing and provenance for all artwork, sounds, fonts and wallpapers.

## 5. Validation matrix

| Area | Required validation | Evidence required before sign-off |
|---|---|---|
| Build | Qt 6/CMake build and Arch package build | CI logs and package result |
| QML | Offscreen QML load/smoke test | CI output, no QML warnings/errors |
| Session | labwc startup, recovery and shell exit | Headless session logs |
| Launcher | Search, empty state, keyboard navigation, launch failure | Automated test plus manual session check |
| Hotbar | Keyboard navigation, focus, icon fallback, small display | Screenshot and interaction checklist |
| Settings | Unavailable backend, stale devices, operation failure, display rollback | Mocked tests and manual integration evidence |
| Accessibility | Keyboard-only, focus order, accessible names, contrast, reduced motion | Checklist and contrast report |
| Responsive | 1280×720, 1920×1080, 2560×1440; 100–200% scale | Screenshots and test notes |
| Hardware | Wayland session, multi-monitor, audio/network/Bluetooth | Hardware test report |
| ISO | QEMU UEFI boot and installer flow | Disposable-VM test report |

Do not claim a GUI sign-off based solely on source grep or an offscreen QML load. Do not claim physical hardware, SDDM, Calamares or ISO validation until those tests have actually run.

## 6. Recommended delivery order

1. Wire shared tokens and primitives through every existing screen.
2. Make launcher and hotbar keyboard-first and remove placeholder icon glyphs.
3. Improve settings state correctness, stale-selection handling and operation feedback.
4. Build the top panel and quick settings on real service state.
5. Clarify and improve Mine Welcome without overstating system configuration.
6. Complete accessibility and responsive validation.
7. Add window frames, notification center and additional first-party apps only when backed by real behavior.
8. Run full build, package, session, hardware and ISO validation.

## 7. Definition of GUI completion

The GUI is ready for sign-off only when:
- all core shell screens consume the shared design system;
- launcher and hotbar work with keyboard and pointer;
- primary icons are original or rights-cleared;
- settings show truthful service state and safe error handling;
- welcome/profile settings are not confused with system configuration;
- accessibility and responsive tests pass;
- real Wayland/labwc session validation is complete;
- no unsupported feature is presented as implemented; and
- CI, package and relevant integration evidence is attached to the review.

Until then, describe the desktop as an in-progress GUI foundation, not a complete desktop environment.
