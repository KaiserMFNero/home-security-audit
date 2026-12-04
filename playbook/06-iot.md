# Phase 5 — IoT / smart devices

## Checks (read-only!)
- Ports open (`nmap -sT -Pn -p- <ip>`), TLS quality (`--script ssl-enum-ciphers -p 443`).
- Local APIs answering **without authentication** (read-only GETs only; never send commands).
- Firmware updates pending (device app / display).
- Known CVEs: search model + "CVE" on NVD.
- Cloud dependence: is the app still used? If not → reset Wi-Fi on the device or block its Internet in the router.

## Fixes
- Update firmware. Remove devices nobody uses.
- Separate them: guest network (if always-on) or own router/VLAN for IoT.
- No port forwarding to IoT, ever.

## Concepts to study
Segmentation, unauthenticated local APIs, vendor cloud as trust boundary, CVE/CVSS.
