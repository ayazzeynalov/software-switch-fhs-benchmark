# Does the Switch Still Guard? A Reproducible Benchmark of First-Hop Security and Evasion on Software Switches (2026)

**Author:** Ayaz Zeynalov, Tallinn University of Technology
**Status:** DRAFT / work in progress. Results use N=20 trials per cell (the ARP
campaign N=100). The measured scope is two filtering backends and four campaigns.
Submission checks remain open; see `../PROJECT_STATUS.md`. AI assistance is described in Acknowledgements.

## Abstract
Layer-2 first-hop security (FHS) controls — RA Guard, DHCPv6 Guard, Dynamic ARP Inspection,
IP Source Guard — were designed for hardware switches. Enterprise and cloud data planes now
run on *software* switches (the Linux bridge with nftables, Open vSwitch, and the stacks
VyOS / Incus / libvirt build on them). The last systematic experimental study of FHS on
software switches predates these stacks (ERNW, 2015–2017). We build a small, fully isolated,
reproducible lab and re-measure two questions: (RQ1) which FHS controls can actually be
enforced on each software switch, and (RQ2) which classic IPv6/L2 evasion techniques still
get a forged Router Advertisement (RA) or ARP past them. We find that modern software-switch
RA-guard rules (nftables bridge and Open vSwitch OpenFlow) match the plain attack
and the tested single IPv6 extension-header variants. However, an RFC 7113 extension-header-plus-fragmentation packet (we call it
*ehfrag*) bypasses both guards completely — the ICMPv6 type is never visible to the switch
classifier in the recorded trials. The Linux victim does not install rogue RA state.
A packet-validity issue identified during review prevents attributing that outcome solely
to fragment rejection; the RA campaign needs validation before stronger endpoint claims. A documentation review describes the
configuration options on additional platforms, which were not tested directly. In the ND
campaign, unsolicited Neighbor Advertisements with the Override flag poison the victim
in 20/20 unguarded trials per variant; no poisoning is recorded with the tested ND rule enabled.
An evasion of that ND rule has not been demonstrated.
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
  crosses both with zero guard matches in the recorded data. The cause of endpoint
  rejection remains unresolved.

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

The topology is created once per campaign. Between trials, the harness resets relevant
victim state and counters, and reinstalls or removes the guard; it does not recreate every
namespace for each trial. RA and ND use N=20 per cell, and ARP uses N=100. Wilson 95% CIs
are computed by `analysis/stats.py`. Trial order is fixed, not randomised.
The `crossed` counter matches any frame with the attacker MAC, rather than a unique test
packet. Background frames can therefore contribute to this metric. The committed CSVs
contain aggregate counts, not a per-trial packet-capture record.

## 5. Results (RA/ND N=20; ARP N=100; Wilson 95% CIs via `analysis/stats.py`)

### 5.1 Coverage (RQ1): which platforms even offer FHS?
The documentation review in `notes/coverage_matrix.md` distinguishes named FHS controls,
general filtering rules, and opt-in anti-spoofing settings. Linux bridge/nftables and OVS
provide the filtering mechanisms used in this experiment; the tested guards are hand-written
rules. The matrix also discusses VyOS, Incus, libvirt and hardware-oriented NOSes.
Those entries are a documentation survey, not experimental coverage, and require a final
source check before publication. Shared backends do not establish identical behaviour:
generated rules, hooks, ordering and versions can differ. The experiments below apply to
the specific nftables and OVS rules tested here, not to untested product configurations.

### 5.2 RA Guard, guard ON (figure ra_guard_bypass.png)

| variant | nft crossed | nft guard_hits | OVS crossed | OVS guard_hits |
|---|---|---|---|---|
| plain | 0/20 | 40 | 0/20 | 40 |
| eh | 1/20 | 40 | 1/20 | 40 |
| hbh | 0/20 | 40 | 0/20 | 40 |
| rh | 0/20 | 40 | 0/20 | 40 |
| 2eh | 0/20 | 40 | 0/20 | 40 |
| frag | 20/20 | 40 | 20/20 | 0 |
| ehfrag | 20/20 | 0 | 20/20 | 0 |

(For 1/20, the rounded Wilson 95% CI is [0.01, 0.24], which excludes zero.
Timing effects and background frames are possible explanations for isolated counts, but
these aggregate data do not establish the cause. Packet-level validation is still needed.) With the guard OFF, the plain RA is accepted by the victim (20/20); every
non-plain variant crosses but the victim rejects it (0/20) — the recorded Linux victim does not accept those variants. RFC 6980 concerns
fragmented ND. The previous packet review found Hop Limit 64 in non-plain variants,
compared with 255 in the plain RA. Packet validity is therefore a confounding factor; these
results do not isolate the endpoint's fragment-handling behaviour.

Readings: (1) both guards block the plain attack and parse through single and stacked
extension headers (eh/hbh/rh/2eh dropped, guard_hits=40); the tested single-EH variants are matched by these rules. (2) Under naive fragmentation, nftables still matches and drops the type-bearing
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
must stop. With the static nftables ARP filter enabled, no cache poisoning is recorded in 100 trials
per variant. Guard counters record drops; one reply trial has a nonzero source-MAC ingress
count. This is a static gateway-IP filter, not a full DHCP-snooping-backed DAI implementation. This campaign is run at N=100 because the
unguarded outcome is timing-sensitive and unstable at small N (see §7).

### 5.4 IPv6 Neighbor Advertisement spoofing (Linux bridge), N=20

| variant | guard | crossed | poisoned | guard_hits |
|---|---|---|---|---|
| na (unicast)     | off | 20/20 | 20/20 | 0 |
| gna (gratuitous) | off | 20/20 | 20/20 | 0 |
| na | on | 1/20 | 0/20 | 100 |
| gna | on | 0/20 | 0/20 | 200 |

An unsolicited NA with the Override flag poisons the victim's neighbour cache in every trial
(20/20) with no guard; the nft ND guard (drop NA from the untrusted port) blocks it.

## 6. Discussion
The tested rules match the unfragmented extension-header variants, and nftables also
matches the type-bearing first fragment of the naive fragmented variant. This is a
comparison of the present rules, not a controlled comparison with historical hardware.
The recorded `ehfrag` trials show traffic crossing both guards without matches. They do
not establish successful rogue-router installation, or isolate why the endpoint rejects
the packets. The Hop Limit discrepancy must be resolved before drawing that conclusion.

A frame-level reassembly check (`measure/ehfrag_proof.sh`) makes this concrete: with the guard
ON and its match counter at 0, the fragments that cross reassemble into a *complete* rogue RA
at the victim port (ICMPv6 type 134, rogue prefix, 1800 s lifetime). The guard delivered a
reassembled RA structure. Reassembly alone does not establish that the packet satisfies
all endpoint validation checks or that RFC 6980 is the cause of rejection.

The nft-vs-OVS difference on naive fragmentation also shows that "has an RA-guard" is not a
binary: the classifier's fragment handling matters. (Open vSwitch matches no fragment at all,
so both `frag` and `ehfrag` cross; nftables additionally catches the type-bearing first
fragment of a naive `frag`, but not `ehfrag`.)

A second theme concerns IPv6 Neighbor Discovery. A current Linux victim accepts an unsolicited
Neighbor Advertisement with the Override flag and is poisoned in every trial (§5.4); unguarded
ARP poisons it too (§5.3). Neither host stack self-protects, so the switch-side guard is the
*primary* control, not a backstop — and the same extension-header and fragmentation classifier
weaknesses demonstrated for RA Guard motivate testing an `icmpv6 type 136` ND rule.
An extension-header/fragmentation bypass of the ND guard has not been measured here and
should be treated as a hypothesis, not a demonstrated result.

## 7. Limitations and threats to validity
Software switches only; we make no claim about hardware ASIC FHS or line-rate behaviour. The
victim is a single Linux stack. A previous review found inconsistent Hop Limits between
plain and non-plain RA variants. No corrected campaign has been recorded, so the observed
endpoint rejection cannot be attributed solely to RFC 6980. Packet validity and endpoint
behaviour need separate validation. Results are N=20
per cell with Wilson 95% CIs (the ARP campaign N=100). Isolated nonzero ingress counts
need packet-level validation; their cause is not established by the aggregate data.
Trial order is not randomised, trials share a topology, and the intervals assume independent
Bernoulli trials; the effect of temporal dependence has not been assessed. The unguarded
ARP outcome in particular proved timing-sensitive and unstable at small N — an artefact of the
flush-then-learn-then-spoof trial structure — so we raise that campaign to N=100 and do not
claim that the host reliably resists ARP poisoning. The host is a container on an arm64 kernel
(6.12 LinuxKit); an x86 cross-check is planned (the nftables/OVS/scapy stack is
architecture-independent, so we expect parity). Attacker-tool fidelity (scapy) and exact
software versions are reported, but the installation commands do not pin exact package versions. We exercised two filtering backends (nftables,
OpenFlow); VyOS/Incus/libvirt reduce to these (§5.1) but were not driven directly, and
Cumulus/Arista/Cisco depend on ASIC behaviour we did not test.

## 8. Conclusion and future work
The recorded experiments compare minimal nftables and OpenFlow RA guards on two
software-switch backends. Both match the tested unfragmented extension-header variants;
the `ehfrag` construction crosses both with zero guard matches. The Linux victim does
not install rogue RA state for that construction. Separately, unguarded ARP and NA
poisoning succeed in the recorded trials, while the tested static ARP and ND filters
prevent recorded cache poisoning. These results concern the rules, versions and victim
used here; they do not establish a bypass of every RA/ND protection configuration.

Further work includes packet-level validation of isolated ingress counts, independent
replication, a hardened-rule comparison, DHCPv6 Guard, VLAN 0/LLC-SNAP, an x86 cross-check,
and validation of RA packet fields and endpoint rejection. An ND-guard evasion remains untested.

## Acknowledgements
Claude (Anthropic) assisted with experimental scripts, processing results, and preparing the report. I take responsibility for the project and its conclusions.
Codex assisted with documentation review and editing.

## Reproducibility
All code (attack library, per-platform harnesses), configurations, and aggregate measurement CSVs are in the
repository; `RESEARCH_PLAN.md` gives the protocol and `notes/LAB_NOTEBOOK.md` the run log.
