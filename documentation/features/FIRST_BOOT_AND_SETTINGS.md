# Mine Welcome and Mine Settings Specification

## Mine Welcome — mandatory first boot
Mine Welcome is the first-run wizard after a successful installation. It must be resumable and must not make optional online services mandatory.

### Steps
1. Welcome, release/version information, and accessibility entry point.
2. Language and locale selection, including Mine Language packs.
3. Keyboard layout and input method guidance.
4. Region, timezone, date/time format.
5. Network status and NetworkManager connection guidance.
6. Local user/profile setup or confirmation of the installer-created account.
7. Privacy choices, optional Mine Account, and cloud consent.
8. Accessibility preferences: scaling, contrast, reduced motion, keyboard navigation.
9. Security/update readiness and safe first update guidance.
10. Hardware summary: display, audio, network, battery where available.
11. Completion summary with links to Mine Settings and Mine Help.

Do not ask for credentials for optional services unless the user chooses to connect them. Handle offline setup. Avoid collecting telemetry by default. Save progress safely and allow the user to revisit settings.

## Mine Settings — Creative Inventory-inspired hub
Centralize supported customization and system configuration. Categories:
- Appearance: theme, wallpaper/panorama, hotbar, first-party icons, sounds, notifications.
- Desktop: launcher, pinned apps, window behavior, workspaces, widgets.
- Display: monitors, resolution, refresh, scaling, orientation.
- Audio: output/input, volume, mute, per-app streams.
- Network: wired, Wi-Fi, VPN, saved profiles.
- Bluetooth: adapters, pairing, connected devices.
- Power: profiles, battery, suspend and supported lid behavior.
- Users: local accounts and session controls.
- Language: language packs, locale and keyboard.
- Accessibility: contrast, text scale, reduced motion, assistive technology.
- Security: status, firewall and supported hardening controls.
- Maintenance: updates, backups and recovery.
- Account/cloud: optional Mine Account and Ender Chest with explicit consent.

## Interaction requirements
- Searchable categories and clear breadcrumbs.
- Explain whether a setting is user-level or requires administrator authorization.
- Preview changes where practical.
- Confirm disruptive changes and provide a safe fallback.
- Persist preferences and restore last selected category.
- Clearly mark unsupported/hardware-dependent settings.
- Full keyboard navigation, focus order, accessible labels, and responsive scaling.
