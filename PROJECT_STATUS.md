# Project status

Documentation review against local commit `2acf9db`, 27–28 December 2026.

## Current artifact
This is a research prototype with committed aggregate measurements and a draft manuscript.
It can be presented as work performed to date, with the limitations below. The full original
research plan is not complete, and publication readiness has not been established.

## Implemented and recorded
- An isolated Docker/network-namespace lab and Python/shell measurement scripts.
- RA Guard campaigns on Linux bridge/nftables and Open vSwitch/OpenFlow: seven variants,
  guard off/on, 20 trials per cell (560 trials in the committed RA CSVs).
- An ARP campaign against a static gateway-IP filter: two variants, guard off/on,
  100 trials per cell (400 trials).
- An NA/ND campaign: two variants, guard off/on, 20 trials per cell (80 trials).
- Four aggregate CSVs (1,040 recorded trials), confidence intervals, two figures,
  a frame-reassembly summary, a lab notebook, and a manuscript draft.
- A documentation-based coverage review of additional platforms; these are not additional
  experimental platforms.

## Findings supported by the recorded measurements
The tested `ehfrag` RA variant crosses both tested guards with zero guard matches;
the recorded modern Linux victim does not install rogue RA state for that variant.
Unguarded ARP poisoning is recorded in 79/100 reply and 93/100 gratuitous-ARP trials.
Unguarded NA poisoning is recorded in 20/20 trials per variant. With the tested ARP/ND
filters enabled, no cache poisoning is recorded. These claims apply to this setup.

## Open checks before submission
- The previous packet review found Hop Limit 64 in non-plain RA variants versus 255 in
  the plain variant. No corrected campaign is recorded. Endpoint rejection cannot yet
  be attributed solely to RFC 6980; validate packet fields before interpreting it.
- The author should independently rerun the documented setup and retain per-trial evidence.
  The documentation review did not rerun any network experiment.
- Explain isolated nonzero ingress counts using packet captures; the source-MAC counter
  alone cannot identify test packets. Validate gateway learning and command failures.
- Assess timing, fixed trial order and dependence between repeated trials. Raising N does
  not by itself resolve a systematic measurement problem.
- Verify literature, novelty, cited standards and product-coverage claims against sources.
  This review checked local consistency, not external factual accuracy.
- The concise AI disclosure is included in the README, manuscript and submission notes.
  Add specific personal contributions only for tasks the author can substantiate.
- The intended use is an independent research project for a CV, job applications and
  master's applications. A journal or conference submission is a separate future step.
  The repository is local; no publication URL or archive DOI is established here.

## Future scope, not completed work
Direct VyOS/Incus/libvirt tests; DHCPv6 Guard; VLAN 0/LLC-SNAP; x86 replication;
CPU/configuration-cost measurements; hardened-configuration comparison (RQ3);
an endpoint that accepts fragmented ND; and an evasion campaign against the ND guard.

## Authorship and tools
Ayaz Zeynalov is the named author. Claude (Anthropic) assisted with experimental scripts, processing results, and preparing the report. I take responsibility for the project and its conclusions.
Codex assisted with documentation review and editing on 27–28 December 2026.
This review checked documentation against saved data; it did not rerun network experiments.

## Text editing
Report text was edited for clarity and consistency. The `remove-ai-marks` service was
unreachable, so no Layer A/container cleaning or Layer B watermark-reduction pass was
performed. No claim about watermark removal or detector results is made.
