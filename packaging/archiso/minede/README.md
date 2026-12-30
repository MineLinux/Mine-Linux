# MineDE Arch test ISO profile

This profile overlay is applied to Archiso's upstream `releng` profile in GitHub Actions.
It creates a disposable Arch Linux live environment that automatically logs in as the
unprivileged `liveuser` on tty1 and starts the packaged MineDE Wayland session.

The ISO is for VM testing only. It is not the MineLinux distribution installer and it
does not modify disks automatically. The upstream Archiso boot/install environment is
retained, but no MineLinux installer is included.

The workflow builds the MineDE Arch package first, publishes it to a temporary local
pacman repository, and asks mkarchiso to install it into the live image. The local
repository is build-time-only and is not embedded as an update source.

Use a recent x86_64 VM with UEFI or BIOS firmware, at least 4 GB RAM, 2 CPU cores,
and 30 GB virtual disk. This is a live test image; installation to disk is not part
of this milestone. Test the session, application launching, hotbar, window tracking,
network, audio and Bluetooth where VM hardware supports them.
