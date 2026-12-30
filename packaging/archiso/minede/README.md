# MLDE Arch Linux VM test image

This profile layers the MLDE Arch package onto Archiso's upstream releng image.
SDDM automatically starts the MLDE Wayland session for the unprivileged
`liveuser` account. The graphical session is labwc; this test image does not
install GNOME or KDE.

The image includes NetworkManager, PipeWire/WirePlumber, BlueZ, XWayland and Mesa
for exercising the required desktop integrations. Missing hardware or optional
services must be handled as unavailable by the shell, not represented by fake state.

The ISO is for disposable VM testing only. It is not the MineLinux distribution
installer and does not modify disks automatically. No MineLinux installer is
included.

The workflow builds the MLDE Arch package first, publishes it to a temporary
build-only pacman repository, and installs it into the live image. That local
repository is not embedded as an update source. The test-only repository settings
are confined to the image build; installed package signature policy is unchanged.

Use a recent x86_64 VM with UEFI or BIOS firmware, at least 4 GB RAM, 2 CPU cores,
and a 30 GB virtual disk. Verify the published SHA-256 checksum before booting.
Confirm SDDM selects `mlde.desktop`, labwc starts, and the MLDE shell launches
without a root session.
