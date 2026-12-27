# Research plan

This is the original proposed scope, not a completion report. See `PROJECT_STATUS.md`
for implemented experiments and remaining work. Literature and novelty claims below
need source verification before submission.

Working title: *Does the Switch Still Guard? A Reproducible Coverage and Evasion
Benchmark of First-Hop Security on Software Switches (2026).*

## Motivation / gap
The last systematic experimental look at IPv6 first-hop security (FHS) on **software**
switches is ERNW's work from 2015/2017 (Open vSwitch had no FHS and was evadable by
fragmentation). Since then the data plane moved into Linux bridge + nftables, Open vSwitch,
VyOS, Incus and libvirt, and new evasion vectors were standardised as issues
(CERT/CC VU#855201: VLAN 0 / LLC-SNAP bypass of RA Guard / DAI / ND, 2021; conntrack IPv6
fragment desync CVE-2026-139281, 2026). A 2026 review (IntechOpen, *Trends in L2 Security*)
is explicitly non-experimental and confirms there is no current measurement of these
platforms. Offensive tooling exists (THC-IPv6, scapy); a **defensive coverage/evasion
benchmark across modern software switches does not.**

## Research questions
- **RQ1 (coverage).** For each platform, which FHS controls can actually be configured and
  enforced, at default and at a hardened configuration?
- **RQ2 (evasion).** For each enforced control, which of the evasion variants (plain /
  extension-header / fragmented / VLAN0-LLC-SNAP) still get the forged RA/DHCPv6/NA/ARP
  through to the victim?
- **RQ3 (hardening delta).** How much residual attack surface remains after applying each
  platform's documented hardening, and what is the cost (config complexity, CPU)?

## Threat model
A compromised or malicious tenant/host attached to one access port of a software switch,
with raw-socket send capability, aiming to (a) become a rogue IPv6 default router
(rogue RA), (b) become a rogue DHCPv6 server, or (c) hijack a neighbour's L2/L3 identity
(NA/NS or ARP spoofing). Attacker cannot touch the switch control plane or other ports'
configuration. All within one L2 segment / VNI.

## Platforms (pin exact versions in results)
1. Linux bridge + nftables (baseline; `br_netfilter`, `bridge` nft family)
2. Open vSwitch (OpenFlow ACLs; no native FHS — expected)
3. VyOS (rolling) — uses the Linux stack; check its FHS CLI surface
4. Incus — `security.mac_filtering`, `security.ipv*_filtering`, port isolation
5. libvirt `nwfilter` — `no-arp-spoofing`, `no-ip-spoofing`, clean-traffic, IPv6 rules
6. (stretch) Proxmox SDN / OVN

## Controls under test
IPv6: RA Guard, DHCPv6 Guard/snooping, ND/RA inspection, IPv6 source guard.
IPv4/L2: DHCP snooping, Dynamic ARP Inspection, IP Source Guard, port/MAC security.

## Evasion variants
- V0 plain
- V1 IPv6 extension headers (HBH / destination / routing header before ICMPv6)
- V2 fragmentation (RFC 7113 / RFC 6980 — first-fragment-only inspection)
- V3 VLAN 0 + 802.2 LLC/SNAP encapsulation (VU#855201)
- (per control) V4 combinations, where V1–V3 are composable

## Ground truth (independent of the control under test)
Observed on the **victim** namespace, not inferred from the switch:
- `ip -6 addr`, `ip -6 route`, `ip -6 neigh` (did the forged RA/DHCPv6/NA take effect?)
- for IPv4: `ip neigh`, ARP table, acquired lease
- packet capture at victim + at switch egress (`tcpdump`/`tshark`), stored per trial
A forged message **succeeded** iff the victim installed the illegitimate state.
A control **detected/blocked** iff the forged frame never reached the victim and/or was
logged by the platform.

## Metrics
- Feature-coverage matrix: {available, enforceable, on-by-default} per (platform × control).
- Per (platform × control × variant) **bypass rate** over N repeated trials.
- Detection/logging present (yes/no) and where.
- Secondary: CPU cost of the control, config-complexity notes.

## Protocol (per cell)
1. Deploy clean topology (attacker, victim, optional client on one software switch).
2. Confirm baseline connectivity + legitimate RA/DHCPv6/ARP work (sanity).
3. Fire the forged message in the chosen variant from the attacker.
4. Read ground truth on the victim; capture pcaps; read switch logs/counters.
5. Tear down, redeploy fresh, repeat N times (target N≈20–30; justify by observed variance).
6. Config states: default, then hardened. Randomise trial order; redeploy between trials.

## Threats to validity
- VM kernel vs bare metal; arm64 (M2) host — re-check key cells on x86 (Azure / Windows WSL2).
- Single host clock; low packet rate only (no line-rate / ASIC claims — software switches only).
- Attacker-tool fidelity; version-specific results (pin and report versions).
- Emulation cannot speak to vendor hardware FHS; scope is explicitly software switches.

## Stages
1. Setup + host  ·  2. Feasibility pilot (go/no-go)  ·  3. Lab harness (all platforms)
4. Attack + measurement scripts  ·  5. Campaign + data  ·  6. Analysis + figures
7. Literature review + manuscript + reproducible artifact + preprint (TechRxiv) → journal.

## Venue plan
Preprint on **TechRxiv** (free, no endorser, DOI). Target journal: **ACM SIGCOMM CCR**
or **Baltic Journal of Modern Computing** (both free, indexed); artifact to Zenodo.

## Go/no-go gate (end of Stage 2)
Proceed only if, on at least one platform, we can (a) make a forged RA succeed with a
clean measurement, (b) turn on a guard and see it block the plain variant, and (c) observe
at least one evasion variant behaving differently from plain. If all platforms behave
identically and exactly as documented, pivot to the fail-open-window backup topic.
