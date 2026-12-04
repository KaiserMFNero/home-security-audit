# Phase 1 — Linux PC

Commands for systemd-based distros; adapt package commands (pacman / apt / dnf).

## 1. Disk encryption
- `lsblk -f` → `crypto_LUKS` under root/home? If not: decide (reinstall with LUKS later?) and protect sensitive
  files with an encrypted vault (gocryptfs / Cryptomator). Record the decision.

## 2. Updates & known vulnerabilities
- Update: `sudo pacman -Syu` / `sudo apt update && sudo apt full-upgrade` / `sudo dnf upgrade`.
- Known CVEs in installed packages: `arch-audit` (Arch), `debsecan` (Debian), `dnf updateinfo list security` (Fedora).
- Kernel running = installed? `uname -r` vs package version (reboot after kernel updates).

## 3. Users, groups, privileges
- `id` → membership in `docker` (= root-equivalent), `wheel`/`sudo`, `libvirt` etc. Remove what isn't needed.
- `sudo -l` → no broad `NOPASSWD`.

## 4. Listening services & firewall
- `ss -tulpn` → only localhost / known services. Anything on `0.0.0.0` or `[::]` → justify or disable.
- Firewall: `sudo ufw status verbose` / `sudo firewall-cmd --list-all` / `sudo nft list ruleset`.
- Name-resolution protocols: LLMNR off (`/etc/systemd/resolved.conf.d/*.conf` → `LLMNR=no`).
- Remote access tools (Tailscale/ZeroTier/ngrok/funnels): `tailscale status`, `tailscale funnel status`
  — nothing public unless intended.

## 5. SSH
- Key without passphrase? `ssh-keygen -y -P "" -f ~/.ssh/id_ed25519 >/dev/null && echo NO-PASSPHRASE`
  → add one: `ssh-keygen -p -f ~/.ssh/id_ed25519` (needs a real terminal).
- If an SSH server runs: `PasswordAuthentication no`, `PermitRootLogin no`.

## 6. Leftover credentials
- Cloud CLIs: `~/.aws`, `~/.config/gcloud`, `~/.azure`, `~/.kube` — remove unused/invalid credentials.
- `~/.netrc`, `.env` files, tokens in shell history (`grep -iE 'token|password|secret' ~/.*history` — show matches masked).

## 7. Screen lock, firmware
- Screen lock on idle; optional BIOS/UEFI password; Secure Boot if the distro supports it.

## 8. Optional: full audit with Lynis
[Lynis](https://github.com/CISOfy/lynis) checks hundreds of settings and prints warnings, suggestions
and a hardening index.
```sh
sudo pacman -S lynis    # or: sudo apt install lynis / sudo dnf install lynis
sudo lynis audit system
# details: /var/log/lynis.log, /var/log/lynis-report.dat
```
- Keep reports in the **private journal** (they describe the machine).
- Claude: start from the *Warnings*, then *Suggestions* relevant to the threat model; explain each
  before changing anything. A higher index is not the goal — removing real risks is.

## Concepts to study
LUKS vs file-level encryption, least privilege (docker group!), listening sockets, SSH key passphrases,
distribution security trackers / CVEs.
