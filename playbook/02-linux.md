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
- `~/.netrc`, `.env` files.
- **Shell history** — check every shell, not only bash. fish keeps it in `~/.local/share/fish/fish_history`, not `~/.*history`:
  ```sh
  grep -ciE 'password|passwd|token|secret|api_key|authorization:|bearer |cookie:' \
    ~/.bash_history ~/.zsh_history ~/.local/share/fish/fish_history 2>/dev/null
  ```
  Report counts and the commands involved with values masked. Typical finds: Wi-Fi passwords from
  `nmcli device wifi connect … password …`, session cookies and `Authorization` headers pasted into `curl`.
- Cleaning: back up the history file into the encrypted vault, then remove the matching entries.
  For fish, `history delete` from a script may not remove everything: edit the file directly
  (each entry starts with `- cmd:`) and check again afterwards. Then `sudo fstrim -v /home` (see Phase 3, secure deletion).
- Avoid it next time: `nmcli --ask device wifi connect NAME` prompts for the password; in bash/zsh/fish
  a command starting with a space is not saved (bash needs `HISTCONTROL=ignorespace`, zsh `setopt HIST_IGNORE_SPACE`).

## 7. Screen lock, firmware
- Screen lock on idle (5–10 min is reasonable for a laptop; check the idle daemon's config, e.g. `hypridle.conf`);
  optional BIOS/UEFI password; Secure Boot if the distro supports it.

## 7b. Software from unofficial sources
Games, cracks, emulators/compatibility layers, tools from random repos: they run with **your user's rights**
(under Wine too: drive `Z:` is your whole filesystem).
- Inventory: what it is, where it came from (`git -C DIR remote -v`), whether you built it yourself.
- Look before scanning: installers, `.bat`/`.ps1`/`.lnk`/`.scr` files or "run this first" notes are red flags.
- Build scripts: download URLs pinned with SHA-256? Dependencies only from the official registry
  (`grep '^source' Cargo.lock | sort | uniq -c`, `package-lock.json` `resolved`)?
- Scan without running anything: `sudo freshclam` then `clamscan -r -i --max-filesize=300M DIR`.
  0 detections lowers the risk, it does not prove the files are clean.
- Persistence check: `~/.config/autostart`, `~/.config/systemd/user`, `systemctl --user list-timers`,
  crontab, recently modified shell rc files, new files in `~/.local/bin`, unexpected outbound connections (`ss -tnp`).
- Mitigation: close the encrypted vault while such software runs; delete old variants you no longer use.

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
