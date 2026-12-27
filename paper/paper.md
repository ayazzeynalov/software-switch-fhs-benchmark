# Does the Switch Still Guard? A Reproducible Benchmark of First-Hop Security and Evasion on Software Switches (2026)

**Author:** Ayaz Zeynalov, Tallinn University of Technology
**Status:** DRAFT / work in progress. Results use N=20 trials per cell (the ARP
campaign N=100); numbers and scope will be extended before submission. AI assistance (Claude) was used for lab
automation, scripting and drafting; see Acknowledgements.

## Abstract
Layer-2 first-hop security (FHS) controls — RA Guard, DHCPv6 Guard, Dynamic ARP Inspection,
IP Source Guard — were designed for hardware switches. Enterprise and cloud data planes now
run on *software* switches (the Linux bridge with nftables, Open vSwitch, and the stacks
VyOS / Incus / libvirt build on them). The last systematic experimental study of FHS on
software switches predates these stacks (ERNW, 2015–2017). We build a small, fully isolated,
reproducible lab and re-measure two questions: (RQ1) which FHS controls can actually be
enforced on each software switch, and (RQ2) which classic IPv6/L2 evasion techniques still
get a forged Router Advertisement (RA) or ARP past them. We find that modern software-switch
RA-guards (nftables bridge and Open vSwitch OpenFlow) are markedly more robust than the
2015-era hardware guards: both block the plain attack and both parse through a single IPv6
extension header. However, an RFC 7113 extension-header-plus-fragmentation packet (we call it
*ehfrag*) bypasses both guards completely — the ICMPv6 type is never visible to the switch
classifier. End-to-end compromise is averted on a current Linux victim only because the
victim independently drops such packets (RFC 6980); the switch guard is therefore *not
self-sufficient*. We also find that no software switch ships native first-hop security (it is hand-built on
nftables/ebtables/OpenFlow), and that an unsolicited IPv6 Neighbor Advertisement with the
Override flag poisons a current Linux victim in every trial — so the (equally bypassable)
switch-side guard is the practical ND defence.
We release the lab, attack library and data for reproduction.

## 1. Introduction
First-hop attacks — a malicious host on an access port forging a Router Advertisement to
become the default router, a DHCPv6 server, or spoofing a neighbour's ARP/ND binding — remain
a standard lateral-movement and man-in-the-middle primitive. Vendors answer with FHS controls
on the access switch. As workloads move into virtualisation and containers, the "access
switch" is increasingly a software data plane, yet the public experimental evidence on
whether these software switches enforce FHS, and whether the classic evasions still work,
is a decade old. This paper provides a current, reproducible measurement.

**Contributions.**
- A reproducible, fully isolated lab (network namespaces; no external network) and an
  open attack/measurement harness for FHS controls on software switches.
- A per-variant truth table that separates three things usually conflated: whether a forged
  frame *crosses* the switch, whether the switch *guard rule matches* it, and whether the
  victim *accepts* it end-to-end.
- Evidence that modern nftables- and OpenFlow-based RA-guards resist the classic single
  extension-header evasion, but that an RFC 7113 extension-header + fragmentation packet
  bypasses both; and that the residual end-to-end protection comes from the endpoint
  (RFC 6980), not the switch.

## 2. Background and threat model
IPv6 hosts autoconfigure from Router Advertisements (RFC 4861/4862); a forged RA yields a
rogue default router and prefix. RA Guard filters RAs on untrusted ports. RFC 7113 documents
that RA Guard implementations that inspect only the first fragment, or that fail to parse the
IPv6 extension-header chain, can be evaded; RFC 6980 requires hosts and middleboxes to drop
Neighbor Discovery messages that use fragmentation. CERT/CC VU#855201 (2021) adds a VLAN 0 /
LLC-SNAP encapsulation bypass of RA Guard, DAI and ND inspection on several hardware
switches. On the ARP/IPv4 side, Dynamic ARP Inspection binds ports to IP–MAC pairs.

These controls were specified for, and ship as named features on, hardware/enterprise
switches. In virtualised and container networks the access switch is now software — the Linux
bridge with nftables, Open vSwitch, and the VyOS/Incus/libvirt stacks built on them — where the
same protection must usually be hand-written as packet-filter rules. Whether those hand-written
guards inherit the classic evasion weaknesses, and whether modern endpoint stacks still need
them, is what this paper measures.

**Threat model.** A compromised host on one access port of a software switch, able to send
raw frames, in one L2 segment with a victim and a legitimate gateway. The attacker cannot
reconfigure the switch or other ports. Goals: become a rogue router (forged RA) or poison the
victim's ARP cache. Scope is explicitly *software switches* and *control-plane/host behaviour*
at low packet rates; we make no claims about hardware ASIC data planes or line-rate behaviour.

## 3. Related work
ERNW's IPv6-FHS assessments (Werny, TROOPERS 2015; Eissa and Werny, whitepaper 62, 2017)
showed that virtual switches then offered sparse FHS relative to hardware, and demonstrated
RA-Guard evasion on hardware (Cisco) switches via extension headers and multicast/ACL tricks.
The closest experimental anchor for *software* switches is Bull and Matthews (IJCNDS, 2016):
classic L2 attacks that work on physical switches also work on virtual ones, same-segment
traffic was eavesdroppable under Open vSwitch, and rogue DHCP succeeded on every hypervisor
platform tested. RFC 7113 (Gont, 2014) and RFC 6980 (Gont, 2013) define the evasion
surface and the host-side mitigation. CERT/CC VU#855201 (2021) demonstrates L2-control bypass
(RA Guard, ND protection, DAI) via VLAN 0 / LLC-SNAP. BASTION (Nam et al., USENIX ATC 2020) analyses
container-network L2/L3 spoofing and a mitigation stack. A 2026 review of layer-2 security
(IntechOpen) is explicitly non-experimental and does not cover the current Linux-bridge /
nftables / OVS / VyOS stacks — motivating this measurement. Recent CVEs show the surface is
live: CVE-2026-139281 (conntrack IPv6-fragment tuple desync) and CVE-2025-52890 (Incus
nftables rule-ordering lets ARP/NDP precede filtering). *[Full citations in references.bib;
items marked abstract-only in the lab notes are flagged there and will be read in full before
submission.]*

## 4. Methodology
**Lab.** All experiments run inside one isolated Linux host (kernel 6.12.54; nftables 1.0.9;
Open vSwitch 3.3.9). Attacker, victim and (for ARP) gateway are network namespaces connected
to one software switch via veth pairs. No interface reaches any external network.

**Platforms (so far).** (i) Linux bridge with an nftables bridge-family guard; (ii) Open
vSwitch with an OpenFlow ACL guard. Planned: VyOS, Incus (`security.*_filtering`), libvirt
`nwfilter`. Per §5.1, VyOS/Incus/libvirt enforcement reduces to nftables/ebtables, so the two
platforms measured here represent the dominant software-switch filtering backends.

**Guard rules (the defence under test).** On the Linux bridge, the nftables bridge-family rule
`iifname <attacker-port> icmpv6 type 134 counter drop` (type 136 for the ND guard;
`arp saddr ip <gateway> drop` for DAI). On Open vSwitch, the OpenFlow rule
`priority=200,ipv6,icmp6,icmp_type=134,in_port=<attacker>,actions=drop` above a default
`NORMAL` flow. These are the natural, minimal guards an operator hand-writes on a software
switch that has no turnkey RA-guard; each is applied only to the untrusted attacker port.

**Controls and variants.** *RA Guard* against rogue RAs in seven variants: `plain`;
`eh` (Destination-Options header); `hbh` (Hop-by-Hop header); `rh` (Routing header);
`2eh` (two stacked extension headers); `frag` (naive fragmentation); `ehfrag` (a large
Destination-Options header pushes the ICMPv6 type into a non-first fragment — the RFC 7113
case). *Dynamic ARP Inspection* against ARP poisoning (unicast poisoned reply; broadcast
gratuitous ARP). *IPv6 ND guard* against Neighbor-Advertisement spoofing (unicast NA with the
Override flag; gratuitous NA).

**Metrics (per platform × variant × guard-state, N repeated trials).**
- `crossed` — a forged frame reached the victim port, counted on the victim by an nftables
  ingress counter matching the attacker's MAC (independent of L3 parsing, so robust to
  extension headers and fragmentation).
- `took` / `poisoned` — the victim installed the rogue state (RA: a default route / SLAAC
  prefix from the attacker; ARP/ND: the gateway's cache entry — ARP or IPv6 neighbour — now
  points at the attacker). This is the end-to-end ground truth, read on the victim, never
  inferred from the switch.
- `guard_hits` — packets the switch guard rule actually matched; 0 means the guard never saw
  the attack (a true switch-level bypass).

Trials redeploy state between repetitions; N=20 per cell with Wilson 95% CIs
(`analysis/stats.py`). Trial order is not randomised yet (future work).

## 5. Results (N=20 trials per cell; Wilson 95% CIs via `analysis/stats.py`)

### 5.1 Coverage (RQ1): which platforms even offer FHS?
From official documentation (full matrix in `notes/coverage_matrix.md`): **no platform ships
any FHS control enabled by default.** The software switches — Linux bridge+nftables, Open
vSwitch, VyOS, Incus, libvirt `nwfilter` — expose **no native, turnkey FHS feature** (RA Guard,
DHCPv6 Guard, ND inspection, DAI, IP Source Guard); protection must be hand-built on
nftables/ebtables/OpenFlow, or is limited to per-port MAC/isolation knobs (Incus and libvirt
add opt-in anti-spoofing, off by default). Named FHS features appear only on the full NOSes
(Cumulus, Arista EOS, Cisco NX-OS), and even there every control is opt-in. Because VyOS, Incus
and libvirt enforcement all reduce to nftables/ebtables underneath, the packet-level results
below (nftables and OVS) transfer across the software-switch family at the enforcement layer;
Cumulus/Arista/Cisco additionally depend on ASIC behaviour we do not test.

### 5.2 RA Guard, guard ON (figure ra_guard_bypass.png)

| variant | nft crossed | nft guard_hits | OVS crossed | OVS guard_hits |
|---|---|---|---|---|
| plain  | 0/20 | 40 | 0/20 | 40 |
| eh     | 0/20 | 40 | 1/20 | 40 |
| hbh    | 1/20 | 40 | 0/20 | 40 |
| rh     | 0/20 | 40 | 0/20 | 40 |
| 2eh    | 0/20 | 40 | 0/20 | 40 |
| frag   | 20/20 | 40 | 20/20 | 0 |
| ehfrag | 20/20 | 0 | 20/20 | 0 |

(The occasional 1/20 is a timing race near trial reset; Wilson 95% CI [0.01, 0.24], i.e.
consistent with 0.) With the guard OFF, the plain RA is accepted by the victim (20/20); every
non-plain variant crosses but the victim rejects it (0/20) — the modern Linux stack enforces
RFC 6980 / strict ND.

Readings: (1) both guards block the plain attack and parse through single and stacked
extension headers (eh/hbh/rh/2eh dropped, guard_hits=40); the 2015-era single-EH evasion no
longer works. (2) Under naive fragmentation, nftables still matches and drops the type-bearing
first fragment (guard_hits=40), whereas OVS OpenFlow matches no fragment at all (guard_hits=0)
— OVS is more exposed. (3) The RFC 7113 `ehfrag` variant bypasses *both* guards (guard_hits=0): the ICMPv6
type is in a non-first fragment, invisible to the classifier.

### 5.3 Dynamic ARP Inspection (Linux bridge), N=100

| variant | guard | crossed | poisoned | guard_hits |
|---|---|---|---|---|
| reply | off | 100/100 | 79/100 | 0 |
| garp  | off | 100/100 | 93/100 | 0 |
| reply | on  | 1/100   | 0/100  | 500 |
| garp  | on  | 0/100   | 0/100  | 1000 |

With no guard the spoofed ARP poisons the victim's cache in most trials (reply 79/100, Wilson
95% CI [0.70, 0.86]; garp 93/100, [0.86, 0.97]): a default Linux host does *not* reliably
reject an unsolicited ARP overwrite in this setup, so ARP poisoning is a live threat the switch
must stop. The hand-rolled nft DAI binding drops the spoofed ARP at the switch in every trial
(poisoned 0/100; guard_hits > 0, crossed -> 0). This campaign is run at N=100 because the
unguarded outcome is timing-sensitive and unstable at small N (see §7).

### 5.4 IPv6 Neighbor Advertisement spoofing (Linux bridge), N=20

| variant | guard | crossed | poisoned | guard_hits |
|---|---|---|---|---|
| na (unicast)     | off | 20/20 | 20/20 | 0 |
| gna (gratuitous) | off | 20/20 | 20/20 | 0 |
| na               | on  | 0/20 | 0/20 | 100 |
| gna              | on  | 1/20 | 0/20 | 200 |

An unsolicited NA with the Override flag poisons the victim's neighbour cache in every trial
(20/20) with no guard; the nft ND guard (drop NA from the untrusted port) blocks it.

## 6. Discussion
The headline is a reversal of the 2015 picture *at the switch*, with a sharp caveat. Modern
software-switch guards are far better than the hardware guards of a decade ago: they walk
extension headers and (for nftables) even match the first fragment. But the RFC 7113
extension-header-plus-fragmentation construction still defeats both guards completely. The
only reason this is not an end-to-end rogue-router compromise in our lab is that the victim's
own stack enforces RFC 6980. In other words, the switch-level RA-guard is **not
self-sufficient** — it silently depends on endpoint hardening. Any endpoint that does not
enforce RFC 6980 (older, embedded or non-Linux stacks) remains exploitable past either guard.

A frame-level reassembly check (`measure/ehfrag_proof.sh`) makes this concrete: with the guard
ON and its match counter at 0, the fragments that cross reassemble into a *complete* rogue RA
at the victim port (ICMPv6 type 134, rogue prefix, 1800 s lifetime). The guard delivered a
fully-formed malicious RA; only the victim's RFC 6980 enforcement prevented exploitation.

The nft-vs-OVS difference on naive fragmentation also shows that "has an RA-guard" is not a
binary: the classifier's fragment handling matters. (Open vSwitch matches no fragment at all,
so both `frag` and `ehfrag` cross; nftables additionally catches the type-bearing first
fragment of a naive `frag`, but not `ehfrag`.)

A second theme concerns IPv6 Neighbor Discovery. A current Linux victim accepts an unsolicited
Neighbor Advertisement with the Override flag and is poisoned in every trial (§5.4); unguarded
ARP poisons it too (§5.3). Neither host stack self-protects, so the switch-side guard is the
*primary* control, not a backstop — and the same extension-header and fragmentation classifier
weaknesses demonstrated for RA Guard apply directly to an `icmpv6 type 136` ND rule. This is the
more worrying combination: a bypassable switch guard in front of an endpoint that does not
self-protect. (ND-guard evasion with an `ehfrag`-style NA is the next experiment.)

## 7. Limitations and threats to validity
Software switches only; we make no claim about hardware ASIC FHS or line-rate behaviour. The
victim is a current Linux stack, so `ehfrag` and the other fragmented/EH variants are dropped
end-to-end by RFC 6980; measuring a victim that does *not* enforce RFC 6980 (an older, embedded
or non-Linux stack) is the key next step to quantify real end-to-end impact. Results are N=20
per cell with Wilson 95% CIs (the ARP campaign N=100); the occasional 1/20 cells are
reset-timing races whose CIs include 0, and trial order is not yet randomised. The unguarded
ARP outcome in particular proved timing-sensitive and unstable at small N — an artefact of the
flush-then-learn-then-spoof trial structure — so we raise that campaign to N=100 and do not
claim that the host reliably resists ARP poisoning. The host is a container on an arm64 kernel
(6.12 LinuxKit); an x86 cross-check is planned (the nftables/OVS/scapy stack is
architecture-independent, so we expect parity). Attacker-tool fidelity (scapy) and exact
software versions are pinned and reported. We exercised two filtering backends (nftables,
OpenFlow); VyOS/Incus/libvirt reduce to these (§5.1) but were not driven directly, and
Cumulus/Arista/Cisco depend on ASIC behaviour we did not test.

## 8. Conclusion and future work
A reproducible benchmark shows that modern software-switch RA-guards (nftables, Open vSwitch)
resist the classic single and stacked extension-header evasion but are bypassed by RFC 7113
extension-header + fragmentation, with endpoint RFC 6980 enforcement as the only backstop; that
no software switch offers native first-hop security (RQ1); and that IPv6 ND spoofing with the
Override flag poisons a modern Linux host in every trial, making the ND switch-guard
load-bearing. The operational lesson: do not rely on a hand-written RA/ND guard alone — pair it
with full extension-header parsing and fragment reassembly at the switch, and RFC 6980
enforcement at endpoints. Next: a non-RFC-6980 victim (end-to-end `ehfrag`); DHCPv6 Guard; the
VLAN 0 / LLC-SNAP vector (VU#855201); and an x86 cross-check.

## Acknowledgements
Lab automation, scripting and a first draft were produced with AI assistance (Claude); the
author designed the study, verified and interpreted all results, and is responsible for the
content. Use of AI will be disclosed per the target venue's policy.

## Reproducibility
All code (attack library, per-platform harnesses), configurations, and raw CSVs are in the
repository; `RESEARCH_PLAN.md` gives the protocol and `notes/LAB_NOTEBOOK.md` the run log.
