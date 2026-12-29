# Live ISO overlay

The profile overlay creates a dedicated `mine-live` system user and grants
passwordless SDDM authentication only to that exact account through
`pam_succeed_if`. The policy is staged at `/etc/minelinux/sddm-live.pam`;
an SDDM service drop-in copies it over the package-provided PAM file in
`ExecStartPre`, after package installation and immediately before the daemon
starts. The same pre-start hook applies the MineLinux `/etc/os-release`
override so the graphical session identifies itself as MineLinux. This avoids
Archiso's pre-package overlay ordering overwriting package-owned files. The user is not root, is not in wheel, and is not granted sudo. Root authentication is explicitly denied by the SDDM stack; other
users still authenticate through Arch's normal `system-login` PAM stack.

The greeter exposes this as an explicit **Try MineLinux (Live)** action. It is
not automatic login. This temporary account exists only in the volatile live
environment. Installed-system account creation and authentication remain
separate and must be implemented by the installer/first-boot flow.

No installer or Install boot option is included in this profile.
