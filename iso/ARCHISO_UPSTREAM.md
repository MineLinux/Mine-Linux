# Archiso upstream provenance

- Upstream: https://github.com/archlinux/archiso
- Profile used: `configs/releng`
- Revision: `8e3ead17e1e5cfde503534d23be918b8787d3dd3`
- Revision observed: 2026-12-28
- Upstream profile documentation: https://github.com/archlinux/archiso/blob/master/docs/README.profile.rst

The ISO build script checks out this exact upstream revision before copying
`configs/releng`. This keeps the bootloader layouts, hooks, permissions,
initramfs configuration, and other upstream profile machinery intact.

MineLinux overlays only its product branding and live-session configuration.
Arch package names, package-signing configuration, upstream copyright notices,
technical provenance, and licenses are not globally rewritten. The Archiso
source and profile remain governed by their upstream license; see the upstream
repository for its license and notices.
