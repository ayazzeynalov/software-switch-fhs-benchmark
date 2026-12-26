# Novelty-kill: "One Forged Frame: Host Identity Hijacking & Duplicate Detection in EVPN-VXLAN"
Date 2026-12-25. Verdict: core idea is **largely pre-empted**. Conceptually by APNIC blog (Oct 2026); empirically on FRR by routopsy `--evpn-hijack` (merged 22 Dec 2026), incl. sticky/DAD-freeze DoS. Residual gap = cross-implementation (FRR/SR Linux/cEOS) default-vs-hardened *measurement* + the data-plane forged-frame trigger (vs routopsy's rogue-BGP-peer).

## KILLER FINDS
### 1. routopsy (SensePost) `--evpn-hijack` — PR #67, merged 2026-12-22 (3 days ago). TOOL, not paper.
- https://github.com/sensepost/routopsy/pull/67 (also #65 lab, #66 recon). Author: tkempheks. FULL READ (PR bodies + diffs + WALKTHROUGH.md).
- Attack: peers fabric BGP EVPN (RR or accepting leaf, TCP/179), originates **Type-2 MAC/IP route** claiming victim MAC behind attacker VTEP, with VNI auto-RT (RT:65000:10100), ET:8 encap community, and **MAC-mobility seq that out-ranks genuine**. Every VTEP re-installs victim-MAC->attacker; fabric-wide unicast redirect. Clean revert on withdraw.
- **`--evpn-sticky` sets static bit -> trips duplicate-address detection -> FREEZES victim MAC fabric-wide** = exactly the proposal's "can DAD be abused to cut victim off" (DoS, no clean revert).
- **Live-validated on real FRR 10.7 in containerlab.** Table: baseline VTEP 10.0.0.2 seq0 -> during hijack VTEP 10.0.0.66 Remote Seq 10 -> after withdraw clean revert. 338 unit tests, NLRI byte-identical to FRR 10.7.
- THREAT MODEL = rogue BGP/VTEP peer ("unauthenticated-adjacency premise", spine `bgp listen range`). NOT a tenant host emitting a frame.
- LIMITS vs proposal: FRR only; no SR Linux / cEOS; no default-vs-hardened matrix; no detection-rate measurement; offensive tool w/ walkthrough (+planned wiki), not a study/paper.

### 2. APNIC blog "The EVPN trust challenge: How to detect and contain internal MAC hijacks"
- https://blog.apnic.net/2026/10/28/... Author **Sabina Anja (Chief Technologist, Broadcom)**, 2026-10-28. FULL READ. **Purely conceptual, NO experiment.** (independent of routopsy author.)
- Describes EXACTLY proposal's model (option a): compromised host forges victim MAC as src -> local leaf treats as locally learned -> re-advertises Type-2 with seq+1 -> fabric redirects to attacker leaf.
- Also: GARP / unsolicited NA to claim victim IP; notes this makes **no extra MAC moves so mobility & duplicate-MAC detection are NOT triggered**; ARP/ND suppression answers from poisoned binding; sticky routes not overridden; stay below 5-moves/180s threshold to evade; per-PE counters hide multi-leaf.
- Named impls: Juniper & Nokia SR OS duplicate-MAC handling contrasted. NOT FRR/Arista/SR Linux.
- Mitigation/detection proposed: BMP streaming of RR updates (watch seq jumps/sticky/tie-break flap), cross-check Type-2 vs DHCP-snoop/802.1X/IPAM, SIEM syslogs, access-edge (port MAC limits, DHCP snoop, ARP/ND inspection, 802.1X, sticky MAC).
- => The proposal's entire CONCEPT (incl. all variants + DAD-evasion + detection framing) is already published here. Proposal explicitly builds from it (it is in the "already known" list).

### 3. Shu-Hao Tung (Trend Micro, "123ojp"), "From Spoofing to Tunneling" — BH USA 2025 + DEF CON 33. DATA-PLANE predecessor.
- InfoconDB/DEF CON media (video+slides+transcript exist). APNIC also ran a version 2026-01-16.
- Linux VXLAN learning-mode **FDB poisoning** via spoofed packet (broadcast inner src MAC); GRE/VXLAN/SIT stateless tunnel injection for initial access/evasion; tested RouterOS/MikroTik; PoC DoS (UDP flood, TCP SYN, ARP spoof). 
- EVPN **control plane explicitly left as future work** (per routopsy author's framing). Confirms the control-plane half is the delta that routopsy then filled.

## DATA-PLANE / PRE-EVPN STUDIES (distant: attack the VXLAN data plane, not EVPN control plane)
- OS3/UvA 2013-14, Guido Pineda Reyes, "Security assessment on a VXLAN-based network." FULL READ. Classic VLAN attacks (MAC flood, double-tag 802.1Q, ARP spoof, UDP flood) on flood-and-learn multicast VXLAN. Pre-EVPN. No Type-2/mobility.
- KTH 2023 (bachelor), Erik Ekblad & Markus Rehnberg, "Analysis of the security of a VXLAN network" (TRITA-CBH-GRU-2023:030, DiVA diva2:1742506). FULL READ. GNS3, NXOS-9000v **BGP-EVPN+OSPF fabric**, but attacks limited to **DoS/L2** (ARP spoof, Ping of Death, MAC flood, UDP flood, TTL expiry, ICMP unreachable) + theoretical mitigations. NO control-plane MAC-mobility hijack.
- Troopers 2019, Henrik Lund Kramshøj, "Welcome to VXLAN Security or Injection." FULL READ (slides). Data-plane: spoofed VXLAN packets across Internet, PoC injection. NOT EVPN control plane (EVPN only a passing Cisco-doc ref; closing Q about "internal BGP/internal hosts").
- OS3/UvA Docker-security 2017 report cites Pineda Reyes; tested L2 attacks on VXLAN Docker Swarm overlay (inject possible; bidirectional harder). (secondary)

## MONITORING / DETECTION & FUNCTIONALITY (adjacent, no attack)
- OS3/UvA 2019-20, Davide Pucci & Giacomo Casoni, "Monitoring an EVPN-VxLAN fabric with BGP Monitoring Protocol." FULL READ. FRR 7.2 + Cumulus 4.1.1; patched FRR to add L2VPN/EVPN BMP (merged upstream PRs #6582/#6590); custom Python/ElasticSearch collector; use cases incl. **MAC flapping, MAC Mobility counter inconsistencies, VM-move history**. Detection/visibility, NO attack. (Directly supports proposal's "which are detected" detection side.)
- OS3/UvA 2013-14, Stefan Plug & Lutz Engels, "Using EVPN to minimize ARP traffic in an IXP environment." FULL READ. Alcatel-Lucent SROS vRR early EVPN; ARP-proxy functionality; notably crafted their own MP-BGP update to inject MAC/IP. Functionality not security.
- OS3/UvA 2019-20, Davide Pucci, "Using BGP Flow-Spec for distributed micro-segmentation." Listing only. Defense/segmentation.
- Hugo Borges, MSc IST Lisboa, "EVPN in Datacenter Networking." Snippet. containerlab + SR Linux + SR-OS; functionality/multi-tenancy, not security.
- ipSpace.net 2020 "EVPN Auto-RD and Duplicate MAC Addresses." Snippet. Duplicate-MAC mechanics.
- IETF draft-saum-bess-dampening-backoff. Snippet. Proposes freezing contentious MAC + alarm (defense, draft).
- Cisco WP "Securing Network Infrastructure in VXLAN BGP EVPN Data Centers." Snippet only (page = JS shell; via search). Mitigation guidance: spoofed MAC/IP w/o DB match dropped; RTBH; storm control; MAC-move dampening. Not an attack study.

## CROSS-VENDOR DUPLICATE-DETECTION NUANCE (feeds residual gap; from vendor docs via search)
- Nokia SR Linux & NVIDIA Cumulus: duplicate detection does **NOT** trigger for a MAC moving from one VTEP to another remote VTEP (only within MAC-VRF subinterfaces) — i.e. the hijack case may go undetected. Cumulus DAD default on (5 moves/180s).
- Arista EOS: IP duplicate detection flags host rapidly moving between MACs; MAC-move handled as MAC-mobility not IP-mobility; default-on unclear.
- Juniper 23.2R1: enhanced dup-MAC detect, configurable block/shutdown, clear-cmd.
=> These per-vendor differences are documented but NOT empirically measured under attack = the proposal's opening.

## ACADEMIC INDEX SWEEP (negative)
- OpenAlex works full-text (`search=`) 4 queries: only surveys/design (VXLAN-EVPN overviews, resilient segmentation, microsegmentation, "Mobility-Multihoming Duality" theory). No attack study.
- Semantic Scholar graph: closest = ARP-spoofing papers, a loop-prevention patent ("EVPN LOOP PREVENTION BASED ON TRUSTED MAC"). No match. (2 of ~6 queries 429'd.)
- Crossref: config books (Cisco VXLAN BGP EVPN), design/integration papers; nothing on the attack. (1 query 429'd.)
- arXiv: nothing relevant.
- DBLP: HTTP 202, no results returned (effectively unreachable — matches prior failure).

## INDEXES NOT DIRECTLY REACHED
IEEE Xplore, ACM DL, Springer, ScienceDirect, MDPI (no direct API; proxied via OpenAlex/Crossref/SS), DBLP (202/failed), CORE, Google Scholar; thesis repos NTNU Open / TU Delft / CTU Prague / Brno BUT / Masaryk / TalTech (relied on OA/SS/Crossref); DEF CON 33 full transcript & BH slides (snippets only); full Cisco WP text (JS shell).
