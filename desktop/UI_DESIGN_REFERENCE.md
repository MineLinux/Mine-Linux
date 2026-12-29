# MineLinux Desktop UI Design Reference

**Status:** Implementation reference for the Qt 6/QML desktop branch  
**Applies to:** `desktop-qt6-qml` and follow-up UI work  
**Architecture:** Qt Quick shell client running under labwc (Wayland)

## 1. Product direction

MineLinux should feel like a premium, game-inspired desktop—not a Minecraft game menu stretched across the screen, and not a generic Linux desktop with green buttons.

The visual identity comes from the contrast of a calm, modern desktop with carefully chosen block-world materials, pixel-art iconography, inventory metaphors and achievement feedback. The operating system must remain readable and efficient for long work sessions.

**Design principle:** Minecraft is the visual vocabulary; familiar desktop interaction is the usability model.

Do not use Mojang/Microsoft marks or redistribute Minecraft textures, sounds, panorama images or fonts unless the relevant rights are documented. Until then, use original MineLinux artwork with its own provenance.

## 2. Desktop composition

### Default desktop

- **Wallpaper:** original MineLinux voxel panorama; preserve aspect ratio and provide a low-distraction fallback. Apply a subtle scrim behind text rather than darkening the entire image.
- **Top panel:** one compact translucent surface, 44–48 px high. Left: MineLinux mark and application/menu entry. Center: active window title or workspace switcher. Right: grouped network, audio, Bluetooth, power, clock and quick settings.
- **Desktop canvas:** uncluttered. Do not scatter a large set of icons by default. Optional desktop icons must use a consistent grid and keyboard focus.
- **Application bar:** centered, bottom-anchored hotbar inspired by the Java inventory slot geometry. It is a real task/app switcher, not nine decorative glyphs. Support pinned apps, running indicators, focus, hover/focus labels, drag-to-reorder and keyboard navigation. Keep the bar within a safe-area inset and reserve its screen space.
- **Notifications:** non-modal, queued, dismissible and grouped by application. Achievement styling is a visual treatment for meaningful events, not every routine notification.
- **Widgets:** optional and user-configurable. They reserve layout space and never overlap windows.

### Layout behavior

Use a responsive content width and safe margins. At 1280×720, the launcher and settings must remain usable without covering the entire desktop. At smaller resolutions, switch to a single-column layout and scroll content rather than shrinking text. Support 100%, 125%, 150% and 200% scaling.

## 3. Visual tokens

Use `MineTheme.qml` as the source of truth. Avoid introducing one-off hex values in individual screens.

| Role | Token | Value |
|---|---|---|
| Desktop canvas | canvas | #101820 |
| Main surface | surface | #18232D |
| Raised surface | surfaceRaised | #202E39 |
| Overlay surface | surfaceOverlay | #263642 |
| Main text | textPrimary | #F3F6F7 |
| Secondary text | textSecondary | #B7C5CD |
| Muted text | textMuted | #8496A1 |
| Primary accent | accent | #65C879 |
| Focus ring | focus | #A8F0B5 |
| Border | border | #344754 |

Green is an action/focus accent, not a background fill for every control. Primary green buttons use the dark `accentText` token for accessible foreground contrast; quiet and destructive buttons retain light text on their darker/transparent surfaces. Reserve warning, danger and success colors for their semantic meanings.

Spacing uses an 8 px base rhythm (8, 12, 16, 20, 24, 32, 40). Use 6/10/16/18 px corner radii for small controls, cards, large panels and windows. Avoid excessive glass blur, thick outlines, bevels or shadows.

Typography:
- Use the system UI font stack for interface text; bundle no proprietary font without permission.
- Body 14–16 px, captions 12 px, section headings 20 px, page titles 28 px.
- Use weight and spacing for hierarchy, not all-caps labels.
- Never use pixel fonts for paragraphs or system status.

## 4. Component contract

Build screens from shared components. The initial reusable primitives are:

- `MineTheme.qml`: color, spacing, radius, type and control-size tokens.
- `MineSurface.qml`: consistent card/panel surface.
- `MineActionButton.qml`: primary, quiet and destructive action variants.

Next components should include `MineIconButton`, `MineTextField`, `MineSidebarItem`, `MineSectionHeader`, `MineToggleRow`, `MineDialog`, `MineToast` and `MineWindowFrame`.

Every component must define disabled, hover, pressed, keyboard-focus and high-contrast behavior. Standard interactive targets are at least 44×44 px; 32 px compact controls are permitted only for explicitly documented compact-density contexts and must not be used for primary actions.

## 5. Core screen specifications

### Launcher

- Search receives focus when opened with Meta/Super.
- Show favorites first, then recent applications, then categorized installed applications.
- Search matches app name, generic name, keywords and category; preserve the desktop-file ID as the launch identifier.
- Use real application icons from desktop entries. Do not replace third-party icons with Minecraft-themed variants.
- Include empty, loading and no-results states.
- Escape closes the launcher; arrow keys and Enter navigate/launch; focus returns to the invoking control after close.

### Mine Settings

- Left navigation with searchable categories; right pane contains the selected page.
- Each page has a concise title, one-sentence explanation, grouped cards and clear current values.
- Separate user preferences from system operations. Show a disabled or unavailable state when a backend is missing; never make a visual-only toggle look successful.
- Destructive or disruptive actions require a clear explanation and confirmation. Display changes retain the existing timed rollback behavior.
- Provide a dedicated Appearance page with live wallpaper/theme/accent previews and a reset-to-default action.

### File manager and first-party apps

Use a consistent window frame, toolbar, breadcrumbs, sidebar, content area and status bar. Do not pretend Mine Explorer exists until its file operations work. Native applications may retain their upstream identity and icon.

### Notifications and quick settings

Quick settings expose real service state and actions. Keep the panel compact and keyboard accessible. Notifications have application name, summary, timestamp, urgency, dismiss action and privacy-aware lock-screen behavior.

## 6. Interaction and accessibility

- Keyboard operation is first-class: visible focus, logical tab order, shortcuts, Escape handling and no hover-only information.
- Respect reduced-motion preferences; animations should be short and non-essential.
- Text contrast target: WCAG AA (4.5:1 for normal text; 3:1 for large text and UI boundaries).
- Do not encode service state using color alone; include labels or accessible descriptions.
- Respect Qt high-DPI scaling and test fractional scaling.
- Use semantic accessible names and roles for custom controls.
- Avoid focus traps except in modal dialogs; restore focus when overlays close.

## 7. Engineering boundaries

- labwc owns Wayland compositing and window management. The shell is a Wayland client; do not implement a second compositor.
- QML owns presentation and interaction. C++ `ShellBridge` owns narrow, validated integration with documented system tools/APIs.
- Never run privileged operations inside the shell process. Use polkit-authorized helpers for operations that require privilege.
- Launch applications through validated desktop-entry IDs; do not construct shell command strings from UI input.
- Keep system status asynchronous and distinguish unavailable, disconnected, connecting and connected states.
- Keep preferences local by default. Cloud features must be opt-in and are not a dependency of the desktop.

## 8. Delivery sequence

1. Adopt tokens and shared primitives; refactor current screens to remove hard-coded styling.
2. Replace placeholder hotbar glyphs with original MineLinux icon assets and add task/running state. Integrate authentic Minecraft texture only if licensed.
3. Build a real top panel and quick-settings popover with service-backed state.
4. Redesign launcher with keyboard navigation, favorites/recent categories and real desktop-entry icons.
5. Refactor Mine Settings into complete, reusable pages; keep missing integrations visibly pending.
6. Add consistent window frames, notification center and reserved widget areas.
7. Validate at 1280×720, 1920×1080 and 2560×1440; test 100–200% scaling, keyboard-only use, contrast and reduced motion.
8. Run automated QML/source tests, headless labwc smoke tests and physical Wayland/hardware checks.

## 9. Acceptance checklist

- [ ] No placeholder Unicode glyphs for primary application icons.
- [ ] All shell surfaces use shared tokens and reusable components.
- [ ] Launcher and settings are usable at 1280×720.
- [ ] Keyboard focus is visible and all actions are reachable without a pointer.
- [ ] Hover labels also appear on keyboard focus.
- [ ] No overlapping dock/widgets/windows; safe areas are reserved.
- [ ] Real service state is distinguished from unavailable/pending state.
- [ ] No fabricated Minecraft assets or unlicensed redistribution.
- [ ] High-DPI, fractional scaling and reduced-motion behavior tested.
- [ ] No regressions in application launch, settings persistence or labwc session startup.
