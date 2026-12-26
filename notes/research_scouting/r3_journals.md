# R3 — Journals + preprint route for a 3rd-yr BSc first empirical network-security measurement paper (EVPN-VXLAN cross-implementation). Date 2026-12-25.
Labels: [O] official page read; [S] secondary/aggregator; [D] my derivation. Student is in Estonia (EU).

## PART 1 — PREPRINT ROUTE
### arXiv (info.arxiv.org) [O]
- Endorsement required before FIRST submission to arXiv or to a new category (since 2004). [O help/endorsement]
- 2026 TIGHTENING (blog 2026-01-21, applies to ALL sections): institutional email NO LONGER qualifies alone; automatic endorsement now needs institutional email AND a prior paper already accepted in that endorsement domain. New submitter with no prior arXiv paper in the domain => needs a PERSONAL endorser regardless of email. [O endorsement page + S CASRAI/blog]
- Personal endorsement mechanics: start submission, pick category (cs.CR / cs.NI), get email with a code/link to send to an endorser. Endorser must have authored papers in that domain submitted 3 months–5 yrs ago and hold active positive endorsement. >=1 positive endorsement per category. arXiv staff do NOT endorse. [O]
- Rate limit (AI-slop response): max 2 new submissions / calendar month, max 3 active at once. [S THE/socket]
- CS review/survey papers now restricted (must have passed peer review) — our paper is EMPIRICAL, unaffected. [S blog]
- Timing: cs typically posts next business day if submitted before deadline; moderation can hold/ reclassify. [S]
- Licenses offered: CC BY 4.0; CC BY-SA 4.0; CC BY-NC-SA 4.0; CC BY-NC-ND 4.0; arXiv.org perpetual non-exclusive license 1.0; CC0. Choice is irrevocable; no default. [O help/license]
- => PRACTICAL: student almost certainly needs a personal endorser (supervisor / any faculty who posted in cs.CR or cs.NI in last 5 yrs). CC BY recommended for max reuse + journal compatibility.

### TechRxiv (techrxiv.figshare.com, IEEE) [O FAQ]
- FREE for authors and readers. NO endorsement requirement. [O] <= big advantage over arXiv for a student with no endorser.
- DOI assigned; indexed by Crossref, Google Scholar, third-party. Screened (not peer-reviewed). English; scope EE/CS/tech. No standalone datasets/code. Only the author may submit. [O]
- Posted typically within ~4 business days. Can post regardless of target journal (author must check journal policy). Licenses CC BY / CC BY-SA / CC BY-NC-SA / CC0. Withdrawal = marked "withdrawn", not deleted. [O]

### Citing a preprint honestly on a CV
- Form: Authors, Title, "arXiv:YYMM.NNNNvX [cs.CR]" or TechRxiv DOI, tag "[Preprint]", then "Under review at <venue>, submitted <month year>". [O arxiv refs + S guides]
- "Under review" = submitted, awaiting venue decision. Do NOT call a preprint peer-reviewed. On acceptance, cite the published version (with DOI) instead. [S Dartmouth/Springer/CASRAI]

### Dual submission (preprint already on arXiv/TechRxiv) — do target journals allow it?
- Elsevier (Computers & Security, JNCA): YES. Preprint may be shared "anywhere at any time"; encourage linking preprint→DOI on publication; don't enhance preprint to look like final; society/double-anon titles differ (C&S & JNCA are single-blind, fine). [O elsevier sharing policy]
- IEEE (Access): YES. Preprints allowed on arXiv.org/TechRxiv.org; "IEEE does not consider this to be a form of prior publication." After acceptance replace with full citation+DOI (or accepted version + DOI + © notice); remove from non-approved servers. [O IEEE post-publication policy]
- MDPI (Future Internet/JCP/etc.): YES (runs Preprints.org); CC BY. [S]
- ACM (DTRAP, CCR): YES, ACM author rights allow preprint + accepted version posting. [S]
- SpringerOpen (EURASIP JIS) / Springer (IJIS): YES, self-archiving of submitted/accepted version allowed. [S]
- Oxford (J. Cybersecurity, fully OA): YES, preprint posting permitted. [S]
- BOTTOM LINE: none of the target venues treats an arXiv/TechRxiv preprint as prior publication. Safe to preprint first.

## PART 2 — JOURNALS (APC figures are per-currency; Elsevier cols = USD/EUR/GBP/JPY [D order])
### Computers & Security (COSE), Elsevier, ISSN 0167-4048
- OFFICIAL journal of IFIP TC11 since 1983. [O ifiptc11.org]
- Model: HYBRID OA. Gold APC = USD 3,310 / EUR 3,020 / GBP 2,650 / JPY 431,070 [O Elsevier APC price list xlsx]. Subscription track = $0 (no APC) — can publish free + green-OA preprint.
- IF 6.8 (and 5-yr 6.8). [O shop.elsevier.com]. Scopus/WoS/DBLP indexed [S/known]. JCR quartile Q1 security [S].
- Scope: IT/network security; EXCLUDES cryptology (since 2006) and AI/ML-applied-to-security + security-of-AI/ML. EVPN measurement = in scope. [O/S]
- Decision time: UNKNOWN official (typically slow, several months). Reputable. [D]

### Journal of Network and Computer Applications (JNCA), Elsevier, ISSN 1084-8045
- HYBRID OA. Gold APC = USD 3,080 / EUR 2,810 / GBP 2,470 / JPY 401,110 [O Elsevier xlsx]. Subscription track $0.
- IF 7.7 (5-yr 8.2). [O shop]. Scopus/WoS/DBLP [S]. Scope: networks/distributed systems/applications + security. Decision time UNKNOWN. Reputable (Q1). [D]

### International Journal of Information Security (IJIS), Springer, ISSN 1615-5262
- Became FULLY OA on 2026-01-01; submissions from 2025-08-05 pay an APC if accepted (unless waiver). So NO free track anymore. [S cqvip]
- APC exact figure UNKNOWN official (Springer page blocked; fully-OA Springer ~USD 2,990–3,490 typical [D]).
- IF: conflicting — ~2.0 (cqvip 2025) vs unreliable 7.48 (scijournal). Mark UNKNOWN/≈2 [S]. Scopus/DBLP indexed [S]. Decision time UNKNOWN (aggregator figures implausible). Reputable but now APC-gated.

### IEEE Access, ISSN 2169-3536
- APC = USD 2,160 (+ local taxes) [O ieeeaccess.ieee.org/about/article-processing-charges]. 5% IEEE-member / 20% society-member discount; NOT for students. (Brief's "~$1,995" is OUTDATED.)
- Submission→publication 4–6 weeks [O about]. Binary (accept/reject+feedback) peer review [O]. Scope explicitly welcomes measurement/experiments/negative results, multidisciplinary [O].
- Indexed SCIE(Clarivate), Scopus, WoS, JCR Sci Ed, Ei Compendex [O bibliometrics]. IF 3.6 (2024 JCR per IEEE) / page shows 4.2; CiteScore 9.0. JCR quartile UNKNOWN official [S ~Q1/Q2]. Reputable (mega-journal; high volume).

### MDPI journals (all: CHF, also EUR/USD/GBP/JPY/CAD; +VAT) [O apc pages]
- Future Internet: APC CHF 1,800; IF 4.6; CiteScore 10.0. DOAJ-listed (confirmed API), Scopus/WoS-ESCI. [O/S]
- J. Cybersecurity and Privacy (JCP): APC CHF 1,200; IF 3.8; CiteScore 8.8. DOAJ-listed. Best topical fit of MDPI set. [O/S]
- Sensors: APC CHF 2,600; DOAJ-listed. [O]
- Electronics: APC CHF 2,400; DOAJ via title (e-ISSN 2079-9292). [O apc / S DOAJ]
- Applied Sciences: APC CHF 2,400; DOAJ-listed. [O]
- Reputational debate (HONEST, both sides): CRITICS — Oviedo-García 2021 (Research Evaluation) scored MDPI on predatory criteria, very high self-citation (paper later RETRACTED & replaced 2023 with softened wording); Crosetto: special-issue explosion (36k→167k pubs 2017–20); Hanson "uniquely high impact inflation"; Swiss SNSF won't fund MDPI special issues. DEFENCE — MDPI rebuts methodology; special issues used by Hindawi/Frontiers/Springer too; THE 2025 "no substantial evidence, only opinions/anecdotes"; DOAJ+Scopus+WoS+COPE member. VERDICT: legitimate/indexed, NOT predatory, but prestige is contested; pick the journal (JCP/Future Internet fine), submit to a regular issue (not a dubious special issue), avoid guest-editor spam. [S arxiv 2411.08051, RetractionWatch, THE]

### Baltic Journal of Modern Computing (BJMC), Univ. of Latvia, Gold OA quarterly
- FEE: EUR 1,000 ONLY for authors OUTSIDE EU/EFTA/NATO/Ukraine. => FREE for an author in Estonia (EU). Waiver for editors/reviewers. [O for-authors/instructions]
- Indexed: WoS Core Collection ESCI (since 2015), SCOPUS (since 2019), EBSCO, ProQuest, DOAJ, Google Scholar, DRJI, Open J-Gate, dblp. [O abstracting-indexing]
- Scopus CiteScore rank 2025 ~#174/241, 28th pct, Q3. Scope: CS/SE/IT/IS/computer eng (+related). [O]
- VERDICT: reputable, low-/no-cost for EU, properly indexed. Lower prestige (Q3) but a genuinely free, Scopus+WoS+DBLP home. STRONG for this student.

### ACM SIGCOMM Computer Communication Review (CCR) [O ccronline]
- 4 types: short technical (<=6 two-col pp), REPEATABLE technical (NO page limit if artifacts to replicate results + reproduce appendix provided; "acceptance bar increases with pages"), education, editorial notes (not peer-reviewed).
- NO submission/publication fee stated. Review ~8–10 weeks. [O]. DBLP/Scopus indexed, ACM DL. [S]
- VERDICT: excellent fit for a reproducible cross-implementation measurement with a released tool; cheap/free; fast-ish; respected in networking. Editorial-style, lighter than a full journal but citable.

### Security and Communication Networks (Hindawi/Wiley), ISSN 1939-0122/1939-0114
- Scopus DISCONTINUED (last coverage 2023) [S aggregator]; DBLP indexing PAUSED/reeval [S]; part of Hindawi portfolio hit by the mass-retraction wave; low 2025 output. APC historically ~$2,000.
- VERDICT: AVOID for a reputation-sensitive first paper. [S — verify on Scopus Sources before any use]

### EURASIP Journal on Information Security (SpringerOpen), e-ISSN 2510-523X
- Fully OA (CC BY / CC BY-NC-ND). APC = GBP 1,090 / USD 1,590 / EUR 1,290 [S DOAJ API]. No DOAJ seal. IF ~2.1 (2024) [S]. Scopus/DOAJ/DBLP. Scope: info/network/multimedia security. Decision time UNKNOWN. Reputable, mid-tier, lower APC than most. 

### Journal of Cybersecurity (Oxford), e-ISSN 2057-2093
- Fully OA. APC = USD 1,994 (waiver policy; LMIC discount; 20% society) [S DOAJ API; O OUP page confirms waivers]. No DOAJ seal. IF 4.4, CiteScore 6.1 (2025) [O]. Licenses CC BY/CC BY-NC/CC BY-NC-ND. Scope interdisciplinary (leans policy/human-factors/social-science) — a pure measurement paper is a weaker fit. Reputable/selective.

### ACM Digital Threats: Research and Practice (DTRAP)
- Scope: real-world digital threats, reproducible results; rigor (internal/external validity, containment, transparency); security-posture measurement, threat-landscape. EXPLICITLY prefers real-world threats over "laboratory models of potential threats" => a pure lab EVPN study is a BORDERLINE fit; frame around real attack relevance. [O/S SEI+ACM]
- ACM fully OA since 2026-01-01. Journal APC list USD 1,800 / member 1,300; 2026 temporary subsidy reportedly ~$950/$1,450 [S unconfirmed]; $0 if author's institution is in ACM Open; geographic waivers. [S acm.org]
- Reputable (ACM). Indexed Scopus/DBLP.

### Diamond OA (no APC, no paywall)
- Journal of Systems Research (JSys), eScholarship/UC, diamond OA, NO APC, CC BY-NC, double-blind + public reviews, reviews within 6 weeks, MANDATORY artifact evaluation for tool/solution papers. Scope = all computer systems (incl. security/networking). [O eScholarship]. Indexing: DBLP yes [S]; Scopus/WoS likely NOT yet — weaker for "indexed" box. Good truly-free option; fits a tool-release paper.
- BJMC is effectively diamond for EU authors (see above) AND is Scopus+WoS+DBLP indexed — better "indexed" story than JSys.
- (Adjunct) Journal of Open Source Software (JOSS): diamond OA, DOAJ-listed — publish the measurement TOOL there for a free, citable software DOI alongside the paper. [S]

## PART 3 — CALIBRATION EXAMPLES (verified via Crossref)
1. [ACHIEVABLE BAR] "Empirical Performance Analysis of WireGuard vs. OpenVPN in Cloud and Virtualised Environments Under Simulated Network Conditions", MDPI *Computers*, 2025, 4 authors. DOI 10.3390/computers14080326. Depth: 2 implementations, Azure + VMware testbeds, simulated latency/loss, metrics throughput/latency/jitter/packet-loss. Small team, mid-tier journal — mirrors the student's cross-implementation design closely.
2. [ARTIFACT/REPRO BAR] "Post-Quantum Migration Overhead Across TLS 1.3, IPsec/IKEv2, WireGuard and Ledger Signatures", MDPI *Computers*, 2025. DOI 10.3390/computers15120892. Cross-protocol measured-and-modelled study.
3. [DEEP BAR] "From the Beginning: Key Transitions in the First 15 Years of DNSSEC", IEEE Trans. Network & Service Management, 2022, 4 authors. DOI 10.1109/TNSM.2022.3195406. Depth: 15 yrs (2005–2020) longitudinal large-scale measurement — the high end.
4. [LARGE-SCALE/ARTIFACT BAR] "Do CAA, CT, and DANE Interlink in Certificate Deployments? A Web PKI Measurement Study", TMA 2024 (IEEE), 5 authors. DOI 10.23919/TMA62044.2024.10559089. Depth: ~4M Tranco domains, cross-standard measurement.
- Scope-anchor (survey, not empirical): "A Comprehensive Survey of Recent Internet Measurement Techniques for Cyber Security", Computers & Security 128 (2023) 103123. DOI 10.1016/j.cose.2023.103123 — proves measurement is in C&S scope.
- CCR artifact norm: "The Dagstuhl beginners guide to reproducibility for experimental networking research", CCR 2019, DOI 10.1145/3314212.3314217 — the reproducibility bar CCR expects.
- READ: journal measurement papers tend to be small-team, 2–5 implementations/protocols, a controlled testbed OR a large scan, released code/dataset increasingly expected. A workshop short paper (e.g., WNDSS 10pp) can be 1 testbed + 1 scenario; a JOURNAL wants broader coverage (multiple implementations, repetitions, a released artifact, threat framing).

## PART 4 — RANKED TOP 5 (first paper, measurement, low budget, decision in months, reputable+indexed)
1. ACM SIGCOMM CCR (repeatable technical paper) — free, artifact-friendly (no page limit w/ artifacts), ~10-wk reviews, respected networking venue, DBLP/Scopus. Best match to a reproducible cross-implementation measurement + tool.
2. IEEE Access — fast (4–6 wks), measurement-friendly, SCIE/Scopus/WoS, IF 3.6. Cost: USD 2,160 (the only real downside; needs funding/waiver).
3. Baltic Journal of Modern Computing — FREE for EU/Estonia, Scopus+WoS-ESCI+DOAJ+DBLP. Lower prestige (Q3) but zero cost + proper indexing; local (Estonia) fit.
4. MDPI Journal of Cybersecurity and Privacy — CHF 1,200, DOAJ/Scopus/WoS, IF 3.8, fast; pick a regular issue; manage the MDPI prestige caveat.
5. Computers & Security (COSE) — top reputation (IFIP TC11, IF 6.8), HYBRID so $0 via subscription track + green preprint; but slow and a high bar for a first paper (stretch goal). [EURASIP JIS USD 1,590 is the honorable mention / cheaper Springer OA.]
- AVOID: Security and Communication Networks (Scopus-discontinued, DBLP-paused, Hindawi retraction cloud).

### PREPRINT-FIRST PLAN
1. Finish paper + release tool (GitHub + archive to Zenodo for a DOI); choose CC BY.
2. Post preprint NOW: TechRxiv (no endorser needed, free, DOI in ~4 days) — or arXiv cs.CR/cs.NI if a faculty endorser is available (2026 rules require one for a first submission). Put the TechRxiv/arXiv DOI on the CV as "[Preprint], under review".
3. Submit the SAME paper to the chosen journal (all listed venues allow a prior preprint; add the published DOI to the preprint on acceptance).
4. Budget reality: if $0 — target CCR or BJMC (both free) and/or C&S subscription track. If a small APC is fundable — JCP (CHF 1,200) or EURASIP (USD 1,590). IEEE Access only if ~$2,160 is covered.

### ONE HONEST WARNING
Never pay for prestige you can't verify. A legitimate journal is in DOAJ (for OA) and indexed in Scopus/WoS/DBLP, is transparent about its APC, and does not solicit you by email or rush "special issue" invitations. Check every venue on DOAJ, Scopus Sources, and the (Norwegian) register before paying; be wary of guest-editor spam, impossibly fast "peer review", and any title recently dropped from Scopus (e.g., Security and Communication Networks). For a first paper, a free/low-cost indexed venue (CCR, BJMC) beats an expensive APC.
