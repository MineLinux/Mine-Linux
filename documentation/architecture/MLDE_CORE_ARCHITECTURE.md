# MineDE Core Architecture and Shell Specification

**Status:** Proposed engineering baseline for review  
**Branch:** `mlde-core-architecture`  
**Scope:** Core desktop platform, session reliability, shell, application integration, UI system, service boundaries and qualification.  
**Non-goal:** This document does not claim that proposed components are implemented.

## 1. Product and architecture principles

MineDE is an original, modular Qt 6/QML desktop platform running as a Wayland desktop shell on labwc. labwc remains the compositor and window manager. MineDE must not embed or start a second compositor.

Principles:
1. Keep the session usable offline; cloud/account services are optional.
2. Keep the graphical shell unprivileged.
3. Make service state authoritative; UI state is a view, never the source of truth for hardware or system configuration.
4. Use documented, versioned interfaces between modules.
5. Prefer mature freedesktop and Wayland standards over private replacements.
6. Degrade safely when optional hardware, services, GPU acceleration or portals are unavailable.
7. Preserve third-party application icons and desktop-entry metadata.
8. Build original visual assets or use assets with documented redistribution rights.
9. Ship only features whose implementation and failure behavior are testable.
10. Keep the first milestone focused on the session, shell and integration platform; do not expand the application suite prematurely.

## 2. System context and responsibility boundaries

| Layer | Owns | Must not own |
|---|---|---|
| SDDM | Authentication and session selection | Desktop settings, user password storage |
| systemd/logind | User sessions, seats, lifecycle and system services | Shell presentation |
| labwc | Wayland compositor, surfaces, focus, stacking, placement and compositor input | MineDE launcher/settings logic |
| XWayland | X11 compatibility | Native Wayland policy |
| MineDE Shell | Desktop surface, hotbar, launcher, shell-level status and coordination | Root operations or compositor internals |
| MineDE UI Kit | Tokens, reusable controls, accessibility and interaction states | System configuration |
| MineDE session components | Notifications, widgets, shortcuts and session-scoped helpers | Duplicating system daemons |
| MineDE service adapters | Typed APIs to D-Bus, portals, procfs/sysfs and approved helpers | Unbounded arbitrary command execution |
| First-party apps | Their own user workflows and data | Global shell state |
| pacman/Flatpak | Installation, updates and package ownership | GUI privilege bypass |

The first implementation should be a hybrid process model: one main shell process for tightly coupled visual surfaces; independent user services only where crash isolation, lifecycle or security justify the boundary. Libraries and QML modules should be preferred over creating a process for every visual component.

## 3. Proposed component structure

```text
desktop/
  shell/
    core/             # app bootstrap, lifecycle, dependency wiring
    surface/          # desktop background and desktop surface
    hotbar/           # pinned/running/recent app bar
    launcher/         # search, categories, application discovery
    workspaces/       # workspace state and shortcuts
    windows/          # shell-side window tracking/actions; labwc owns WM
    widgets/          # reserved-area and widget host
    notifications/    # notification presentation and history policy
    status/           # network/audio/power/tray indicators
  ui/
    tokens/           # color, typography, spacing, radii, motion, elevation
    components/       # accessible reusable QML controls
    themes/           # original themes and user overrides
    icons/            # MineDE-owned icons only
  services/
    applications/     # desktop-entry discovery and safe launching
    session/          # session readiness and lifecycle
    settings/         # typed settings facade and persistence
    display/
    network/
    audio/
    bluetooth/
    power/
    notifications/
  integrations/
    wayland/
    dbus/
    portals/
    polkit/
    freedesktop/
  apps/               # separate first-party applications, added in later phases
  tests/
```

This is a logical module layout, not a requirement that each directory become a separate executable. Existing paths should be migrated incrementally with compatibility preserved.

## 4. API and data contracts

### 4.1 Module API rules

- Public APIs use typed C++ interfaces or registered QML types; no cross-module reach-through to internal objects.
- Asynchronous operations return a request identifier and a structured result with status, stable error code, human-readable message and optional retryability.
- Every asynchronous operation has a bounded timeout and cancellation behavior where cancellation is meaningful.
- Signals/events describe confirmed backend state changes. Optimistic UI state must be marked pending and reconciled with backend confirmation.
- D-Bus calls use documented interfaces and explicit service/object/interface names.
- Avoid parsing human-readable command output where a D-Bus API or machine-readable interface exists.
- Do not expose arbitrary shell execution to QML.
- Settings schemas are versioned and migrations are deterministic, idempotent and reversible where possible.

### 4.2 Core conceptual interfaces

| Interface | Main responsibilities | Example operations |
|---|---|---|
| ApplicationRegistry | Discover and resolve installed desktop entries | list, search, resolveId, launch |
| SessionController | Track session readiness and component health | state, reportReady, requestRestart |
| SettingsService | Validate and persist user/system preferences | read, validate, apply, reset |
| DisplayService | Query outputs and request display changes | outputs, testMode, confirm, revert |
| NetworkService | Read connection state and request approved actions | devices, profiles, activate, disconnect |
| AudioService | Read and change default sink/source and volume | devices, setVolume, setMute |
| BluetoothService | Discover and manage adapters/devices | adapters, scan, pair, connect |
| NotificationService | Receive and present notifications | publish, dismiss, history |
| ThemeService | Resolve tokens and user theme overrides | currentTheme, preview, apply |
| DiagnosticsService | Collect redacted diagnostics | health, exportReport |

These are contracts to implement and test, not a commitment to a specific D-Bus interface where upstream APIs differ.

### 4.3 Application integration

- Discover applications using XDG desktop-entry rules, including user overrides and hidden entries.
- Preserve original application icons and metadata.
- Launch using validated desktop-entry IDs and argument arrays; never interpolate untrusted strings into a shell.
- Track running applications through supported Wayland protocols and compositor capabilities. Do not assume every client exposes equivalent metadata.
- Hotbar states: pinned, running, attention, disabled/unavailable. Hover and keyboard focus reveal a label; accessible name is always present.
- Missing application targets must produce an actionable explanation, not a fake success notification.
- XWayland applications remain supported through the normal desktop-entry launch path.

## 5. Session lifecycle and reliability

### 5.1 Lifecycle states

`booting → display-manager-ready → authenticated → session-starting → compositor-ready → shell-starting → shell-ready`

Failure states are explicit: `degraded`, `recovering`, `failed`, `stopping`. A shell-ready signal must only be emitted after the shell surface is visible, its required service adapters have completed initialisation or declared degraded state, and the recovery path is available.

### 5.2 Startup sequence

1. systemd starts SDDM; SDDM authenticates the user and launches the MineDE Wayland session.
2. Session environment is established using documented Wayland/systemd user-session behavior.
3. labwc starts and loads validated configuration.
4. Session autostart starts the MineDE shell and only required helpers.
5. Shell validates runtime dependencies and connects to service adapters asynchronously.
6. Shell publishes ready/degraded state and displays Mine Welcome when first-run state requires it.
7. Optional services (cloud, account, community, Bluetooth) may initialise later and must not block the desktop.

### 5.3 Recovery policy

- A shell crash must not kill labwc or unrelated applications.
- The session supervisor may restart the shell with bounded backoff (for example 1s, 2s, 5s; maximum attempts within a time window).
- Repeated crashes enter a safe recovery surface with logs and options to restart shell, reset only user shell preferences, or open a terminal.
- Never reset user data automatically.
- If labwc exits, SDDM/systemd should provide a recoverable return to login; do not pretend the shell can recover a dead compositor.
- A broken theme must not silently expose an unbranded fallback login without a visible diagnostic.
- Recovery paths must be tested with deliberate process termination and malformed user configuration.

## 6. Visual design system

MineDE must be original, cohesive and usable as a productivity desktop. The visual language may use tactile inventory-like organization and a nine-slot hotbar interaction model, but distributed assets must be original or licensed. Do not bundle Minecraft textures, panorama, fonts, sounds, logos or other proprietary assets without explicit redistribution permission.

Design tokens:
- semantic colors: surface, elevated surface, text, muted text, accent, success, warning, danger, focus;
- typography: scalable font roles with user-selected system fonts and fallback coverage;
- spacing: a consistent base scale;
- shape/elevation: consistent radii, borders and shadow levels;
- motion: duration/easing tokens with reduced-motion and low-power alternatives;
- iconography: original MineDE icons; third-party icons remain unchanged;
- states: default, hover, focus, pressed, selected, disabled, pending, success and error.

All controls require keyboard focus, accessible name/role, visible focus, contrast validation and scalable layout. No essential meaning may be conveyed by color alone. UI must work without blur, transparency, animation or GPU-specific effects.

## 7. System-service and security boundaries

- The shell and applications run as the logged-in user, never as root.
- Privileged operations use narrowly scoped polkit actions or dedicated audited system services.
- Each privileged helper accepts a strict schema, validates all values, uses fixed executable paths and argv arrays, applies timeouts, and returns structured errors.
- No general-purpose "run command as root" API.
- Credentials/tokens must use an appropriate secret store; never write them to logs, QSettings or plain configuration.
- Use D-Bus for service APIs; portals for sandbox-facing file, URI, screenshot and other supported desktop operations.
- Treat file names, desktop entries, media metadata, network data, icons, theme packages and user-imported panoramas as untrusted.
- File operations must guard against symlink/path traversal and preserve data on failure.
- System changes must show pending state and require confirmation where disruptive.
- Do not disable package signature verification or weaken polkit for convenience.
- Cloud/account features must not be required for login, local accounts or core desktop use.

## 8. Performance and resource budgets

These are initial targets to validate on named reference hardware, not current measured results:
- shell process ready: p95 ≤ 2.0 seconds after compositor readiness;
- ordinary local UI response: p95 ≤ 100 ms;
- 60 Hz animation frame budget: 16.7 ms; sustained frame-time regressions must be profiled;
- idle shell CPU: target <2% on reference hardware after settling;
- idle shell RSS: target <250 MiB, excluding compositor, services and application clients;
- no unbounded polling, image cache growth, retained process objects or unbounded notification history;
- reduced-effects mode must work on software rendering and constrained GPUs;
- startup and interaction must remain functional when GPU acceleration is unavailable.

Measurement must record hardware, GPU/driver, resolution, scale, compositor, Qt version, test scenario and percentile methodology. Do not claim performance based on one QEMU run.

## 9. Testing and release gates

### Unit and static
- C++ service adapter tests with fake D-Bus/process backends.
- QML component tests for states, focus, scaling and keyboard behavior.
- desktop-entry parser and launch validation tests.
- settings schema, migration and invalid-input tests.
- static checks for forbidden shell interpolation, root execution and unbounded operations.

### Integration
- real labwc + Qt Wayland session in headless CI where feasible.
- D-Bus service mocks and controlled failure injection.
- XDG portal and Flatpak test application.
- notification and application launch integration.
- shell restart, compositor exit, missing service, malformed config and slow backend tests.

### Hardware and usability
- Intel, AMD, NVIDIA and software-rendering paths, with support claims limited to tested combinations.
- multi-monitor, hot-plug, mixed DPI, rotation and resolution changes.
- suspend/resume, lock/unlock, logout/relogin and user switching.
- keyboard-only and screen-reader workflows, high contrast, scaling and reduced motion.

### Release gates
No feature is marked implemented until it has source, package, tests and documented failure behavior. No desktop release is qualified by a successful compile alone. Stable package publication requires signed package/database verification, disposable VM install/update tests and recoverability checks.

## 10. Migration from the current implementation

Current implementation evidence and gaps are recorded in `MLDE_IMPLEMENTATION_AUDIT.md`. Do not rewrite the existing shell in one change. Introduce module boundaries around the working code, add tests, then migrate one component at a time. Preserve existing package and ISO workflows until replacement paths pass equivalent tests.

## 11. Decision record

Approved foundation retained: Arch Linux, systemd, pacman, Archiso, Wayland, labwc, Qt 6/QML, XWayland, SDDM, NetworkManager, PipeWire/WirePlumber and BlueZ.

Proposed decisions requiring project review:
- hybrid shell process model;
- service contracts in this document;
- initial performance budgets;
- session supervision and recovery behavior;
- staged module migration.

No new compositor, desktop framework or mandatory cloud dependency is introduced.
