# Phase 2 — Accounts, passwords, MFA

## 1. Password manager
- One password manager (Bitwarden, Proton Pass, 1Password, KeePassXC…). Browser-saved passwords and
  Google/Microsoft password managers: **import → verify → delete there → disable "offer to save"**.
- Phone: set the password manager as the system **autofill service**.
- Export files (CSV/JSON) are **plain text**: use them only briefly, then securely delete (phase 3).

## 2. MFA — strongest to weakest
1. **FIDO2 security key / passkey** (phishing-resistant). Buy two, keep one as backup.
2. **Authenticator app (TOTP)** — e.g. Aegis, Ente Auth, 2FAS.
3. SMS — avoid when possible (SIM-swap).

Rules:
- The **password manager's own account** must not depend on itself: don't store its TOTP secret
  or recovery phrase inside it.
- **Recovery codes / recovery phrase on paper**, stored safely. Not in plain-text files on the PC.

## 3. Priority accounts
Email (it resets everything else) → password manager → Microsoft/Google/Apple account → bank → GitHub/work.
For each: unique password, MFA, recovery options checked, unknown sessions/devices/apps removed.

## Concepts to study
Zero-knowledge / end-to-end encryption, TOTP (RFC 6238), FIDO2/WebAuthn, SIM swap, account recovery as attack path.
