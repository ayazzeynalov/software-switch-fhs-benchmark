# RQ1 Coverage Matrix — First-Hop Security (FHS) on software switches
Compiled 2026-12-25 from documentation. Historical survey: product claims and sources
were not independently reverified during the 27 December documentation review. Backend
similarity alone does not establish identical behaviour across product configurations. "UNKNOWN" = official docs consulted did not state; not guessed.
Legend per cell: control status / default / knob / doc.

## Column key (controls)
C1 IPv6 RA Guard | C2 DHCPv6 Guard/snooping | C3 IPv6 ND/RA inspection | C4 IPv6 Source Guard |
C5 IPv4 DHCP snooping | C6 Dynamic ARP Inspection (DAI) | C7 IP Source Guard | C8 port/MAC security

Across ALL rows: every FHS control that exists is DISABLED/opt-in by DEFAULT (none ON by default).

---

## (a) Linux bridge + nftables  — NO turnkey FHS; built by hand via nft(bridge)/ebtables/arptables
- No native FHS feature set. Forwarding default = pass all L2.
- Native per-port knobs (iproute2 `bridge link set`, kernel bridge): `isolated {on|off}` (port isolation), `locked {on|off}` + `mab {on|off}` (MAC locking / 802.1X MAC-Auth-Bypass, kernel >=6.2/6.4), `learning`, `flood`/`mcast_flood`, `neigh_suppress` (ARP/ND proxy suppression — not a guard). No RA-guard flag in bridge.
- C1 RA Guard: NO native — scriptable via nft/ebtables drop of ICMPv6 type 134 on untrusted ports.
- C2 DHCPv6 guard / C3 ND inspection / C4 IPv6 SG / C5 DHCP snooping / C6 DAI / C7 IP SG: NO native — all must be hand-built in nft/ebtables (no DHCP-learned binding table).
- C8 port/MAC security: YES (native) — `isolated`, `locked`+`mab`. Default off.
- Docs: man bridge(8) (iproute2); nft(8)/nftables wiki (bridge family); kernel.org bridge docs.
- NOTE: nftables/ebtables is the filtering backend; applicability to another NOS requires checking its actual rules and configuration.

## (b) Open vSwitch — OpenFlow flow ACLs only; NO native FHS
- No turnkey RA guard/DHCP snooping/DAI/source guard/port-security feature. Anti-spoofing must be expressed as OpenFlow flows (match in_port+dl_src+(arp/nw)_src, drop else) — the pattern OpenStack Neutron uses.
- C1–C7: NO native (build via OpenFlow rules). ARP payload MAC historically limited to match → see OVS discuss.
- C8 port/MAC security: NO native turnkey; achievable via OpenFlow dl_src match.
- Docs: docs.openvswitch.org (ovs-fields(7), ovs-ofctl(8)); ovs-discuss anti-spoof thread.

## (c) VyOS — nftables-based bridge firewall; NO named FHS features
- `set firewall bridge {prerouting|input|forward|output} filter rule <n> ...` match: source/destination address + mask, source/destination `mac-address` + mask, `ethernet-type {802.1q|802.1ad|arp|ipv4|ipv6}`, `vlan id/ethernet-type`. General firewall only.
- No `dhcp-snoop`, `arp-inspection`, `ra-guard`, `ip source guard` named feature in docs.
- C1 RA Guard: NO native (can drop ICMPv6 RA by hand). C2/C3/C4/C5/C6/C7: NO native.
- C8 port/MAC security: Partial — MAC match in bridge firewall (not stateful port-security).
- Docs: docs.vyos.io/en/latest/configuration/firewall/bridge.html (rolling/current).
- NOTE: a related backend motivates further testing, but does not establish equivalent rule behaviour.

## (d) Incus — security.* NIC options; nftables on native Linux bridge
- Bridged NIC options (all default FALSE, not required):
  - `security.mac_filtering` — anti MAC spoof.
  - `security.ipv4_filtering` — anti IPv4 spoof (enables mac_filtering).
  - `security.ipv6_filtering` — anti IPv6 spoof (enables mac_filtering); ALSO blocks IPv6 RA from the instance.
  - `security.port_isolation` — port isolation.
- Default config (no options set): instance CAN MAC/IP-spoof AND can send RAs that modify host routing (incusbr0 accept_ra=2). Protections OFF by default.
- IP binding = DHCP-allocated or static ipvX.address; if filtering on + no address => all IP traffic for that family blocked. When IP filtering on, non-ARP/IPv4/IPv6 frames dropped (blocks QinQ 802.1ad bypass).
- C1 RA Guard: PARTIAL — `security.ipv6_filtering` blocks RA *from the instance* (host-ward). C4 IPv6 SG / C7 IP SG: effectively provided as source-IP anti-spoof via mac+ip_filtering (binding is DHCP/static, not a snooping DB). C2 DHCPv6 guard / C3 ND inspection / C5 DHCP snooping / C6 DAI as NAMED features: UNKNOWN/not provided.
- C8 port/MAC security: YES — security.mac_filtering + security.port_isolation.
- Implemented via nftables; requires native Linux bridge.
- Docs: linuxcontainers.org/incus/docs/main/reference/devices_nic/ ; .../explanation/security/
- NOTE: applicability depends on the generated rules, hooks, ordering and version; not tested here. (The existing notes cite CVE-2025-52890; verify the source before submission.)

## (e) libvirt nwfilter — ebtables + iptables/ip6tables; static MAC/IP binding (not DHCP-learned)
- Opt-in: must `<filterref filter='...'/>` in the domain <interface> XML. Not on by default.
- clean-traffic = composite: no-mac-spoofing + no-ip-spoofing + allow-incoming-ipv4 + no-arp-spoofing + no-other-l2-traffic + qemu-announce-self-rarp. IPv4-focused.
- Building blocks: no-mac-spoofing; no-ip-spoofing (IPv4); no-ipv6-spoofing (IPv6, NOT in default clean-traffic); no-arp-spoofing (allows only ARP req/reply w/ VM MAC+IP); allow-dhcp / allow-dhcpv6.
- C1 RA Guard / C2 DHCPv6 guard / C3 ND inspection: NO named feature (could craft custom ICMPv6 filter). C4 IPv6 SG: via no-ipv6-spoofing (manual add). C5 DHCP snooping / C6 DAI: NO (binding is static MAC/IP, not DHCP-learned). C7 IP SG: equivalent via no-ip-spoofing (static). C8 port/MAC security: YES via no-mac-spoofing.
- Caveat: VLAN (802.1Q) frames can't be matched by arp/rarp/ipv4/ipv6 protocol IDs → clean-traffic doesn't cover VLAN-tagged traffic.
- Enforcement: ebtables (MAC/ARP/VLAN) + iptables (IPv4) + ip6tables (IPv6). Docs: libvirt.org/formatnwfilter.html.

## (f) NVIDIA Cumulus Linux — ASIC/switchd; NVUE knobs
- C5 IPv4 DHCP snooping: YES. `nv set bridge domain <d> dhcp-snoop vlan <v>` + `... trust <if>`. Since 5.11.0. Trusted-only offers; builds IP-MAC bind table; no Option-82; single-bridge-mode only. Default: disabled.
- C2 IPv6 DHCP snooping: YES. `nv set bridge domain <d> dhcp-snoop6 vlan <v>` (+trust). Since 5.11.0. Default disabled. (This is DHCPv6 snooping, not a device-role "guard".)
- C6 DAI: YES. `nv set bridge domain <d> arp-inspection vlan <v> state enabled` (+ interface trust, + static-binding ip/mac/port). Since 5.18.0. IPv4 ARP only, untrusted ports, REQUIRES dhcp-snoop first. Default disabled.
- C8 port/MAC security: YES. `nv set interface <i> port-security mac-limit` (default 32, range 1-512), `static-mac` (since 5.7.0), sticky-MAC (aging default 1800s), violation default `restrict` (or shutdown).
- C1 RA Guard / C3 ND inspection / C4 IPv6 SG / C7 IP SG: UNKNOWN (no dedicated Cumulus doc page found).
- Enforcement: hardware/ASIC via switchd (+ dhcpsnoop daemon); ACLs historically compiled from iptables/ebtables (cl-acltool/netfilter). So a pure-software test only partially generalises (HW datapath).
- Docs: docs.nvidia.com/.../cumulus-linux-516/.../DHCP/DHCP-Snooping/ ; NVUE reference Bridge (arp-inspection, dhcp-snoop); Port-Security.

## (g) SONiC (community sonic-net) — mostly ABSENT upstream; vendor distros add features
- Upstream sonic-net/SONiC/doc has: DHCPv4_relay, DHCPv6_relay, dhcp_relay, arp/Proxy_Arp, Dhcp_Mitigation (DHCP DoS/starvation RATE-LIMIT HLD, xFlow Research, 2024), port-illegal-packets (L3 drop counters). NO dhcp_snooping / arp_inspection / ip_source_guard / ra_guard HLD.
- C1/C2/C3/C4/C5/C6/C7 in COMMUNITY SONiC: UNKNOWN/absent in upstream design docs (only DHCP relay + DHCP-DoS mitigation).
- Vendor distros: Dell Enterprise SONiC documents DHCP snooping IPv4 + IPv6 (`ipv6 dhcp snooping`) (KB 000218723); Broadcom/Enterprise SONiC add DAI/IPSG (verify per distro). 
- C8 port/MAC security: UNKNOWN in upstream docs.
- Docs: github.com/sonic-net/SONiC/tree/master/doc ; Dell SONiC KB 000218723.

## (h) Arista EOS — commands documented in EOS User Manual (site behind bot-challenge; cites via manual URLs)
- C5 IPv4 DHCP snooping: YES. `ip dhcp snooping` (global) + per-VLAN. Default: disabled on all VLANs.
- C2 IPv6 DHCP snooping: YES. `ipv6 dhcp snooping` (global + per-VLAN). (snooping, not device-role guard)
- C6 DAI: YES. `ip arp inspection vlan <v>` (+ `ip arp inspection trust|limit|logging`). Default: disabled on all VLANs.
- C7 IP Source Guard: YES. `ip verify source` (L2 ports); static `ip source binding <ip> <mac> vlan <v> interface <x>`.
- C8 port/MAC security: YES — MAC security / "IP Address Locking" (eos-ip-address-locking); MAC limiting.
- C1 RA Guard: UNKNOWN as a host-port guard — docs show only `ipv6 nd ra disabled` (suppresses RA *transmission*), not a Cisco-style RA guard. C3 ND inspection / C4 IPv6 SG: UNKNOWN.
- Docs: arista.com/en/um-eos/eos-configuring-dhcp ; .../eos-ipv4 ; .../eos-ip-address-locking.

## (i) Cisco NX-OS (Nexus 9000, reference HW baseline) — full FHS suite, all opt-in
- Prereq: `feature dhcp`; FHS on intf/VLAN needs `hardware access-list tcam region ing-redirect`.
- C1 RA Guard: YES. `ipv6 nd raguard policy <p>` (device-role host|router|monitor|switch; hop-limit; managed/other-config-flag; router-preference; trusted-port) + intf `ipv6 nd raguard attach-policy`. Default: not attached.
- C2 DHCPv6 Guard: YES. `ipv6 dhcp guard policy <p>` (device-role client|server; preference min/max; trusted-port) + `attach-policy`. Default: not attached.
- C3 IPv6 ND/RA inspection (Snooping): YES. `ipv6 snooping policy <p>` security-level {glean|inspect|guard} (guard drops rogue RA/ND/DHCP), protocol {dhcp|ndp}, trusted-port + `attach-policy`. Default role=node.
- C4 IPv6 Source Guard: via IP Source Guard chapter / IPv6 snooping binding (separate chapter). Present.
- C5 IPv4 DHCP snooping: YES. `ip dhcp snooping` (global + per-VLAN). Default disabled.
- C6 DAI: YES. `ip arp inspection vlan <v>` — requires DHCP snooping binding DB. Default disabled.
- C7 IP Source Guard: YES. `ip verify source dhcp-snooping-vlan` / `ip source binding` (separate chapter). Default disabled.
- C8 port/MAC security: YES. `switchport port-security`.
- Docs: Cisco Nexus 9000 NX-OS Security Config Guide 10.4(x) — chapters: Configuring IPv6 First Hop Security; Configuring Dynamic ARP Inspection; Configuring IP Source Guard; Configuring DHCP. Disabling `feature dhcp` removes DAI + IPSG config (Nexus 7000 8.x note).

---

## TASK 2 — verified citations (see final report). Key correction:
- Bull & Matthews DOI in prompt (10.1504/IJCNDS.2016.080115) is WRONG; correct = 10.1504/IJCNDS.2016.080113 (Crossref-confirmed; 404 at doi.org/Crossref for ...080115).
