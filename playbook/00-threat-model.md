# Phase 0 — Threat model & ground rules

Before changing anything, agree on **what you protect and from whom**. Every later decision follows from this.

## Questions to answer (write the answers in the journal)
1. **Devices in scope:** which PC(s), phone(s), router, smart devices?
2. **What is valuable?** Accounts (email, bank, password manager), documents (IDs, contracts, CVs, tax),
   work/project data, the network itself.
3. **Who could attack, realistically?**
   - someone who **steals the laptop** (on or off)
   - someone **on the same Wi-Fi/LAN** (guest, neighbour who got the password, a compromised IoT device)
   - **the Internet** (bots scanning for open ports, phishing)
   - **providers** (ISP-managed router, cloud services) — usually: trust but limit what they see
4. **Constraints:** what must keep working (work VPN, games, a home server, smart appliances)?
5. **Decisions already taken** (e.g. "no full-disk encryption") — record them with the reason.

## Ground rules
- Only own devices/network. Read-only first. One change at a time, with a backup.
- Each finding: current state → risk → proposed fix → user decision.

## Concepts to study
- Attack surface; threat actors; **risk ≈ likelihood × impact × exposure**
  (a "High" local CVE can matter less than one open port to the Internet).
