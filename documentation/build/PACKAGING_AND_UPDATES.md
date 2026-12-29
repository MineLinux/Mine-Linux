# Packaging, Repository and Updates

Follow Arch packaging conventions. Verify source URLs, checksums/signatures and licenses. Separate runtime/build/optional dependencies. Avoid unnecessary upstream conflicts. Ensure clean install, upgrade and removal.

Mine Software may manage Flatpak alongside native packages. Show origin/remote, publisher, app ID, version, runtime, permissions, size and update status. Never hide sandbox permissions.

If a MineLinux package repository is introduced, sign metadata/packages, document trusted-key setup, separate staging/stable channels, promote only tested artifacts and define key rotation/compromise response.

## mine-update
The preinstalled command uses pacman safely, prevents concurrent package managers, preserves signature verification and package locks, explains proposed changes, reports partial failures and offers recovery guidance. No silent destructive cleanup or unreviewed repository changes. Preserve logs and exit codes.

Record release version, source commit, build time, package manifest, channel, checksum, signature, qualification status, changelog and known issues.


### Current ISO implementation

The build profile uses one pinned Arch Linux Archive snapshot for `core`,
`extra` and `multilib` package inputs. Before finalizing the live image,
the generated pacman.conf is restored to the standard mirrorlist for all
three repositories, preserving rolling updates. The temporary
`minelinux-local` repository exists only during image construction and is
removed from the live image before validation.

The ISO installs `/usr/bin/mine-update`. Its interactive menu separates
checking from applying a full upgrade. Privileged actions use polkit
authorization, serialize Mine Update runs with `flock`, refuse to proceed
when pacman's database lock already exists, retain pacman signature checking,
leave pacman's normal transaction confirmation enabled, and log operations to
`/var/log/mine-update.log`. It does not delete locks, remove packages, or
perform unattended upgrades. Hardware/session and installed-system
authorization behavior still requires QEMU and installed-system testing.
