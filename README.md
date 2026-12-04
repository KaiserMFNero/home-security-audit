# home-security-audit

A step-by-step playbook to audit and harden **your own PC (Windows or Linux) and home network**,
designed to be run together with [Claude Code](https://claude.com/claude-code).

It contains **only the method** — no personal data. Your findings go into a private journal
*outside* this repo.

## How to use it with Claude Code
1. Clone the repo and open Claude Code in it:
   ```sh
   git clone https://github.com/KaiserMFNero/home-security-audit
   cd home-security-audit
   claude
   ```
2. Say: **"Start the security audit following CLAUDE.md."**
3. Claude Code will ask a few questions (OS, threat model, where to keep the private journal),
   then go phase by phase: **read-only checks first, every change explained and confirmed by you.**

You can also use it without Claude Code: each file in `playbook/` is a readable checklist.

## Phases
| # | Phase | File |
|---|-------|------|
| 0 | Threat model & ground rules | [playbook/00-threat-model.md](playbook/00-threat-model.md) |
| 1 | Windows PC | [playbook/01-windows.md](playbook/01-windows.md) |
| 1 | Linux PC | [playbook/02-linux.md](playbook/02-linux.md) |
| 2 | Accounts, passwords, MFA | [playbook/03-accounts-mfa.md](playbook/03-accounts-mfa.md) |
| 3 | Sensitive files & secure deletion | [playbook/04-data-at-rest.md](playbook/04-data-at-rest.md) |
| 4 | Home network & router | [playbook/05-home-network.md](playbook/05-home-network.md) |
| 5 | IoT / smart devices | [playbook/06-iot.md](playbook/06-iot.md) |
| 6 | Encrypted DNS | [playbook/07-dns.md](playbook/07-dns.md) |
| 7 | Keeping notes & repos without leaking | [playbook/08-notes-and-leaks.md](playbook/08-notes-and-leaks.md) |

Templates for the private journal: [`templates/`](templates/).

## Principles
- **Only your own devices and network.** Scanning or testing other people's systems without permission is illegal in most countries.
- **Look before you touch.** Read-only discovery first; changes only after you understand and approve them.
- **Write decisions down.** Why you did (or didn't) do something matters as much as the setting itself.
- **Never publish findings.** IPs, MACs, Wi-Fi names, serials, "what is still unprotected" — all stay private.

## Further resources
This playbook is the guided, explain-first layer. These projects go deeper on single areas:

| Area | Project | How it fits |
|---|---|---|
| Windows settings audit | [HardeningKitty](https://github.com/scipag/HardeningKitty) | audit mode in phase 1 (Windows) |
| Linux settings audit | [Lynis](https://github.com/CISOfy/lynis) | `lynis audit system` in phase 1 (Linux) |
| Industry baselines | [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks) | reference for "why" a setting matters |
| Windows hardening scripts | [Harden-Windows-Security](https://github.com/HotCakeX/Harden-Windows-Security), [privacy.sexy](https://github.com/undergroundwires/privacy.sexy) | ⚠️ powerful, can break things — read, don't run blindly |
| Personal checklist | [personal-security-checklist](https://github.com/Lissy93/personal-security-checklist) | accounts, devices, privacy |
| Tools & services | [Privacy Guides](https://www.privacyguides.org) | choosing password managers, browsers, DNS… |
| Routers | [RouterSecurity.org](https://routersecurity.org) | complete router checklist (phase 4) |
| Secret scanning | [gitleaks](https://github.com/gitleaks/gitleaks), [trufflehog](https://github.com/trufflesecurity/trufflehog), [pre-commit](https://pre-commit.com) | phase 7 |

## License
MIT — see [LICENSE](LICENSE).
