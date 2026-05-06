# Screenshots

Build artifacts captured during the linux-sysadmin-lab buildout. Each screenshot corresponds to a step in the main project README.

| File | Captures |
|---|---|
| 01-vm-update-and-verify.png | Ubuntu 24.04 ARM64 install with `apt upgrade` and post-update verification |
| 03-mac-ssh-keys.png | Ed25519 keypair on the Mac with secure permissions |
| 04-passwordless-ssh-login.png | `ssh-copy-id` followed by passwordless SSH from Mac to VM |
| 05-sshd-config-hardened.png | Both `sshd_config` and the cloud-init drop-in show `PasswordAuthentication no` |
| 06-password-auth-rejected.png | Password-only login attempt rejected by the hardened VM |
| 07-system-report-output.png | `system-report.sh` running successfully |
| 08-system-report-source.png | `system-report.sh` source code |
