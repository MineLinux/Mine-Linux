# MineLinux Security Model

Principles: least privilege, defense in depth, secure defaults, signed packages, minimal personal-data collection, safe failure and recoverability.

Use polkit and narrow audited helpers. Validate inputs at privilege boundaries. Avoid shell command construction from user input. Never run the entire GUI as root.

Keep pacman signature verification enabled. Explain third-party repository risks. Show Flatpak remotes and permissions. Do not advise disabling signature checks as a routine workaround.

Partitioning, formatting, encryption, backup deletion and restore-overwrite require explicit target review and confirmation. Prefer reversible operations. Never silently format disks.

Use OS secret storage. Never log tokens/passwords/private keys. Scope and revoke cloud tokens. Verify SSH host keys. Remote access is not enabled by default. Telemetry remains off unless separately approved with disclosure and controls.

Provide private vulnerability reporting, triage, reproduction, impact assessment, remediation and supported-version communication.

## Checklist
- [ ] Privileged helpers validate inputs and authorization.
- [ ] No embedded secrets/plaintext credentials.
- [ ] Package signature verification enabled.
- [ ] Destructive installer actions require explicit confirmation.
- [ ] Cloud permissions scoped and revocable.
- [ ] Logs redact sensitive data.
- [ ] Updates/recovery fail safely.
- [ ] Third-party dependencies/assets have provenance and license records.
