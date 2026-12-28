# Gaming, Graphics, and Hardware Compatibility

## Goal
MineLinux is intended to be gaming-capable while remaining a general-purpose Arch Linux distribution. Compatibility claims must be supported by test evidence and must not promise performance on untested hardware.

## Graphics stack
- Wayland-first labwc session.
- XWayland for applications/games that still require X11.
- Support the Arch graphics stack for Intel, AMD, NVIDIA, and hybrid graphics as appropriate to upstream driver availability.
- Keep firmware and driver licensing/provenance clear.
- Provide diagnostics for renderer, driver, display modes, and session type.
- Gracefully explain missing acceleration or unsupported features.

## Gaming workflows
- Native Linux games and supported compatibility layers may be installed through Mine Software or documented user setup.
- Preserve game launch arguments, controller mappings, and user configuration.
- Support common game controllers through Linux input interfaces.
- Do not bundle proprietary game launchers or game assets without permission.
- Keep gaming mode/optimizations optional, transparent, and reversible.
- Do not disable security protections silently for performance.

## Display and input
- Multi-monitor layout, refresh rate, resolution, scaling, and orientation.
- Keyboard, mouse, touchpad, and controller support.
- Clear handling of variable refresh rate/HDR only where the compositor/driver path supports them.
- Test fullscreen, focus transitions, suspend/resume, and mixed-DPI behavior.

## Audio and power
- PipeWire/WirePlumber audio routing and low-latency configuration where supported.
- Battery/power profile visibility and sensible laptop defaults.
- No universal latency/performance claim without benchmark evidence.

## Validation matrix
Test Intel/AMD/NVIDIA where available; hybrid GPU selection; Wayland and XWayland game paths; fullscreen/windowed; controllers; audio; suspend/resume; multi-monitor; and update/driver recovery. Record hardware, driver, kernel, compositor, game/runtime versions, frame/latency measurements, and failures.
