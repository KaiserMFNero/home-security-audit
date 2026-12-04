# Phase 3 — Sensitive files & secure deletion

## 1. Find plaintext secrets (show names/headers only, never contents)
Look for: password exports (`*password*.csv`, `*.json` from password managers), `*.vcf` contacts exports,
`.env`, private keys (`*.pem`, `*.key`, `id_*`), VPN configs (`*.ovpn` contain private keys),
**2FA recovery codes** (`*recovery*`, `*backup*codes*`), OAuth `client_secret*.json`, ID/passport scans,
bank statements, payslips, contracts. Check **Downloads, Desktop, Documents, Recycle Bin/Trash**.

- Windows (PowerShell):
  ```powershell
  Get-ChildItem $HOME -Recurse -File -EA 0 -Include *.csv,*.vcf,*.env,*.pem,*.key,*.ovpn,*recovery*,*secret*,*password* |
    Where FullName -notmatch 'AppData|node_modules|\.git' | Select FullName,Length,LastWriteTime
  ```
- Linux:
  ```sh
  find ~ -xdev \( -path '*/node_modules' -o -path '*/.cache' -o -path '*/.git' \) -prune -o -type f \
    \( -iname '*.csv' -o -iname '*.vcf' -o -iname '*.env' -o -iname '*.pem' -o -iname '*.key' -o -iname '*.ovpn' \
       -o -iname '*recovery*' -o -iname '*secret*' -o -iname '*password*' \) -print
  ```
For CSV files, peek at the header line only to classify them.

## 2. Decide per file
Move into encrypted storage · put into the password manager · or delete. Ask the user each time.

## 3. Secure deletion — read this before "shredding"
- On **SSDs** and **copy-on-write filesystems** (btrfs, ZFS, APFS) overwriting a file usually writes
  **new** blocks; the old data stays until the drive's TRIM erases it.
- So: delete → empty Trash/Recycle Bin → run TRIM:
  - Windows: `Optimize-Volume -DriveLetter C -ReTrim -Verbose`
  - Linux: `sudo fstrim -v /home` (or `/`)
- Check snapshots/backups (Windows restore points / File History, Linux snapper/timeshift) that may still hold copies.
- Moving a file into an encrypted container = copy + delete → TRIM afterwards too.
- `cipher /w`, `sdelete`, `shred` are reliable mainly on spinning disks.

## Concepts to study
Full-disk vs container encryption, copy-on-write, TRIM, why "deleted" ≠ "gone".
