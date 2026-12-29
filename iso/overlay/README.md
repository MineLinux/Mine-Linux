# Live ISO overlay

The profile overlay creates a dedicated `mine-live` system user and grants
passwordless SDDM authentication only to that exact account through
`pam_succeed_if`. The user is not root, is not in wheel, and is not granted
sudo. Other users still authenticate through Arch's normal `system-login`
PAM stack.

The greeter exposes this as an explicit **Try MineLinux (Live)** action. It is
not automatic login. This temporary account exists only in the volatile live
environment. Installed-system account creation and authentication remain
separate and must be implemented by the installer/first-boot flow.

No installer or Install boot option is included in this profile.
