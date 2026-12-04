# Phase 4 — Home network & router

## 1. Inventory from inside (read-only)
- Gateway & own address: Windows `ipconfig /all` · Linux `ip -br addr; ip route`
- Live devices: `nmap -sn 192.168.X.0/24` (replace with the real subnet)
- Open ports per device: `nmap -sT -Pn --top-ports 1000 <ip>`; router deeper: `--top-ports 2000 -sV`
- Identify devices: MAC vendor (first 3 bytes), hostnames in the router's device list, ask the user.
  Unknown device → unplug candidates one at a time while pinging its IP.
- UPnP/SSDP announcements: router offering `WANIPConnection`/`WANIPv6FirewallControl` = UPnP active.

## 2. Router settings (user sends screenshots; read them, don't ask for the admin password)
| Setting | Good state |
|---|---|
| Admin password | changed from the sticker, long, in the password manager |
| Firmware | current (ISP routers usually auto-update) |
| Remote management from Internet | off |
| **Port forwarding / DMZ** | none, or each one justified (prefer a tunnel: Tailscale, Cloudflare Tunnel) |
| **UPnP IGD** | off |
| **Firewall — IPv6 inbound** | blocked. With IPv6 there is no NAT: every device has a public address and only the firewall protects it |
| Wi-Fi | WPA3 or WPA2/WPA3; WPA2 only with a long random password |
| **WPS** | off (PIN attacks) |
| Guest network | on, for guests and smart devices, if it can stay on permanently |
| DNS | a trusted resolver (e.g. Quad9) |

## 3. Verify from outside — essential
From inside you can't see what the Internet sees (NAT hairpin). Use another network (phone hotspot on mobile data):
1. **Control test first:** `nmap -Pn -p 22,80 scanme.nmap.org` must show open ports → the network doesn't block scans.
2. Then: `nmap -sT -Pn --top-ports 1000 <public IPv4 of home>` → ideally all **filtered**.
3. IPv6: repeat against the devices' global IPv6 addresses from an IPv6-capable network.

## 4. ISP-managed router (TR-069 / port 7547)
The ISP can manage the router remotely (updates, support). From the Internet port 7547 should be filtered.
If you don't want the ISP to see your LAN: put **your own router behind** the ISP box.

More router checks: [RouterSecurity.org](https://routersecurity.org) checklist.

## Concepts to study
NAT, port forwarding, UPnP, stateful firewall, IPv6 without NAT, WPA2 vs WPA3, WPS PIN attack,
nmap port states (open/closed/filtered), TR-069 & Mirai (2016).
