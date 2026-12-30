# MineDE Arch test ISO profile

This profile overlays Archiso's upstream releng profile with a full GNOME graphical
live desktop as the reliable first-boot environment. GDM automatically logs in the
unprivileged `liveuser` account. The MineDE package is also installed and its
Wayland session remains available to select from the login/session menu for testing.

GNOME is a temporary test-environment fallback, not a change to MineLinux's approved
Qt 6/QML + labwc desktop architecture. The purpose is to get a working graphical
environment on the VM so MineDE can be launched and debugged from there.

The ISO is for VM testing only. It is not the MineLinux distribution installer and
does not modify disks automatically. It retains Archiso's live environment. No
MineLinux installer is included.

The workflow builds the MineDE Arch package first, publishes it to a temporary local
pacman repository, and installs it into the live image. The local repository is
build-time-only and is not embedded as an update source.

Use a recent x86_64 VM with UEFI or BIOS firmware, at least 4 GB RAM, 2 CPU cores,
and 30 GB virtual disk. Test GNOME first, then select the MineDE session from the
GDM session chooser to investigate the desktop startup problem.
