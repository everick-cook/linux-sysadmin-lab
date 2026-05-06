# Linux Sysadmin Lab

A multi-VM Linux administration lab running locally on an Apple Silicon Mac via UTM virtualization. Built to exercise the day-to-day skills of a junior Linux administrator: SSH hardening, user management, service configuration, log analysis, and shell scripting.

## What this demonstrates

Maps to these responsibilities from junior systems administrator and IT support job descriptions:

- "Administer and support Linux and/or Windows-based components"
- "Identifying and resolving common technical problems"
- "Leverage current automation technologies and scripting"
- "Support system and network vulnerability assessments and the implementation of security best practices and hardening measures"
- "Maintaining system documentation"

## Current state

This is **Phase 1** of the lab — a single hardened Ubuntu host with a system-reporting script. Phase 2 (a second host running Rocky Linux for distro-comparison work, plus Ansible automation of the hardening run) is in progress.

## Architecture

```
   Mac (Apple Silicon, UTM virtualization)
   ┌─────────────────────────────────────────┐
   │                                         │
   │  ┌──────────────────┐                   │
   │  │ ubuntu01         │                   │
   │  │ Ubuntu 24.04 LTS │                   │
   │  │ ARM64 (aarch64)  │                   │
   │  │ 4 GB RAM, 20 GB  │                   │
   │  │ Hardened sshd    │                   │
   │  └──────────────────┘                   │
   │                                         │
   │  Key-based SSH from host                │
   │  192.168.64.3                           │
   └─────────────────────────────────────────┘
```

## What's in this repo

| Path | Description |
|---|---|
| `/scripts/system-report.sh` | Bash script that prints hostname, uptime, disk usage, memory, and top 5 CPU-using processes. |
| `/screenshots/` | Build-out artifacts captured at each step. |
| `/screenshots/README.md` | Index of what each screenshot shows. |

## Build summary

### 1. VM provisioning

Ubuntu Server 24.04.4 LTS (ARM64) installed in UTM with 4 GB RAM, 2 vCPUs, and a 20 GB disk. Post-install: full system update with `apt update && apt upgrade -y`, then verified the build with `uname -a`, `df -h`, and `free -h`.

![VM update and verification](./screenshots/01-vm-update-and-verify.png)

### 2. SSH key-based authentication

Generated an Ed25519 keypair on the Mac and copied the public key to the VM with `ssh-copy-id`. After this, password prompts go away — the Mac authenticates with its private key automatically.

Mac side, showing the keypair with correct file permissions (`600` on the private key, `644` on the public):

![Mac SSH keys](./screenshots/03-mac-ssh-keys.png)

First successful passwordless login from the Mac to the VM:

![Passwordless SSH login](./screenshots/04-passwordless-ssh-login.png)

### 3. SSH server hardening

Disabled root SSH login and password authentication so the only way into the VM is with the Mac's private key.

This step had a wrinkle worth documenting. The first time I edited `/etc/ssh/sshd_config` and set `PasswordAuthentication no`, password logins still worked. The reason: Ubuntu ships with a cloud-init drop-in file at `/etc/ssh/sshd_config.d/50-cloud-init.conf` that overrides values in the main config, and it sets `PasswordAuthentication yes`. Files in `sshd_config.d/` win over the main config because of how `Include` directives are processed. Fix: edit the drop-in file to also say `no`. Both files now agree:

![sshd hardening verified](./screenshots/05-sshd-hardening-config-resolved.png)

Verified the lockdown actually works by attempting a password-only login from the Mac:

```bash
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no everick@192.168.64.3
```

The VM correctly refuses:

![Password auth rejected](./screenshots/06-password-auth-rejected.png)

### 4. System-reporting script

Wrote `system-report.sh` to print a quick health snapshot of the host: hostname, uptime, disk usage (excluding tmpfs noise), memory, and the top 5 CPU-using processes. Made executable with `chmod +x` and run with `./system-report.sh`.

Sample output:

![system-report.sh running](./screenshots/07-system-report-output.png)

Source code:

![system-report.sh source](./screenshots/08-system-report-source.png)

The script lives at [`/scripts/system-report.sh`](./scripts/system-report.sh).

## Skills exercised

- Linux command line (Bash, common utilities)
- User and group administration
- SSH configuration and key-based authentication
- `sshd_config` and the `sshd_config.d/` Include hierarchy
- Service management with `systemctl`
- Log inspection with `journalctl`
- Bash scripting (shebang, `echo`, command substitution, pipelines)
- File permissions (`chmod`, the meaning of `-rwx------`)
- UTM virtualization on Apple Silicon (ARM64)

## Lessons learned

- **Disabling root SSH on day one is non-negotiable.** Public-facing fail2ban reports show hundreds of failed root login attempts per hour against any internet-exposed Linux box. The simplest defense is to never let root log in over SSH at all.
- **Read every config file the daemon loads, not just the obvious one.** Spent real time wondering why my `sshd_config` change had no effect. The answer was a drop-in file in `sshd_config.d/` that I didn't know existed. Now I always check `Include` directives first.
- **Test the lockdown after you set it.** Editing `PasswordAuthentication no` and assuming it works is not the same as actually trying a password login and watching the server refuse. Screenshot #6 is the proof.
- **Tight private-key permissions matter.** SSH refuses to use a private key with looser-than-`600` permissions. The defaults from `ssh-keygen` are correct, but it's worth knowing why so a future broken permission isn't a mystery.

## What I'd build next

- A second VM running Rocky Linux 9 (ARM64) to practice the same hardening run with `dnf` and `firewalld` instead of `apt` and `ufw`. Document the differences.
- An Ansible playbook that performs the entire hardening run on a fresh VM in one command.
- A `multi-host-report.sh` wrapper that runs `system-report.sh` against both VMs over SSH and aggregates the output.
- Add Prometheus + Grafana for metrics dashboards.

## Lab environment

| Component | Detail |
|---|---|
| Host | 2026 MacBook Air (Apple Silicon M5, 24 GB RAM) |
| Hypervisor | [UTM](https://mac.getutm.app/) (free, native ARM64) |
| Guest OS | Ubuntu Server 24.04.4 LTS, ARM64 |
| Kernel | 6.8.0-111-generic |
| Architecture | aarch64 |
