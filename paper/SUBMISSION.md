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

## AI-use disclosure
> Claude (Anthropic) assisted with experimental scripts, processing results, and preparing the report. I take responsibility for the project and its conclusions.

Codex assisted with documentation review and editing on 27–28 December 2026.
The statement does not claim independent verification of every result. Check the recipient's
disclosure requirements before submission.

## Ethics statement (draft)
> Experiments were performed in a virtual laboratory using network namespaces inside a
> container. The experimental hosts and switches were created by the lab scripts; production
> and third-party systems were outside the experimental topology. The work evaluates defensive
> filtering rules. The fragmentation evasion is based on the class described in RFC 7113;
> the current evidence does not establish a new product vulnerability.

Before submission, verify isolation, the scope of any disclosure obligations and the cited
standards. This documentation review did not certify those points.

## Artifact-availability statement (draft)
> On publication, the lab, scripts, configurations, aggregate CSVs and figures will be available at
> <GITHUB URL — author to create> and archived at <ZENODO DOI — author to mint>, under the
> repository licence (confirm archive terms before release). `REPRODUCE.md` brings up the lab and `./run_all.sh 20` regenerates all
> results and figures.

## Submission route (not yet selected)
Earlier project notes considered TechRxiv, ACM SIGCOMM Computer Communication Review and
the Baltic Journal of Modern Computing. No route has been selected or verified by this
documentation review. Check the recipient's current scope, format, fees, authorship and
AI-disclosure requirements before submission. A preprint should be labelled as a preprint;
"under review" applies only after an actual review submission.

## Pre-submission checklist
- [ ] Author reads `paper.md` and every script; can explain and defend the methodology.
- [ ] Fill corresponding email + GitHub/Zenodo URLs.
- [ ] Resolve the RA packet-validity issue in `../PROJECT_STATUS.md` before relying on endpoint-rejection claims.
- [ ] Re-run the documented campaigns on a clean checkout and retain per-trial evidence.
- [ ] Read in full the two sources currently flagged abstract-only in the lab notes.
- [ ] (Optional, strengthens the paper) add the non-RFC-6980 victim and VLAN 0/LLC-SNAP
      experiments the author decided to run with supervision.
- [ ] Format to the venue template (LNCS for a workshop; CCR/journal template otherwise).
- [ ] Add the AI-use, ethics and artifact statements above.

## Short cover note (draft, for a journal)
> We submit a reproducible measurement study of first-hop security on software switches. We
> show that modern nftables- and Open vSwitch-based RA guards resist the classic single
> extension-header evasion but are bypassed by an RFC 7113 extension-header-plus-fragmentation
> packet in the recorded trials. The endpoint does not install rogue RA state, but packet
> validity needs further validation before attributing that outcome to a specific defence. We show that
> an unsolicited IPv6 Neighbor Advertisement with the Override flag poisons a current Linux host
> in every trial, while the tested ND guard prevents recorded poisoning. We provide
> a lab and one-command reproduction. We believe this updates a decade-old picture of software-switch
> FHS and is of practical interest to operators of virtualised and container networks.
