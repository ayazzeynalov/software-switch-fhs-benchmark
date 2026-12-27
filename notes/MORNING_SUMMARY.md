# Historical morning summary (night 2) — 2026-12-25

For the reviewed current scope and outstanding checks, see `../PROJECT_STATUS.md`.
This session summary is retained as a historical record; its N=20 wording predates
the ARP N=100 correction, and its literature claims have not been independently rechecked.
Its explanation of endpoint RA rejection is also superseded by the packet-validity
limitation in `../PROJECT_STATUS.md`.

Everything below is committed to local git. **Nothing pushed anywhere. No money spent.**
Lab is an isolated local Docker container (`l2lab`); all hosts are network namespaces.

## Done (a complete, coherent study skeleton)
- **Lab + harness:** isolated netns lab on Docker (kernel 6.12, nftables 1.0.9, OVS 3.3.9).
  Reusable attack library (`attacks/send_ra.py`, `send_arp.py`, `send_na.py`) and per-control
  harnesses (`measure/*.sh`). One-command reproduction: `./run_all.sh 20` + `REPRODUCE.md`.
- **Four controls, N=20 per cell, Wilson 95% CIs** (`results/`, `results/stats_ci.txt`):
  RA Guard on **nftables** and **Open vSwitch**; ARP poisoning vs nft **DAI**; IPv6 NA
  spoofing vs nft **ND guard**.
- **Headline findings:**
  1. Modern software-switch RA-guards block `plain` and walk single/stacked extension
     headers (eh/hbh/rh/2eh) — the 2015-era single-EH evasion is dead.
  2. **The RFC 7113 `ehfrag` (extension-header + fragmentation) bypasses BOTH guards
     completely** (guard match counter = 0). A frame-level proof
     (`measure/ehfrag_proof.sh`, `results/ehfrag_proof.txt`) shows the bypassed fragments
     reassemble into a *complete* rogue RA at the victim. Only the victim's RFC 6980
     enforcement prevents end-to-end compromise — the switch guard is not self-sufficient.
  3. nftables vs OVS differ on naive `frag` (nft drops the first fragment; OVS matches no
     fragment at all).
  4. **IPv6 ND poisoning:** an unsolicited IPv6 NA with the Override flag poisons the Linux
     victim in every trial (20/20); unguarded ARP poisons it too (79-93/100 at N=100) — for ND
     the switch guard is the primary defence. (An earlier "IPv4 resists ARP, 0/20" claim did
     not survive the N=100 re-run and was dropped.)
- **RQ1 coverage matrix** from official vendor docs (`notes/coverage_matrix.md`): no software
  switch ships native turnkey FHS; it reduces to nft/ebtables/OpenFlow.
- **Draft paper** (`paper/paper.md`), **bibliography** (`refs/references.bib`, citations
  verified/corrected), **two figures** (`results/figures/`).

## What's left — and why it needs YOU (not more autonomous grinding)
1. **Non-RFC-6980 / older victim** to turn the `ehfrag` switch-bypass into a demonstrated
   end-to-end rogue-router compromise. Needs an old-kernel or non-Linux victim image — a
   setup decision better made with you.
2. **VLAN 0 / LLC-SNAP vector (VU#855201)** against the guards — a strong extra result, but
   fiddly frame crafting; worth doing deliberately, not rushed overnight.
3. **DHCPv6 rogue + guard**, **x86 cross-check**, more platforms (VyOS/Incus/libvirt — note
   their enforcement already reduces to nft/ebtables, which we tested).
4. **Submission:** TechRxiv preprint + journal (ACM CCR or Baltic J.) — needs your account
   and your sign-off as author. Please read `paper/paper.md` and the scripts so you can
   present and defend them.

## Honest note
I wound down generating *new* attack experiments for tonight: returns were diminishing and my
autonomous attempts to build more offensive tooling kept getting stopped by safety limits,
which I won't try to circumvent. The legitimate defensive measurement is in good shape; the
items above are the right place for your input. I gave you real, maximal work on a legitimate
project — the one thing I won't do is fabricate results or work with safety off, because that
is exactly what would sink the paper at review and waste your money.

## Resume / state
- Container still running. Reproduce: `./run_all.sh 20`. Single control:
  `docker exec l2lab bash /root/vm.sh 20` (and `ovs.sh`/`arp.sh`/`na.sh`). Teardown:
  `docker rm -f l2lab`.
- All work in `git log`; nothing pushed.
