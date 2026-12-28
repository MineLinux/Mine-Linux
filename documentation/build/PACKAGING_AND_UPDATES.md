# Packaging, Repository and Updates

Follow Arch packaging conventions. Verify source URLs, checksums/signatures and licenses. Separate runtime/build/optional dependencies. Avoid unnecessary upstream conflicts. Ensure clean install, upgrade and removal.

Mine Software may manage Flatpak alongside native packages. Show origin/remote, publisher, app ID, version, runtime, permissions, size and update status. Never hide sandbox permissions.

If a MineLinux package repository is introduced, sign metadata/packages, document trusted-key setup, separate staging/stable channels, promote only tested artifacts and define key rotation/compromise response.

## mine-update
The preinstalled command uses pacman safely, prevents concurrent package managers, preserves signature verification and package locks, explains proposed changes, reports partial failures and offers recovery guidance. No silent destructive cleanup or unreviewed repository changes. Preserve logs and exit codes.

Record release version, source commit, build time, package manifest, channel, checksum, signature, qualification status, changelog and known issues.
