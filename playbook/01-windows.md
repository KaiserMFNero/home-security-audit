# Phase 1 — Windows PC

Run in **PowerShell as Administrator** unless noted. Read-only checks first; record results in the journal.

## 0. Windows 10? Start here — this is the biggest risk
Check: `Get-ComputerInfo -Property OsName,OsVersion,OsBuildNumber` (or run `winver`).

- **Windows 10 reached end of support on 14 Oct 2025.** The consumer **Extended Security Updates (ESU)**
  programme covered security updates only until **13 Oct 2026**. After that, a Windows 10 PC gets
  **no more security fixes**: every new Windows vulnerability stays open forever. Risk: **High**,
  higher than any single setting in this playbook.
- Verify the actual state: Settings → Update & Security → Windows Update (ESU enrolment / "no longer supported" notices)
  and the date of the latest security update (`Get-HotFix | Sort InstalledOn -Desc | Select -First 3`).

Options, best first:
1. **Upgrade to Windows 11** (free on compatible hardware). Check with Microsoft's *PC Health Check*:
   needs TPM 2.0, Secure Boot, a supported CPU. Back up first.
2. **Switch to Linux** (e.g. Linux Mint, Fedora) if the hardware isn't Windows 11-compatible and the
   needed apps run there (or in a browser). Then follow `02-linux.md`.
3. **If neither is possible yet** (temporary!): keep browsers and apps updated (`winget upgrade --all`),
   standard (non-admin) daily account, Defender on with tamper protection, firewall inbound block,
   no RDP/SMB exposure, no port forwarding to this PC, and plan the migration with a date.

Windows 10 also has **no system-wide DNS-over-HTTPS** in the settings (see `07-dns.md` for the browser workaround).

## 1. Disk encryption & boot
| Check | Command | Good state |
|---|---|---|
| BitLocker | `Get-BitLockerVolume \| Select MountPoint,VolumeStatus,ProtectionStatus,EncryptionMethod` | OS drive `FullyEncrypted`, protection `On` |
| Recovery key location | `(Get-BitLockerVolume -MountPoint C:).KeyProtector` | user knows where the recovery key is (Microsoft account = Microsoft holds it; or printed/offline) |
| Secure Boot / TPM | `Confirm-SecureBootUEFI` · `Get-Tpm` | `True` · TPM present & ready |
| Windows edition | `(Get-CimInstance Win32_OperatingSystem).Caption` | Home has only "Device encryption"; Pro has full BitLocker |

No BitLocker possible? → encrypted container for sensitive files (VeraCrypt / Cryptomator), see phase 3.

## 2. Updates
- `Get-HotFix | Sort InstalledOn -Desc | Select -First 5` → recent updates?
- `winget upgrade` → outdated apps (browsers, PDF readers, 7-Zip, VPN clients matter most).
- Unsupported Windows version (e.g. Windows 10 after end of support) = **High** risk.

## 3. Accounts & privileges
- `Get-LocalGroupMember Administrators` → daily account ideally **not** admin (use a separate admin account).
- UAC: `Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System | Select EnableLUA,ConsentPromptBehaviorAdmin` → `EnableLUA=1`; prompt level not 0.
- Windows Hello / PIN set; screen lock on idle.

## 4. Microsoft Defender
- `Get-MpComputerStatus | Select AMRunningMode,RealTimeProtectionEnabled,IsTamperProtected,AntivirusSignatureLastUpdated`
  → real-time on, tamper protection on, signatures recent.
- Ransomware protection: `Get-MpPreference | Select EnableControlledFolderAccess` (1 = on; may need app allow-listing).
- SmartScreen on (Windows Security → App & browser control).

## 5. Firewall & network profile
- `Get-NetFirewallProfile | Select Name,Enabled,DefaultInboundAction` → all `Enabled=True`, inbound `Block`.
- `Get-NetConnectionProfile` → untrusted networks must be **Public**, not Private.
- Listening services:
  ```powershell
  Get-NetTCPConnection -State Listen | Select LocalAddress,LocalPort,@{n='Process';e={(Get-Process -Id $_.OwningProcess).Name}} | Sort LocalPort
  ```
  Anything on `0.0.0.0`/`::` you don't recognise → investigate.

## 6. Legacy / risky protocols (important on Windows)
| Check | Command | Fix |
|---|---|---|
| SMBv1 | `Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol` | `Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol` |
| LLMNR | `Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient' -Name EnableMulticast -EA 0` | set `EnableMulticast=0` (DWORD) |
| NetBIOS over TCP/IP | `Get-CimInstance Win32_NetworkAdapterConfiguration -Filter IPEnabled=true \| Select Description,TcpipNetbiosOptions` | `2` = disabled (adapter → IPv4 → Advanced → WINS) |
| Remote Desktop | `(Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server').fDenyTSConnections` | `1` (off) unless needed |

LLMNR/NetBIOS let anyone on the LAN trick Windows into sending password hashes (tool: Responder) — turn them off.

## 7. Startup & persistence (quick look)
- `Get-CimInstance Win32_StartupCommand | Select Name,Command,Location`
- Task Scheduler: non-Microsoft tasks you don't recognise.
- Browser extensions: remove unknown/unused ones.
- PowerShell history can hold passwords and tokens:
  `Select-String -Path (Get-PSReadLineOption).HistorySavePath -Pattern 'password|token|secret|apikey' | Measure-Object`
  — report the count, show matches masked, remove the lines after backing the file up into the encrypted container.
- Software from unofficial sources (cracks, game repacks, tools from random repos): scan with Defender
  (`Start-MpScan -ScanType CustomScan -ScanPath DIR`) without running anything, then re-check startup items and tasks.
  See also `02-linux.md` §7b for the general checklist.

## 8. SSH keys (if used)
- Built-in OpenSSH: keys in `$HOME\.ssh`. Add a passphrase: `ssh-keygen -p -f $HOME\.ssh\id_ed25519`.

## 9. Optional: full baseline audit with HardeningKitty (audit mode only)
[HardeningKitty](https://github.com/scipag/HardeningKitty) checks hundreds of settings against
Microsoft/CIS-style baselines. Use it to **find** gaps, then review them one by one — don't apply in bulk.
```powershell
# download the latest release ZIP from the official GitHub repo, extract, then in an elevated PowerShell:
Set-ExecutionPolicy -Scope Process Bypass
Import-Module .\HardeningKitty.psm1
Invoke-HardeningKitty -Mode Audit -Log -Report
```
- The report (CSV) and log describe this machine in detail → keep them in the **private journal**, never in this repo.
- Claude: summarise only findings with severity *Medium/High*, map each to the threat model, and propose
  fixes individually. Do **not** use `-Mode HailMary` (applies everything at once).

## Concepts to study
BitLocker & TPM, Secure Boot, least privilege & UAC, LLMNR/NBT-NS poisoning, SMBv1 (WannaCry),
firewall profiles, Controlled Folder Access.
