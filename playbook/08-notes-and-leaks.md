# Phase 7 — Keeping notes & repos without leaking

## Two places, never mixed
| Private journal (local, encrypted, no remote) | Public notes (optional, e.g. GitHub) |
|---|---|
| real IPs, MACs, SSIDs, serials, router screenshots | concepts, commands, lessons learned |
| what is **still unprotected** | generic, anonymised examples |

## Anonymise
IPs → `192.0.2.x`, `198.51.100.x`, `203.0.113.x`, `2001:db8::` (documentation ranges) · MACs → `00:00:5e:00:53:xx` ·
names → generic. Screenshots leak serials/MACs/IPs and EXIF metadata: don't commit them.
An SSID + BSSID can be **geolocated** (wardriving databases).

## Git identity
Use GitHub's **noreply email** (Settings → Emails → "Keep my email addresses private"; also enable
"Block command line pushes that expose my email"):
`git config --global user.email "ID+USERNAME@users.noreply.github.com"`

## Anti-leak pre-commit hook (this repo ships one)
`scripts/pre-commit.sh` + `.gitleaks.toml`: requires noreply email, blocks risky file types, runs
[gitleaks](https://github.com/gitleaks/gitleaks) (secrets, MACs, real IPs, default SSIDs) and checks a
**personal forbidden-strings list kept outside the repo** (`~/.config/home-security-audit/forbidden.txt`:
your public IP, SSIDs, name, email, serials — one per line).
Install: `ln -sf ../../scripts/pre-commit.sh .git/hooks/pre-commit` (works in Git Bash on Windows too).

## Concepts to study
OSINT aggregation (small details → full picture), secret scanning, git history is forever (rewriting needs force-push).
