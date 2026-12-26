# a6 - RIVALS to the EVPN topic (2026-12-25). Web/source reading only, NOTHING was run in a lab.
Access levels: FULL = primary text read (key sections if marked *), ABS = abstract only, SNIP = search snippet only, CODE = current upstream source read.
Raw files: /private/tmp/claude-501/s/954156288881/scratchpad/dl_a6/

## 0. FACT-CHECKS
1. Czyz, Luckie, Allman, Bailey, NDSS 2016 (FULL*). https://www.ndss-symposium.org/wp-content/uploads/2017/09/dont-forget-lock-back-door-characterization-ipv6-network-security-policy.pdf
   520,000 dual-stack servers, 25,000 dual-stack routers: exact. 2015 probe data, hosts found through DNS names.
   "A given IPv6 port is nearly always more open". Exceptions: 7 of 11 server apps more open on v6 (MySQL far less); router HTTP/HTTPS/DNS slightly less open on v6. => CONFIRMED, "more open" is not universal.
2. kube-network-policies #246 (FULL incl. 10 comments). https://github.com/kubernetes-sigs/kube-network-policies/issues/246
   Calico: maintainer confirms no re-evaluation of existing connections. OVN-K: relayed as confirmed. Cilium: relayed after an offline chat, hedged "it seems". => CONFIRMED for Calico; IMPRECISE for Cilium/OVN-K (second-hand, no test in the thread).
   K8s docs: "implementation defined". Closed 2025-10-29; strict mode PR #268.
3. nf_conntrack-sysctl.rst: nf_conntrack_tcp_timeout_established default 432000 (5 days). kube-proxy --conntrack-tcp-timeout-established Default 24h0m0s, "0 to leave as-is". => CONFIRMED (86400 is the kube-proxy default flag value).
4. Gosha-Tejasvi/k8s-netpol-rts README + API: created 2026-11-19, last push 2026-11-21. "Results (simulation only)", CNI faults simulated by the author, live runner "Not tested against a real cluster". => CONFIRMED.
5. SSRN 6506328 (ABS via Crossref; SSRN and ResearchGate returned 403). Author on record: Shreyas S, independent researcher; SSRN snippet: posted 1 Apr 2026. Routinator vs rpki-client, 1,128 crafted ASPA OBJECTS vs aspa-profile-23; 46 findings = 30 disagreements + 16 accepted by both. RELYING PARTY software, not routers, not path verification, not OTC.

## 1. R1 classic firewalls, established flows
Closest: ProcRoute (Sagayam, SACMAT 2026, arXiv 2604.16080, FULL*) defines G1 connect-time / G2 data-path revocation, says established TCP persists; prototype only.
Zhang, Winslett, Gunter, IEEE S&P 2007 (FULL*) https://seclab.illinois.edu/wp-content/uploads/2011/03/ZhangWG07.pdf : safe deployment, stateless; "We leave a more rigorous analysis of how to apply our results to SPI for future work".
  (NB: a NOMS 2008 paper with the same title carries an IEEE "Notice of Violation"; cite only S&P 2007.)
kube-router #2262 (FULL): coarse flush + tcp_loose "in theory" lets allowed flows survive, unsure with NAT.
Vendor docs already state the answer: PAN-OS rematch ON by default since 5.0; FortiOS check-all default; Junos SRX policy-rematch opt-in (SNIP); pfSense docs: a block rule does not cut an open connection; OPNsense #3166 closed 2019, cannot map a new rule to an existing state.
Gap (hyp.): selective vs full flush under loose=1, NAT, asymmetric policy, flowtable offload, across nftables/pf/VyOS/OpenWrt. Dull-result risk HIGH.

## 2. R2 RFC 9234 / ASPA
MESSI (Singha et al., NSDI 2024, FULL*): route maps, decision, aggregation, dynamics; "We do not test route reflectors, confederations..."; no RFC 9234. 
EYWA (Mondal et al., NSDI 2026, arXiv 2312.06875, FULL*): confed, reflectors, route-maps; no RFC 9234.
Cloudflare 18 Aug 2026 (Herdes, Xygkou, Zhang, FULL) https://blog.cloudflare.com/rfc9234-bgp-role-model/ : 67 ASes set OTC; 33.1% v4 / 17% v6 AS paths lost it; GTT + Arelion stripped. Support table: BIRD, OpenBGPD, FRR, RouterOS, Junos yes; GoBGP no.
Qrator 15 Dec 2025 (FULL) https://radar.qrator.net/blog/articles/226 : malformed OTC (Extended Length bit) -> drop / rewrite / forward / session reset; vendors not named.
Ze ledger (FULL): 19 MUSTs of RFC 9234 with +/- tests, a ready test list. vitokosk8/interconnection-labs (README): 8/8 basic ASPA checks pass on BIRD 2.17.5, 3.4.0, OpenBGPD 8.8. NIST BRIO: SNIP only (test tool, no router results seen).
Gap (hyp.): no independent cross-implementation RFC 9234 conformance matrix found; most interesting part = malformed OTC + strict mode + non-unicast AFI. Dull-result risk MEDIUM-HIGH.

## 3. R3 IPv6 FHS on virtual switches
Werny, TROOPERS15 2015 slides (FULL): Hyper-V, Nexus 1000V, OVS 2.3.1; OVS RA ACL bypassed by fragments (4 Chiron cases), fixed by dropping fragments.
Eissa & Werny, ERNW WP62 2017 (FULL): Catalyst 3650, 18 cases, RA Guard and tailored ACL evaded.
Champetier 2020/2022 (FULL both posts): VLAN 0 / LLC-SNAP; OpenStack LB, LXD, Hyper-V affected; libvirt predefined rules safe; Red Hat: kernel behaves as expected. VU#855201 last revised 2025-12-15.
Hammer, RIPE Labs (FULL*): fragmented RA accepted by Arch, CentOS, Windows Server, FreeBSD(fixed); not Debian/Ubuntu/openSUSE. TUM 2019 seminar (Andre, Naab, FULL): OVS rules, "tiny IPv6 fragments not addressed yet".
Gap: 2026 re-test on nft bridge, proxmox-firewall, Incus, OVN, VyOS. Risk MEDIUM-HIGH (replication; hosts ignore fragmented ND).

## 4. R4 fail-open windows
S&P 2007 above. Moby CVE-2025-54388 / -54410 (FULL advisories): firewalld reload drops Docker rules permanently, not a window.
SomaTomita/k8s-netpol-enforcement-window (README): 270 trials, policy before pod: NO window observed; 51-116 ms after-the-fact latency. Someone else already doing K8s, and with a null.
Proxmox pve-devel RFC 1 Oct 2026 (FULL*) https://lore.proxmox.com/pve-devel/rd7tpkkxajldkl2jvitimhg6vptzqlvtvhxaaaxabjg6lif24w@pzcufj35ihue/T/ : windows at boot and shutdown; guest "up to 5 seconds" unprotected at start. Being fixed.
Gap: time-to-protection of guests across hypervisors. Risk MEDIUM (K8s HIGH).

## 5. R5a  BlastRADIUS two and a half years later (RECOMMENDED RIVAL)
Goldberg, Haller, Heninger, Milano, Shumow, Stevens, Suhl, "RADIUS/UDP Considered Harmful", USENIX Security 2024 (FULL*) https://www.usenix.org/system/files/usenixsecurity24-goldberg.pdf
 - sec 5.6: hostapd "was not vulnerable, but this does not rule out other clients"; sec 7.1: mitigation "has been implemented by all RADIUS implementations that we are aware of".
Haller RWC 2025 slides (FULL*): "Unclear client behavior for Access-Accept without EAP-Message"; PoCs "with longer timeouts than used in practice".
draft-ietf-radext-deprecating-radius-10, July 2026 (sec 4-5.2 FULL) https://www.ietf.org/archive/id/draft-ietf-radext-deprecating-radius-10.txt = ready list of MUST/SHOULD. NB default of the client flag SHOULD be false; a server that puts Message-Authenticator first protects lenient clients when there is no proxy.
DeKok, radext list 23 Sep 2024 (FULL): vendors that discard packets with M-A, or with M-A not first (Junos versions). No matrix found; InkBridge sells a verification tool; authhound/probe tests servers.
Searches for a follow-up study (about a dozen extended web searches, OpenAlex citing works = 11, arXiv API): none found.
CLIENT behaviour, response WITHOUT Message-Authenticator, non-EAP, default config - CODE READING, NOT TESTED:
 accepts: FreeBSD libradius main; strongSwan master (required only if EAP-Message present); pam_radius master (opt-in flag); pppd radius plugin master (no M-A code); accel-ppp master (only Response Authenticator, blast-protection=0 default); accel-ppp-ng/VyOS (merged 7 Oct 2026, both options default 0); krb5 libkrad master ("if present"); layeh/radius Go; pyrad 2.6.0 (enforce_ma False); tinyradius-netty 3.3.0 (issue #556, 4 Dec 2026)
 rejects: hostapd (advisory/commit); radcli >= 1.5.0 (6 Apr 2026); RouterOS >= 7.15 (docs, yes-for-request-resp)
 over-strict: radcli master also rejects by default when M-A is present but NOT the first attribute (sendserver.c, 'missing or not first'); draft-10 sec 4.6 forbids discarding on location
DOWNSTREAM: Debian ships radcli 1.2.11-1 in bullseye..sid (no response check); Debian tracker for CVE-2024-3596 lists only freeradius, bookworm "vulnerable"; Ubuntu lists libpam-radius-auth 22.04 + 24.04 "Vulnerable".
Experiment: Python responder with valid Response Authenticator, toggles: M-A absent / first / last / wrong / hidden in Proxy-State; unknown attribute; EAP final Accept without EAP-Message. 10-13 clients, 3-4 servers (FreeRADIUS 3.2.1 vs 3.2.7+, radsecproxy, hostapd), then client x server pairing matrix per distribution. No MD5 collision needed.
Objections: follow-up survey; accept != exploit; draft allows default false. Answer: pairing matrix + distro lag + EAP case left open by the authors.
Risk of dull result LOW. Concurrency risk: many per-project issues/PRs Sep-Dec 2026. Tell maintainers before submission.

## 6. R5b  Revocation of established flows in overlay/mesh VPNs
ProcRoute (above) = formal goals G1/G2. Patent "Connection revocation in overlay networks" (SNIP). Kjorveziroski et al. 2024 SPE = performance only (SNIP).
CODE/ISSUES: Tailscale main: "if !q.IsTCPSyn() return Accept" and issue #859 open since 2020; NetBird docs: ct state established,related accept; reverse-proxy docs say existing connections unaffected; PR #8393 fixed SSH only (2 Nov 2026); Nebula re-checks lazily, open PR #2132 (13 Dec 2026): flow survives if the reply direction sends first; OpenZiti #4330, fixed 2.0.9 (17 Nov 2026) for edge router tunneler; ZeroTier stateless rules, but the documented SYN-only idiom does not stop existing TCP.
Experiment: 3-4 systems, TCP/UDP x who sends first x rule narrowing / group removal / peer removal; time to last delivered packet.
Risk of dull result LOW; lab effort higher (5 control planes), moving target, adjacent K8s study by someone else.
Rejected R5 ideas: CVE-2026-139281 (conntrack IPv6 reassembly, published 30 Nov 2026) - fresh critical bug, exploit crafting, ANSSI active (PYROLYSE, RAID 2025); OSPF replay after restart (RFC 7474) - narrow window.

## 7. Side finding for the EVPN auditors
- sensepost/routopsy PR #67 merged 22 Dec 2026: Type-2 MAC hijack (--evpn-hijack), containerlab lab, validated on FRR 10.7; sticky bit trips DAD and freezes the victim MAC fabric-wide.
- Nokia SR Linux 22.6 docs: duplication detection does NOT cover MACs moving from one VTEP to another VTEP. Cumulus 4.4 (FRR) docs: same, default action = syslog only, 5 moves/180 s.
=> part of the EVPN result is predictable from vendor docs. arXiv API search "EVPN": no security measurement paper found.

## 8. RANKING
6 Jan 2027: R5a > R5b > EVPN > R2 > R3 > R4 > R1
+3-4 months: R5b > EVPN > R5a > R2 > R4 > R3 > R1
WNDSS CfP scope includes "Security of network protocols" and "Distributed identity and access management"; WIP papers allowed; firm deadline 6 Jan 2027 AoE.
