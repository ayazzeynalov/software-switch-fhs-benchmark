# Software-Switch First-Hop Security: A Reproducible Coverage & Evasion Benchmark

Independent research project — Ayaz Zeynalov, TalTech.
**Status: research prototype with recorded measurements and a draft paper. RA/ND use N=20 per cell; ARP uses N=100. Validation and submission review remain open.**

See `PROJECT_STATUS.md` for completed work, limits, and outstanding checks.

**Read next:** [`PROJECT_STATUS.md`](PROJECT_STATUS.md) for the current state;
[`paper/paper.md`](paper/paper.md) for the write-up and [`paper/SUBMISSION.md`](paper/SUBMISSION.md)
for the submission package; [`results/README.md`](results/README.md) for the data and findings;
[`REPRODUCE.md`](REPRODUCE.md) + `./run_all.sh 20` to reproduce everything.

## What this is
A controlled, reproducible measurement of **which Layer-2 / IPv6 first-hop security (FHS)
controls are available and actually enforced on software switching platforms**, and which
**evasion techniques bypass them** — entirely inside an isolated virtual lab.

**Original planned scope (not all experimentally tested):**

- **Platforms:** Linux bridge + nftables, Open vSwitch, VyOS, Incus, libvirt `nwfilter`
  (Proxmox SDN as a stretch goal).
- **Controls:** IPv6 RA Guard, DHCPv6 Guard/snooping, ND inspection, IPv6 source guard,
  and the IPv4 L2 equivalents (DHCP snooping, Dynamic ARP Inspection, IP Source Guard,
  port security).
- **Evasion variants:** plain; IPv6 extension headers; fragmentation (RFC 7113 / RFC 6980);
  VLAN 0 / LLC-SNAP header stacking (CERT/CC VU#855201).

## Implemented scope
Experiments cover RA Guard on Linux bridge/nftables and Open vSwitch/OpenFlow, plus
ARP poisoning against a static nftables ARP filter and NA spoofing against an nftables ND guard.
VyOS, Incus and libvirt are discussed through documentation; they were not tested directly.
DHCPv6, VLAN 0/LLC-SNAP, CPU cost and an x86 cross-check remain future work.
The RA packet-validity issue noted in `PROJECT_STATUS.md` limits interpretation of endpoint rejection.

## Ethics & scope (read first)
- Everything runs inside a **single isolated VM** with **no path to any real network,
  organisation or third party**. Every "attacker" and "victim" host is a network namespace
  or container this repo creates.
- This is **defensive / evaluative** research: we measure whether documented defences hold,
  not to attack anyone. Nothing here authorises use against systems you do not own.
- Claude (Anthropic) assisted with experimental scripts, processing results, and preparing the report. I take responsibility for the project and its conclusions. Codex assisted with documentation review and editing. See `paper/SUBMISSION.md`.

## Layout
- `lab/`      topology + per-platform switch configs (netns / containerlab)
- `attacks/`  packet-crafting scripts (scapy / THC-IPv6 wrappers), one module per control
- `measure/`  measurement harness + ground-truth collectors
- `analysis/` data reduction, coverage matrix, figures
- `data/`, `results/` collected observations (committed for reproducibility)
- `paper/`    manuscript
- `notes/`    lab notebook + the literature-scouting notes behind the topic choice
- `refs/`     bibliography

See [`RESEARCH_PLAN.md`](RESEARCH_PLAN.md) for the research questions, protocol and threat model.
