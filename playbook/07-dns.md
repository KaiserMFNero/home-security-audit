# Phase 6 — Encrypted DNS

Plain DNS lets anyone in the path (router, ISP, hotspot) **see** which sites you visit and **manipulate** answers.

## Windows
- **Windows 11:** Settings → Network → (adapter) → DNS server assignment → Edit → Manual →
  `9.9.9.9` / `149.112.112.112` → "Encrypted only (DNS over HTTPS)". Check: `Get-DnsClientDohServerAddress`.
- **Windows 10:** no system-wide DoH in the settings UI. Use the **browser's** secure DNS
  (Chrome/Edge/Brave/Firefox → Settings → Security → "Use secure DNS" → Quad9), and set the router's DNS to Quad9.

## Linux (systemd-resolved)
`/etc/systemd/resolved.conf.d/dns-over-tls.conf`:
```ini
[Resolve]
DNS=9.9.9.9#dns.quad9.net 149.112.112.112#dns.quad9.net 2620:fe::fe#dns.quad9.net 2620:fe::9#dns.quad9.net
DNSOverTLS=yes
Domains=~.
```
`/etc/resolv.conf` → symlink to `/run/systemd/resolve/stub-resolv.conf`; restart `systemd-resolved`.
Optional: NetworkManager connections `ipv4.ignore-auto-dns yes` / `ipv6.ignore-auto-dns yes`.
Verify: `resolvectl query example.org` → "encrypted transport: yes"; `ss -tn '( dport = :853 )'`.

**Side effect:** hotel/airport captive portals may break with strict mode — temporarily relax it to log in.

## Concepts to study
DoT (853) vs DoH (443), strict vs opportunistic, captive portals.
