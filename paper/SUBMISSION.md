# Submission package

Front matter, required statements, and a venue plan for the paper in `paper.md`.
Everything here is a DRAFT for the author (Ayaz Zeynalov) to review, edit and own.

## Front matter
- **Title:** Does the Switch Still Guard? A Reproducible Benchmark of First-Hop Security and
  Evasion on Software Switches.
- **Author:** Ayaz Zeynalov, Tallinn University of Technology (TalTech), Estonia.
- **Corresponding email:** (author to fill — use your TalTech address).
- **Keywords:** IPv6 first-hop security; RA Guard; RFC 7113; RFC 6980; Dynamic ARP Inspection;
  neighbor discovery; nftables; Open vSwitch; software switches; reproducible measurement.
- **Abstract:** see `paper.md` (copy verbatim at submission).

## AI-use disclosure (draft — required by Springer/IFIP; put in Acknowledgements)
> During this work the author used an AI assistant (Anthropic Claude, via Claude Code) for
> laboratory automation, Python/shell scripting of the test harness, data tabulation, figure
> generation, and drafting assistance. The author conceived the study, chose the research
> questions and methodology, verified every result against the raw data, interpreted the
> findings, and takes full responsibility for the content. No text was submitted without the
> author's review. Dates of AI assistance: December 2026.

(Check the target venue's exact wording requirement before submission; Springer requires the
extent and purpose of AI use to be declared and prohibits listing AI as an author.)

## Ethics statement (draft)
> All experiments were performed in a self-contained virtual laboratory (Linux network
> namespaces inside a single container) with no connection to any production or third-party
> network. The attacker, victim and gateway are synthetic hosts created by the published
> scripts. The work evaluates the efficacy of defensive controls; it introduces no new
> vulnerability. The `ehfrag` bypass is an instance of the evasion class already documented in
> RFC 7113 (2014) applied to a naïvely written nftables/OpenFlow RA-guard rule, not a new
> product vulnerability, so no coordinated vendor disclosure was required; the fragment-handling
> differences observed are consistent with documented classifier behaviour. The author will
> note, in the paper, the standard mitigations (full extension-header parsing / fragment
> reassembly on the guard, RFC 6980 enforcement on endpoints).

## Artifact-availability statement (draft)
> The lab, attack/measurement scripts, configurations, raw CSVs and figures are available at
> <GITHUB URL — author to create> and archived at <ZENODO DOI — author to mint>, under the
> CC BY 4.0 licence. `REPRODUCE.md` brings up the lab and `./run_all.sh 20` regenerates all
> results and figures.

## Venue plan
1. **Preprint now:** TechRxiv (free, no endorser needed, DOI in ~4 days). Cite on CV as
   "[Preprint], under review", never as peer-reviewed.
2. **Journal (pick one, both free + indexed):**
   - **ACM SIGCOMM Computer Communication Review (CCR)** — measurement-friendly, artifact
     norm, DBLP/Scopus, ~10-week review, no APC. Best fit for a reproducible measurement + tool.
   - **Baltic Journal of Modern Computing** — free for EU/Estonian authors, Scopus+WoS-ESCI+
     DBLP+DOAJ; lower prestige but zero cost and local.
   - (Avoid Security & Communication Networks — dropped from Scopus.)
3. Mint the Zenodo DOI from the GitHub repo before submission; put it in the artifact statement.

## Pre-submission checklist
- [ ] Author reads `paper.md` and every script; can explain and defend the methodology.
- [ ] Fill corresponding email + GitHub/Zenodo URLs.
- [ ] Re-run `./run_all.sh 20` on a clean checkout; confirm the tables match `results/`.
- [ ] Read in full the two sources currently flagged abstract-only in the lab notes.
- [ ] (Optional, strengthens the paper) add the non-RFC-6980 victim and VLAN 0/LLC-SNAP
      experiments the author decided to run with supervision.
- [ ] Format to the venue template (LNCS for a workshop; CCR/journal template otherwise).
- [ ] Add the AI-use, ethics and artifact statements above.

## Short cover note (draft, for a journal)
> We submit a reproducible measurement study of first-hop security on software switches. We
> show that modern nftables- and Open vSwitch-based RA guards resist the classic single
> extension-header evasion but are bypassed by an RFC 7113 extension-header-plus-fragmentation
> packet, and that endpoint RFC 6980 enforcement is the only remaining backstop. We show that
> an unsolicited IPv6 Neighbor Advertisement with the Override flag poisons a current Linux host
> in every trial, so the (equally bypassable) switch-side ND guard is load-bearing, and release
> a lab and one-command reproduction. We believe this updates a decade-old picture of software-switch
> FHS and is of practical interest to operators of virtualised and container networks.
