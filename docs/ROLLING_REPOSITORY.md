# MineLinux rolling pacman repository

## Repository endpoints

After the first successful Pages deployment:

- Stable: `https://minelinux.github.io/Mine-Linux/stable/$arch`
- Development: `https://minelinux.github.io/Mine-Linux/development/$arch`

The repository name and Pages base URL must be checked against the actual Pages site URL before distributing configuration. The workflow deliberately fails closed unless signing credentials are configured.

## Required GitHub configuration

Configure these repository/environment values before dispatching a publish:

- Secret `MINE_REPO_PRIVATE_KEY`: ASCII-armored private GPG signing key. Use the existing **MineLinux Repository Signing** key; never commit the private key.
- Variable `MINE_REPO_KEY_ID`: full signing-key fingerprint.
- Enable GitHub Pages with **GitHub Actions** as the deployment source.
- Create GitHub environments `mine-repository-development` and `mine-repository-stable`. Protect the stable environment with required reviewers.

The public key must be distributed to users through a separately verified keyring/bootstrap package and its fingerprint published through the official MineLinux website/release notes. Do not ask users to trust a key downloaded from the same unsigned repository.

## Client configuration

Once the signing key is installed and locally trusted, add one repository block to `/etc/pacman.conf`:

```ini
[mine-linux]
SigLevel = Required DatabaseOptional
Server = https://minelinux.github.io/Mine-Linux/stable
```

For development builds, use a separate repository identifier and URL:

```ini
[mine-linux-development]
SigLevel = Required DatabaseOptional
Server = https://minelinux.github.io/Mine-Linux/development
```

Then run `sudo pacman -Syu`. Users should not enable both channels unless they intentionally want development packages.

## Release safety

- CI artifacts are not the package repository and retain the existing one-day retention policy.
- Stable publication is manual and protected by the stable GitHub environment.
- Publishing is blocked if the private key or key fingerprint is missing.
- Packages and repository database are signed and verified before deployment.
- Never use `SigLevel = Never`, `TrustAll`, or `--disable-download-timeout` as a workaround.
- A failed update must leave pacman's transaction failure visible; do not report success.
- The existing Mine Update systemd service currently uses noninteractive pacman. Review transaction safety and VM-test it before enabling unattended updates on production installations.
