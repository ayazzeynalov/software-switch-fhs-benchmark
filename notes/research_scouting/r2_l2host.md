# Round 2 — L2 / HOST / EDGE / HOST-ENFORCEMENT topics (journal target)
Date 2026-12-25. All claims traced to primary source where possible. NEVER "never studied".

## VERIFIED 2025-2026 ITEMS (pre-emption / motivation anchors)
- **CVE-2026-139281** (NVD-confirmed, pub 2026-11-30, CVSS 9.1 CRITICAL). netfilter nf_conntrack IPv6:
  find_prev_fhdr() truncates nexthdr offset to u8 -> wrap when EH chain pushes field >255.
  Two-fragment IPv6 pkt recorded by conntrack as UDP:53 while delivered to UDP:9999 => conntrack/firewall
  tuple desync. Affects conntrack reassembly incl bridge-family (nf_conntrack_bridge), OVS ct(), tc act_ct.
  8 stable kernel fix commits. => motivates Topic A/C, must pin kernel versions. Does NOT pre-empt FHS re-test.
- **CVE-2025-52890** (Incus 6.12/6.13; GHSA-p7fw-vjjm-2rwp; fixed 6.14). nftables rules generated for a bridged
  NIC with an ACL accept ARP/NDP in bridge input chain AHEAD of mac/ip filtering rules => partial bypass of
  security.mac_filtering / ipv4_filtering / ipv6_filtering => ARP spoofing / full spoof of another VM/CT on
  same bridge. Concrete 2025 instance of "software-switch L2 anti-spoof is order/impl dependent". Topic A/F/H.
- **Proxmox bug #5759** (lore.proxmox.com, RFC v2 2026-10-01). pve-firewall depends on pve-cluster->corosync->
  network-online => network up BEFORE firewall at boot (fail-open). Patch: pre-network oneshot restores dumped
  rules from /var/lib/pve/firewall; stop clearing nft rules on Stopping. Residual ~5s window until next apply
  / at guest start. NOT merged as of Oct 2026. Topic C live anchor.
- **ProcRoute** (arXiv 2604.16080v1, 17 Apr 2026, ACM SACMAT'26, A.T.Sagayam/Bloomberg; READ FULL). Process-scoped
  authorization of split-tunnel VPN routes via cgroup v2 + eBPF socket-addr hooks. Formal model: principals=app
  identities, resources=prefix+port+proto, default-deny, 6 invariants (monotone composition, non-widening updates).
  Revocation: epoch bump (immediate UDP), background TCP **sweeper** (~11 ms to kill 50 sockets; sub-15ms TCP);
  "zero transient allows across 1.2M conn attempts during policy reload" (loopback). Uses nftables cgroup-match
  ONLY as a baseline (12% slower). Explicitly: ESTABLISHED flows persist until closed; builds its OWN revocation.
  => Topic B ADJACENT, NOT pre-empting: it's a NEW enforcement system, not a measurement of deployed classic
  stateful firewalls' default established-flow behavior. Strongest work to cite+distinguish for B. Cites Avishai
  Wool firewall-config-error studies (2004/2010) — good measurement-framing lineage.
- **Side-Channel Attacks on Open vSwitch** (arXiv 2601.15632v1, 22 Jan 2026, Waterloo). OVS cache hierarchy
  covert channel / header-recovery / packet-rate side channels. Confidentiality side-channel, NOT filtering
  bypass => does NOT pre-empt A/E. Good methodological template (systematic char. of OVS internals) + context
  that OVS security is active in 2026.
- **QASM** (arXiv 2602.03354v1, Feb 2026, IIT Gandhinagar) QUIC-aware stateful middleboxes (restores NAT/rate-
  limiter/LB visibility under QUIC migration, <5% overhead). + **A QUIC(K) Way Through Your Firewall** (arXiv
  2107.05939, TU Berlin 2021): QUIC enables UDP hole-punching bypass of stateful FW. => Topic J CROWDED. AVOID.
- **k8s netpol enforcement window**: repo SomaTomita/k8s-netpol-enforcement-window (metric window=t_blocked-t_ready,
  cross-CNI); Antrea PR #8720 "enforce before pod starts"; kube-router ~0.5-40s gaps. All K8s. => Topic C's non-k8s
  host/appliance version is the open complement (prompt confirmed "k8s variant studied by others").
- **Docker 29** native nftables backend (experimental, firewall-backend in daemon.json): own tables
  `ip docker-bridges`/`ip6 docker-bridges`, **no DOCKER-USER chain**. Docker>=27 manages ip6tables by default;
  `-p 8080:80` publishes on all v4+v6 host addrs. Podman=Netavark (iptables or nftables). No systematic
  cross-runtime IPv6 published-port measurement found. Topic D novel angle = IPv6+nft-backend+cross-runtime.
- **Trends in Layer 2 Security for Enterprise LANs: A 10-Year Comparative Review** (IntechOpen ACRT, 2026,
  10.5772/acrt.20250094). LITERATURE REVIEW, explicitly "does not involve experimental testing"; 65 papers;
  qualitative 5-axis scoring; does NOT evaluate OVS/Linux bridge/nftables/VyOS; doesn't mention IPSG or RA Guard.
  => CONFIRMS software-switch experimental gap, not a pre-emption.

## CLOSEST PRIOR WORK (read in full = FT)
- **ERNW TR15 "IPv6 FHS in Virtualized Environments"** (Werny, TROOPERS 2015, slides; FT). Lab: Hyper-V vSwitch,
  Cisco Nexus1000V(ESXi), **OVS 2.3.1 on KVM/Ubuntu14.04/Linux3.13**. Tools THC-IPv6 + Chiron. Findings:
  Hyper-V has RA Guard+DHCPv6 snooping (not EH-evadable; inspects fragments). Nexus1000V: NO FHS, only port ACL.
  **OVS: NO FHS features at all — only OpenFlow flow ACL on ICMPv6 type134; EVADABLE: only first fragment checked,
  subsequent fragments forwarded uninspected; flood_router26 -D + several Chiron frag cases passed; blocking all
  frags (ip_frag=yes) stops addr config.** Summary table: OVS & N1kv lack RA Guard/DHCPv6 Guard/Snooping/Source
  Guard/Prefix/Destination Guard. Conclusion: "FHS NOT widespread in virtual switches" (2015). => THE anchor for A.
- **ERNW WP62 "RA Guard Evasion Revisited"** (2017; FT-key parts). Cisco switches, >20 EH+fragment combos;
  undetermined-transport ACL; RFC 6980 (nodes ignore RAs w/ frag header). Hardware focus. Cite for A methodology.
- **BASTION** (Nam,Lee,Seo,Porras,Yegneswaran,Shin — KAIST+SRI, USENIX ATC'20, pp81-95; FT). Security analysis of
  container nets + mitigation stack. Limits of iptables IP-based ACL => vulnerable to L2 (ARP spoof). Per-CNI:
  Docker-bridge, Calico(single MAC EE:..:EE, vgw 169.254.1.1 => L2 infeasible but no other guards),
  OVS(weak source verification, MAC-move churn), Cilium(L3, L2 mostly infeasible but still some), WeaveNet.
  BASTION adds network-visibility + traffic-visibility + direct ARP handler (R5 anti-spoof), +25.4% single-host
  perf. => Topic D/H anchor. 2020, mitigation-system not current measurement; no modern Docker-IPv6/Podman/Incus.
  Follow-ups: BEACON (arXiv 2512.00414, Dec2025, policy-gen, cites BASTION); "Preventing IP Spoofing in k8s w/eBPF"
  (ResearchGate ~2025). No direct L2-re-measurement follow-up.
- **os3.nl RP reports** (UvA SNE): 2014-2015 p45 Container Network Solutions (OVS/Linux bridge virtual switches)
  FT=partial; 2015-2016 p87 bypass 802.1X over IPv6 (Linux bridge accepts RAs by default); 2016-2017 p33 RedTeam
  ebtables/netfilter on bridges + ip6tables for bridged v6. Adjacent, none = systematic FHS-on-software-switch
  defense eval. Strong venue to mine + cite.
- **CERT/CC VU#855201** (FT). CVE-2021-27853/4/61/2 = VLAN0 + 802.2 LLC/SNAP (incl invalid length, Eth<->WiFi
  translation, 802.1ad QinQ stacking) bypass **IPv6 RA Guard, Dynamic ARP Inspection, IPv6 ND protection**.
  Affected: Arista(4), Cisco(2), Juniper(2). MikroTik/OpenWrt/Synology state products LACK these features.
  => hardware-only testing; software re-test (Linux bridge+nft, OVS, VyOS) open. Anchor for A/F.
- **OPNsense/pf established-flow behavior** (forums+commit c5b9f67): established pf states OUTLIVE rule changes by
  default; blunt fix "Reset state table"/`pfctl -F states` disconnects all; NO selective per-rule flush; "Kill
  states" advanced toggle; delete-rule needs reset, pass->block may not. Scattered, not systematically measured.
- **firewalld** (docs/forums): normal reload keeps conntrack (established survive); `--complete-reload` reloads
  nf modules => loses state/kills conns; newer default drops all-but-established during update. RHBZ 1817205
  nftables.service flush-at-start breaks firewalld (fail-open-at-start instance). Not academically measured.
- **Incus/libvirt anti-spoof**: Incus bridged NIC unfiltered by default; security.mac_filtering/ipv4/ipv6_filtering
  block spoofed ARP/NDP; per-NIC (one unfiltered VM undermines bridge). libvirt nwfilter built-ins no-arp-spoofing
  / clean-traffic; per-interface. => Topic H concrete, measurable, + CVE-2025-52890 shows impl fragility.
- OpenAlex title/abstract search: COUNT 0 for IPv6 RA guard eval, firewall policy change established, fail-open
  transient window, Docker isolation bypass, QUIC middlebox, VXLAN host filtering. => thin academic coverage
  (good for novelty) but verified via practitioner venues; do NOT claim "never studied".

## RANKING (journal): depth / evidence-novelty / feasibility(3-4wk, this student) / reprod / dull-risk
1. **A(+F,+H rows) IPv6 FHS & L2 anti-spoof coverage + fragment/EH + VLAN0/LLC-SNAP evasion on 2026 software
   switches** (Linux bridge+nftables, OVS, VyOS, Proxmox SDN/OVN, Incus, libvirt nwfilter). Depth H / Novelty H
   (ERNW 2015/17; VU#855201 hardware; CVE-2025-52890+CVE-2026-139281 fresh; 2026 review non-experimental) /
   Feasibility PERFECT (exact lab+CCNA L2 bg; THC-IPv6/Chiron; no ML; laptop-ok, Proxmox nested on 16GB box) /
   Reprod H / Dull-risk LOW (coverage matrix + evasion results publishable either direction). PICK.
2. **C Fail-open windows (boot/reload/guest-start) cross-impl** nftables/firewalld/ufw/Docker27-29/OPNsense/VyOS/
   Proxmox. Depth H / Novelty H (Proxmox#5759 live; k8s-only analog) / Feasib H / Reprod H / Dull-risk MED
   (some =0 window, but that's the comparison; Proxmox positive). Strong backup / companion.
3. **B Established-flow revocation in classic stateful firewalls** nft/iptables conntrack (selective vs full
   flush, tcp_loose, NAT, asymmetric), pf/OPNsense, VyOS, OpenWrt. Depth H / Novelty GOOD (Zhang'07 future-work;
   ProcRoute'26 adjacent-not-same; Fortinet documented) / Feasib H / Reprod H / Dull-risk MED-HIGH (behavior
   partly expected; value=quantification+edge cases). Solid alt.
- D container published-port/overlay: IPv4 UFW bypass DULL(blogged); novel only IPv6+nft-backend+cross-runtime;
  fold into A/H. E SONiC/SR Linux: vendor-doc heavy, SONiC heavy on 8-16GB => feasibility risk, avoid primary.
  I MACsec/802.1X-in-sw: niche/low-novelty. G nft-vs-ebpf/Cilium: k8s-dominated+blogged AVOID. J QUIC/DoH: CROWDED
  (QUIC(K)'21+QASM'26) AVOID. K VXLAN/Geneve host filtering: fold into A/D as encapsulation-evasion section.
