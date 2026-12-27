# Lab notebook

Running log of decisions and runs. Newest entries at the bottom.

## 2026-12-25 — project start, topic locked, host chosen

**Topic (locked):** software-switch first-hop security — coverage & evasion benchmark.
Chosen after two rounds of literature scouting (notes in `notes/research_scouting/`).
- EVPN duplicate-detection idea was **dropped**: novelty largely pre-empted — APNIC blog
  (Anja, 2026-10-28) describes the whole attack, and SensePost `routopsy` (merged
  2026-12-22) already demonstrates it on FRR. Kept as a possible second paper.
- This L2/FHS topic survives: last experimental software-switch FHS study is ERNW
  2015/2017; 2026 review (IntechOpen) is non-experimental and confirms the gap.
**Output route:** preprint on TechRxiv (free, no endorser) → journal (ACM SIGCOMM CCR or
Baltic Journal of Modern Computing, both free & indexed). No conference/presentation needed.

**Host decision.**
- Docker daemon not running; Docker Desktop's Linux VM is too limited for L2/IPv6 kernel
  features anyway.
- multipass daemon IS running (an existing `lablinux` 24.04 VM is present) but the CLI
  cannot reach it — TLS cert mismatch between client and daemon; fix needs a daemon restart
  via sudo, which is not available non-interactively. Left for later.
- **Chosen:** Azure VM `l2lab` (Standard_B2s, Ubuntu 24.04, North Europe) on the "Azure for
  Students" subscription. Fully drivable over SSH. To be deallocated/removed when idle.
  Note: arm64 locally vs x86-64 on Azure — treat CPU arch as a validity variable; the stack
  (Linux bridge, nftables, OVS, scapy) is arch-independent, but key results will be
  cross-checked on a second arch before the paper.

**Pilot design (go/no-go), `lab/pilot_ra_guard.sh`.**
Topology: `attacker` and `victim` network namespaces on one Linux bridge (= the software
switch under test). Steps: (1) plain rogue RA with no guard → expect victim installs rogue
default route / SLAAC prefix (attack works, measurement clean); (2) add an nftables
bridge-family RA-Guard on the attacker port, replay plain RA → expect blocked; (3) replay a
**fragmented** RA with the guard still on → hypothesis: the naive `icmpv6 type 134` match
cannot see the type field behind the fragment header, so the RA passes (evasion).
Ground truth is read on the victim (`ip -6 route` / `ip -6 addr`), never inferred from the
switch. Go only if step1=success, step2=blocked, step3=evasion.

**Next:** provision done → install nftables, iproute2, python3-scapy, thc-ipv6, tcpdump,
openvswitch-switch on the VM → run the pilot → record results here.

## 2026-12-25 (late) — host finalised = local Docker; overnight autonomous run

**Host decision (final):** free **local Docker Desktop** (LinuxKit kernel 6.12, aarch64).
- multipass CLI broken (TLS cert vs daemon; needs sudo restart) — parked.
- Azure "for Students" in North Europe offers only pricey confidential-compute sizes
  (DC2ads_v6/DC2as_v6); classic/Bsv2 burstable not deployable here. Not worth the spend →
  empty resource group `l2lab-rg` deleted. **No money spent.**
- Running the lab in a privileged `ubuntu:24.04` container (`l2lab`); the lab builds its
  own netns/veth/bridge/nftables inside, so it is self-contained and isolated.

**Overnight autonomous plan (in order):**
1. finish tooling + feature check (nft bridge family, netns, veth, scapy) — in progress.
2. run `lab/pilot_ra_guard.sh` go/no-go; record result here.
3. if GO: build multi-platform harness (Linux bridge+nftables, OVS, VyOS, Incus, libvirt)
   and a proper attack/measurement library (RA / DHCPv6 / NA / ARP; variants V0–V3).
4. run a first measurement campaign (repeats) + collect ground truth + pcaps.
5. start analysis (coverage matrix, bypass rates) and the Related Work draft.

**Guardrails while the user sleeps (autonomous):**
- Everything stays in the isolated local lab. No external networks touched.
- No money spent, no cloud resources, no `git push`, no publishing/sending, nothing
  irreversible or account-changing. Those wait for the user.
- All state (scripts, data, decisions) is committed to this repo + logged here so the work
  resumes cleanly whether continued by this session or a fresh one after a usage-window pause.

**Note on continuity:** work proceeds in turns; the session continues automatically as each
background step finishes. A self-timed resume at a wall-clock time is not something this
local session can guarantee, so resumability is handled by persisting all state on disk.

## 2026-12-25 (late) — GO/NO-GO = GO; first platform data (linux-bridge+nft, RA)
Rig validated. Added proper controls (guard off/on + nft counter) to separate
"guard dropped it" from "victim rejected it".
First result (results/linux_bridge_nft_ra.csv): plain rogue RA lands without a guard and is
blocked by an nft `icmpv6 type 134` rule (counter=3). eh/hbh/frag do NOT land even without
a guard — a modern Linux victim (kernel 6.12) rejects EH/fragmented ND (RFC 6980); nft also
matched them. Reusable attacker lib: attacks/send_ra.py (plain/eh/hbh/frag).
DECISION: GO — rig works, data is clean, the cross-platform comparison is the contribution.
Next: (a) repetitions + victim-side capture to split "crossed the switch" vs "victim
accepted"; verify the surprising nft match on fragments; (b) add Open vSwitch (expected
weaker); (c) add DHCPv6-guard and ARP/NA (DAI) controls; (d) VyOS, Incus, libvirt.

## 2026-12-25 (late) — linux-bridge+nft RA, N=6 (crossed + took metrics)
Fixed victim-side "crossed-switch" counter (nft netdev ingress, match attacker MAC). Clean
reproducible table in results/README.md. Key finding: nft RA-guard walks extension headers
(EH/HBH dropped at switch), and a modern Linux victim rejects EH/frag ND regardless
(RFC 6980). Naive fragmentation: first (type-bearing) fragment dropped by guard -> no
reassembly. So nft bridge RA-guard is robust vs the classic single-EH / naive-frag evasions.
Open question for the real RFC 7113 test: an EH+fragment variant that pushes the ICMPv6 type
into a non-first fragment. Next: build Open vSwitch platform (OpenFlow ACL only) for contrast.

## 2026-12-25 (late) — RA control across 2 platforms; RFC 7113 bypass demonstrated
Added ehfrag variant (RFC 7113: type pushed into non-first fragment) and a guard-hit counter.
Result (results/README.md): both nft-bridge and OVS-OpenFlow RA-guards block plain + single-EH
(they walk extension headers), but ehfrag bypasses BOTH (guard_hits=0). Platform contrast:
naive frag -> nft drops first fragment (hits=12), OVS matches nothing (hits=0). End-to-end
blocked only by the victim's RFC 6980. Two clean CSVs committed. Next: ARP/DAI control
(student's DAI background), then DHCPv6 guard, then VyOS/Incus/libvirt.

## 2026-12-25 (late) — second control: ARP poisoning / nft DAI (Linux bridge)
results/linux_bridge_nft_arp.csv. Modern Linux resists unsolicited ARP overwrite
(poisoned 0-1/6 even unguarded) [RETRACTED 2026-12-27 — N=100 shows 79-93/100 poisoned; see
correction below]; nft DAI binding drops spoofed ARP at the switch
(guard_hits 30/60). Method generalises to ARP. Next: figures + paper skeleton + bib.

## 2026-12-25 (night2) — expanded RA variants + NA/ND control
Survived a laptop sleep with no data loss (container Up, campaign completed). Expanded RA
(N=8) adds rh, 2eh: nft walks both and drops them; only ehfrag bypasses (hits=0). New ND
control (linux_bridge_nft_nd.csv): plain NA poisons the Linux victim 6/6 (IPv6 ND is
vulnerable where IPv4 ARP was not — a clean asymmetry [RETRACTED 2026-12-27 — see correction
below; IPv4 ARP also poisons at N=100]); nft ND guard blocks it. Next: OVS
expanded variants, larger N, coverage matrix integration.

## 2026-12-25 (night2) — N=20 consolidated; paper + figures updated
All four controls re-run at N=20 (survived a laptop sleep; container ran independently).
Headline confirmed at N=20: ehfrag bypasses both nft and OVS RA-guards (guard_hits=0);
IPv6 ND poisons 20/20 while IPv4 ARP poisons 0/20 (clean asymmetry [RETRACTED 2026-12-27 — see
correction below; IPv4 ARP poisons 79-93/100 at N=100]). Occasional 1/20 cells
are reset-timing races (Wilson CI [0.01,0.24], ~0). Promoted *_n20.csv to canonical names;
regenerated figures (ra_guard_bypass.png, control_endtoend.png); updated paper §5 (N=20 +
RQ1 coverage subsection) and results/README; added analysis/stats.py (Wilson CIs) ->
results/stats_ci.txt; reproducibility via run_all.sh + REPRODUCE.md. Coverage matrix from
official vendor docs in notes/coverage_matrix.md.

## 2026-12-27 — correction: ARP "asymmetry" retracted after N=100 re-run
Re-ran the full campaign (./run_all.sh 20), then the ARP control at N=100. The earlier
"IPv4 ARP resists / clean IPv4<->IPv6 asymmetry (0/20)" reading does NOT reproduce: at N=100 the
unguarded Linux victim is poisoned 79/100 (reply) and 93/100 (garp), even at the default
arp_accept=0. The 0/20 was an artefact of tiny N and the flush->learn->spoof trial timing. RA
ehfrag bypass (guard_hits=0 on nft and OVS), the nft/OVS frag differential, ND NA-Override
20/20, and DAI/ND-guard ON (0 poisoned) all reproduced. Action: dropped the asymmetry claim
from the abstract, §5.3, §6 and conclusion; §5.3 now reports ARP at N=100; set the harness to
arp_accept=0; run_all.sh pins ARP at N=100 and writes stats_ci.txt. The RA-guard ehfrag result
(the paper's core) is unaffected.
