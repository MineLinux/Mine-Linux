# System Services and Hardware Integration

- **Network:** NetworkManager is the foundation. Mine Network uses supported interfaces for Wi-Fi, wired profiles, status, diagnostics and supported VPN/proxy integration. Never log credentials.
- **Audio:** PipeWire/WirePlumber provide device selection, volume, routing, microphone and profiles. Avoid competing audio daemons; test USB, Bluetooth and HDMI where available.
- **Bluetooth:** BlueZ handles discovery, pairing and connection. Require explicit pairing, show identity/trust and support disconnect/removal.
- **Display/graphics:** Wayland/labwc is native; XWayland supports X11 apps. Support arrangement, resolution, scaling and refresh. Document Intel, AMD, NVIDIA and hybrid graphics; do not claim compatibility without qualification.
- **Power:** Expose battery/profile data when available. Use supported suspend/hibernate/shutdown mechanisms. Do not silently change firmware/kernel settings.
- **Users/permissions:** standard Linux users/groups, PAM and polkit. Privileged actions require authentication. Never embed root credentials.
- **SSH/SFTP:** established secure clients, host-key verification and secure-agent integration. Never weaken SSH defaults.
- **Diagnostics:** structured privacy-conscious logs; redact tokens, passwords, private keys and user content. Show diagnostic exports and require consent.
