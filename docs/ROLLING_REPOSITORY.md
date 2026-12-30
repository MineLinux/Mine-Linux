# MineLinux Repository (MLR)

MLR is MineLinux's own signed package repository. It is separate from Arch Linux's official repositories and from the MineLinux source repository.

## Package-management layers

- **pacman** remains the native Arch package manager and manages Arch system packages and dependencies.
- **minepkg** is the planned MineLinux-facing package-management command. It will provide a curated MineLinux interface while delegating transactions and dependency resolution to pacman. It must not replace or fork pacman.
- **MLR** is the MineLinux package repository served independently from the source repository.
- **mlde** is the Arch package name for MineLinux Desktop Environment (MineDE).

The intended user interface is:

```sh
sudo minepkg install mlde
sudo minepkg remove mlde
minepkg search terminal
minepkg info mlde
sudo minepkg update
```

The minepkg command is a planned interface; it is not yet implemented by this repository workflow.

## Repository layout and endpoints

The dedicated publication repository is `MineLinux/MineLinux-Repository`. The intended GitHub Pages endpoints, after Pages is enabled for that repository, are:

- Stable: `https://minelinux.github.io/MineLinux-Repository/stable/$arch`
- Development: `https://minelinux.github.io/MineLinux-Repository/development/$arch`

The publication workflow pushes repository content to the target repository's `main` branch; it does not enable Pages automatically. The current build targets `x86_64`; do not advertise other architectures until their packages are built and tested.

## Required GitHub configuration

In the **MineLinux/Mine-Linux** source repository:

- Secret `MINE_REPOSITORY_TOKEN`: a fine-grained token with Contents: Read and write access only to `MineLinux/MineLinux-Repository`.
- Secret `MINE_REPO_PRIVATE_KEY`: ASCII-armored private GPG signing key. Use the existing MineLinux Repository Signing key. Never commit or paste the private key.
- Secret `MINE_REPO_KEY_PASSPHRASE`: passphrase for that encrypted signing key. Add it directly in GitHub Actions secrets; never share it in chat or commit it.
- Variable `MINE_REPO_KEY_ID`: full signing-key fingerprint.
- Create environments `mine-repository-development` and `mine-repository-stable`; protect stable with required reviewers and restrict development deployment to `feat/mine-rolling-repository`.

In **MineLinux/MineLinux-Repository**, configure GitHub Pages to deploy from the `main` branch and root directory. The public key and fingerprint are published for discovery, but clients must verify the fingerprint through an independent official channel before trusting it.

## Client configuration

After Pages is enabled, the public key is independently verified, and the key is installed into pacman's trusted keyring, add:

```ini
[mine-linux]
SigLevel = Required DatabaseOptional
Server = https://minelinux.github.io/MineLinux-Repository/stable/$arch
```

For development, use a distinct repository block and endpoint:

```ini
[mine-linux-development]
SigLevel = Required DatabaseOptional
Server = https://minelinux.github.io/MineLinux-Repository/development/$arch
```

Do not enable both channels unless intentionally testing development packages. Package signatures are mandatory; database signatures are generated and verified by CI.

## Publication and integrity guarantees

- Publishing is manual through `workflow_dispatch`; select the development channel for initial testing. Stable publication requires the protected stable environment's approval.
- Each publish replaces only the selected channel directory. The other channel, README, and unrelated repository files remain intact.
- Every package is detached-signed with the MineLinux repository key.
- The repository database is signed with `repo-add --sign --key`.
- CI verifies package signatures, database signature, and SHA-256 checksums using `sha256sum --check --strict`.
- The workflow fails closed if any signing credential or the target-repository token is missing.
- Never use `SigLevel = Never`, `TrustAll`, or unsigned packages as workarounds.
- The signing key must be distributed through a separately verified keyring/bootstrap mechanism before users enable MLR.

## Arch VM acceptance test

The repository is not considered production-ready until a disposable Arch Linux VM has successfully:
1. Imported and locally trusted the independently verified MineLinux signing key.
2. Synced the MLR database with signature checking enabled.
3. Installed `mlde` from MLR with pacman.
4. Upgraded that package from a newer published build.
5. Removed the package cleanly.
6. Repeated database/package signature verification and SHA-256 manifest checks.

Do not test against the host's real package database. Never disable signature checks to make a test pass.

## Current limitations

- GitHub Pages must be verified after the first successful publication.
- The minepkg frontend is a planned interface, not yet shipped.
- The Arch VM installation/update acceptance test remains pending until executed and its logs reviewed.
- Mine Update's unattended transaction behavior requires separate review before production use.
- The `mlde` PKGBUILD now pins its Git VCS source to immutable commit `3defd1c20587815334ebbfe392979d1e49802d74`. `sha256sums=('SKIP')` remains because makepkg's Git VCS source protocol does not validate a tarball checksum; the immutable commit is the source identity. Before stable releases, convert this to a commit-addressed source archive and replace `SKIP` with its independently computed SHA-256 checksum.
