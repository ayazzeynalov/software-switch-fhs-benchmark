# a5 - WNDSS 2027, rules, alternatives. Checked 2026-12-25

Labels: O = official page read directly. OA = official page read through Wayback copy (live site returned 503 all session).
API = Crossref/OpenAlex/DBLP/HAL public API. S = seen only in a search summary / third party. D = derived by me.
Policy texts are paraphrased here; open the URL for verbatim wording.
FX: ECB 24 Dec 2026: 11.2380 SEK, 1.0695 USD, 1.6412 AUD per EUR (https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml).

## 1a. Workshop history
- WNDSS 2027 is the 2nd edition (O https://ifipsec.org/). 1st = WNDSS 2025, Maribor, 23 May 2025 (O https://ifiptc11.org/wg114-events/wg114-history).
- 2026: no WNDSS. WG 11.4 ran a plain workshop in Palaiseau 6 May 2026; 2024 Ghent 16-17 May; 2023 Amsterdam 24-25 Aug. No proceedings listed for these. Predecessor iNetSec 2010-2017 in LNCS (O https://ifiptc11.org/wg114-events).
- 2025 numbers (O): 7 accepted, 3 sessions, 32 PC. Submissions not stated there.
- Springer book page (OA, 2025-09-01): 28 full + 7 workshop papers out of 127 submissions. SEC history (O https://history.ifipsec.org/): SEC itself 109 submissions, 28 accepted. So WNDSS about 18 submissions, about 39 % (D). Workshop preface itself not readable (503).
- Proceedings: "ICT Systems Security and Privacy Protection" Part II, IFIP AICT 746, ISBN 978-3-031-92886-4, DOI 10.1007/978-3-031-92886-4.
- DBLP: all 7 records exist under conf/sec (API sparql.dblp.org). Scopus: preface record on IP Paris portal carries Scopus ID 105006592717 (OA researchportal.ip-paris.fr), so the volume is in Scopus. SEC site also claims DBLP + Scopus.
- 2025 best student paper winner: UNKNOWN (not published on pages read).

Accepted 2025 (API Crossref pages):
1 A Novel Evidence-Based Threat Enumeration Methodology for ICS, 175-188 (14 p)
2 Impact Analysis of Sybil Attacks in the Tor Network, 189-204 (16)
3 Security Metrics for False Data Injection in Smart Grids, 205-218 (14)
4 BERMUDA: BPSec-Compatible Key Management Scheme for DTNs, 219-233 (15)
5 A Quantum Algorithm for Assessing Node Importance in the st-Connectivity Attack, 234-248 (15)
6 Flatdc: Automatic Schema Reverse Engineering of FlatBuffers, 249-262 (14)
7 Time-Aware Face Anti-spoofing ..., 263-277 (15)
=> no short paper among them.

## 1b. Calibration (abstracts via HAL API; full text available only as arXiv preprints 2411.19759 and 2408.14829, both skimmed)
- ICS threat enumeration (Nov 2024 preprint, skimmed: intro, related work, case-study parts; 8 p IEEE style): method + tool, one case study with 5 components (PLC, RTU, SCADA software, sensor, actuator). The abstract of the published version claims several ICS scenarios, so the final paper has more than the preprint.
- Tor Sybil (abstract): data aggregation + simulation; quantified attacker shares and cost.
- BERMUDA (abstract; ePrint 2025/806 gave 403): design + proof-of-concept chat app + scalability analysis, limits stated openly.
- FDI metrics (abstract): two new metrics, simulated attack scenarios.
- Flatdc (abstract): two approaches, tested on self-compiled binaries and third-party schemas.
- Face anti-spoofing (preprint, evaluation part skimmed, 10 p): ML on 3 public datasets incl. cross-dataset tests. Shows broad reading of scope.
- Sister evidence, IFIP SEC 2025 main track: BLE pairing of IoT devices vs the standard (49-63, abstract: sniffing tool, under 5 % of devices used a standard secure method); update vulnerabilities CVE study (97-110).
Judgement (D): in scope yes (call lists security of network protocols, attacks on networks). Level plausible only with a research question, repeated runs, attack success / RFC deviation measured, and a takeaway or tool. Every 2025 paper offered a new method, tool, metric or quantified attack; none was a pure comparison; none was short. n = 7 only.

## 1c. 2027 chairs / PC (O https://ifiptc11.org/wg114-events/wg114-workshop)
Chairs: Joaquin Garcia-Alfaro (IP Paris), Zoltan Mann (Halle-Wittenberg), Vincent Naessens (KU Leuven). 26 PC members, incl. Peeter Laud (Cybernetica, Estonia), Savio Sciancalepore (TU/e), Mathias Fischer (Hamburg), Florian Tschorsch (TU Dresden), Torsten Krauss (KTH).

## 1d. IFIP SEC 2027 costs and attendance
- Fees (O https://ifipsec.org/registration.html): regular 8,250 / IFIP member 7,150 / student 7,150 / student IFIP 6,400 / WNDSS only 6,400 SEK = 734 / 636 / 636 / 569 / 569 EUR. Opens January 2027. No separate student workshop-only rate.
- Payment + registration due with camera-ready 15 March 2027 (O https://ifipsec.org/dates.html), 18 days after WNDSS notification.
- SEC call: in-person presentation; at least one FULL registration per paper; one author presents (O https://ifipsec.org/cfp.html). WNDSS page follows main-conference registration rules. Whether "WNDSS only" or student rate satisfies "full registration": UNKNOWN, ask chairs.
- 2026 (O history.ifipsec.org/archive/2026/registration.html): student author AUD 1,100 (670 EUR), author 1,210; late author registration = paper removed from proceedings; refunds shrink to zero.
- 2025 (O sec2025.um.si/conference-fees/): student presenting author 620 EUR, regular 690; one registration = one paper.
- Remote option 2027: none published. No-show policy 2027: not published. Student grants: none found.

## 2e. AI policy
- SEC call and guidelines oblige authors to follow Springer's AI guidance; PC chairs may reject without review otherwise (O https://ifipsec.org/guidelines.html). WNDSS page itself is silent.
- Springer Book Publishing Policies (OA 2026-12-21, https://www.springernature.com/gp/policies/book-publishing-policies): NEW risk framework.
  green = language polish, structure suggestions, data cleaning: allowed, disclosure encouraged.
  amber = suggesting methods/experiments, drafting explanatory summaries, comparing with literature, extensive copy editing or writing support: allowed with human verification AND disclosure.
  red = hypotheses/analyses/conclusions made by AI but presented as human, fabricated data or citations, undisclosed core reasoning by LLM, AI as author: not allowed.
- AI guidance page (OA 2026-09-10, https://group.springernature.com/gp/group/ai/ai-guidance-for-our-researchers-and-communities): LLM cannot be author; book authors declare in acknowledgements, introduction or preface; declaration should cover tool version, dates, prompts, extent; AI must not write whole manuscripts or interpret data; images generally not allowed, exceptions narrow. The page contradicts itself on copy editing (one answer: no need to declare; another: declare) -> declare anyway.
- LNCS/AICT author instructions (O copy https://ifipsec.org/assets/Springer_Instructions_for_Authors_of_Proceedings_CS.pdf) only link to that policy. Same file: short papers 6-11 pages; authors and affiliations cannot change after delivery.
- IFIP: no AI rule for authors found. Bylaws Sept 2026 sec. 4: text, ideas and illustrations must be the authors' own or attributed (O https://www.ifip.org/wp-content/uploads/2026/11/Bylaws-IFIP-Version-2026-new-Oct-28.pdf); AI is mentioned only for AI-only reviews. Author Code: multiple submission forbidden (O).
- TalTech: Regulation on AI, rector's directive 27 of 10 July 2026, covers students; human control and responsibility; only public/anonymised/synthetic data in own tools (O oigusaktid.taltech.ee/en/regulation-on-the-use-of-artificial-intelligence/). Good practices: for theses AI must not replace the student's own contribution; describe tool, purpose, extent if significant (O taltech.ee/en/student/academic-information/good-practices).

## 2f. Single author / affiliation
- WNDSS call: no supervisor requirement; student award explicitly foresees bachelor main authors. Nothing found that forbids it.
- TalTech rule on students using the affiliation: UNKNOWN (searched taltech.ee, oigusaktid, haldus). Official English name: Tallinn University of Technology.
- Springer book policy: primary affiliation = where most of the work was done; not changeable later.
- School of IT publishing practice (O haldus.taltech.ee ... Best practices of scientific publishing): supervising, defining the problem, designing experiments count as authorship; no courtesy authors; conference acceptance under 70 %; expensive conferences not supported unless top level.

## 2g. TalTech 2026/27 (2027 dates ARE public)
- Bachelor defence deadline 11 June 2027, semester ends 13 June, ceremonies in main building 16-28 June (O https://taltech.ee/en/thesis-and-graduation-it , https://taltech.ee/en/academic-calendar).
- Example programme Cyber Security Engineering: thesis due 11 May, defences 25 May - 11 June, pre-defence 26 April - 7 May (O https://taltech.ee/en/cyber-security-engineering).
- So no defence clash with 15-16 June. Ceremony window opens 16 June; IT School bachelor ceremonies were 22 June 2023 and 20 June 2024 (O event pages, pattern).

## 2h. Funding
- Kristjan Jaak short visits: PhD students and resident physicians only (O harno.ee) -> not for bachelor.
- Student Union mobility competition: max 1,500 EUR/project, 300 EUR/person; only student organisations or faculty student councils, team of 3+; calls open 1-15 April and 1-15 Nov; only payments made AFTER the award count, so a March registration fee would not (O Tudengielu rahastamise eeskiri 07.04.2026, sec. VII). Reserve fund open to any student but only for first-time unforeseen projects (sec. VIII).
- IT faculty training scholarship: statute (2020) names scientific conferences and fees, GPA 3.0; not in 2025 autumn / 2026 lists -> current status UNKNOWN.
- Erasmus+ short mobility needs partner university acceptance, 5-30 days -> does not fit a 2-day workshop.
- IRTF diversity grants: PhD / early career only.

## 3. Alternatives
| Venue | Deadline -> decision | Length | Publisher | When/where | Cost |
|---|---|---|---|---|---|
| ARES 2027 workshops (O ares-conference.eu/open-calls, /submission-guidelines) | by 16 May -> by 30 May 2027 | 18 p LNCS | Springer LNCS | 24-27 Aug Venice | 2026: SEK 9,500 early = 845 EUR, no student rate |
| ANRW 2027 (O irtf.org/anrw) | not announced; 2026: 4 May -> 8 June; 2025: 29 Apr | 6 p + refs; short 2 p + 1 | ACM DL | probably with IETF 129 Berlin 17-23 July | 2026: students $150 for whole IETF week; APC risk |
| WTMC 2027 (O wtmc.info) | 15 Feb -> 1 Apr 2027 | short 4+2, regular 6+2, long 10+4 | IEEE Xplore | 5 July Madrid | 2026: student non-member 255 EUR/day; 2027 page still shows 2026 data |
| NordSec 2027 | not announced; 2026: 17 Aug ext. 27 Aug -> 25 Sep | 16 p + refs, max 20 | Springer LNCS | Nov; host unknown | 2025: 375 EUR, one author must pay regular |
| SecSoft @ NetSoft 2027 (O) | workshops 19 Mar -> 30 Apr; SecSoft 2027 not confirmed | 7 p | IEEE Xplore | Seoul 28 June-2 July | 2026 workshop author 400-500 EUR |
| IEEE LCN 2027 (O ieeelcn.org) | 2 May -> 11 July | short 6 p + refs | IEEE Xplore | 18-21 Oct Daytona Beach | 2026 author $875-1,050, virtual author $1,400-1,575, no student-author rate |
| IFIP Networking 2027 posters (O) | 31 Mar -> 24 Apr | 3 p | IFIP DL | Dublin 13-16 June | full rate, amount not published |
| IFIP Networking 2027 papers (O) | 22 Jan -> 9 Apr | 9 p | see site | same | same |
| TMA 2027 (O tma.ifip.org) | venue/dates TBA; 2026 papers 28 Mar -> 8 May, posters 27 May -> 2 June | 8+2; poster 3+1 | IEEE Xplore + IFIP DL | TBA | full non-student rate needed |
| DIMVA 2027 (O) | 18 Feb -> 8 Apr | 18 p + refs, mature work | LNCS | Enschede 30 June-2 July | TBA |
| IEEE CSR 2027 (O) | 2 Feb -> 2 Mar | 6 p | IEEE Xplore | Valletta 27-29 July | student AUTHOR pays 900-1,100 EUR |
| SECRYPT 2027 (O) | 16 Feb -> 9 Apr; 25 Mar -> 19 May | position/regular | SciTePress, submitted to Scopus, DBLP | Rome 20-22 July | speaker 590-650 EUR, student or not |
| ACNS 2027 workshops (O) | suggested 19 Feb -> 21 Mar | per workshop | LNCS | Egham UK 28 June-1 July | regular GBP 650 per paper, no grants; none of the listed workshops matches L2 |
| CNSM 2027 | not found; 2026: 29 June -> 26 Aug | short 5 p | IEEE Xplore | Oct | 2026 author 800-850 EUR |
| CSNet 2027 | not found; 2026: 30 June -> 20 July | full/short | IEEE Xplore | Oct | 2026 author 650-700 EUR |
| eStream 2027 (O conferences.vilniustech.lt) | day not published; 2026: 15 Feb (S) | 4-6 p | submitted to IEEE Xplore | Vilnius 22-23 April | student author 250 EUR |
| IVUS (O ivus.ktu.edu) | 2026: 22 Mar -> 15 Apr | 5-10 p | CEUR-WS (selected) | Kaunas, 12 May 2026, remote possible | free in 2026 |

Fit evidence
- ARES 2026 Emerging Network Security workshop: "Experimental Analysis of Authentication-Based Privacy Leakage in 5G SA", "Disrupting LoRaWAN IoT Deployments: Analysis of Join DoS Attacks in Practical Scenarios" (O https://www.ares-conference.eu/conference/program). 2027 workshop list not decided before proposals close 21 Feb. ARES requires workshop acceptance under 50 %.
- ANRW 2024: "Investigating Data Center Network Protocols", 3 pages (DOI 10.1145/3673422.3674897); 2026: "Intradomain Multicast Routing for Modern Routers".
- WTMC call lists protocol-behaviour measurement and replication, but judging by titles only, none of the 14 papers of 2026 is a lab comparison of router implementations -> lab testbed is a stretch.
- NordSec 2025: 29 accepted (O), 89 submissions (S) -> 33 %; single-author empirical paper on DNS resolvers accepted.
- DBLP titles containing "evpn": none about EVPN security in these venues; nearest "Netzwerkforensik in EVPN-Umgebungen" (INFORMATIK 2024). Title search only. Broader DBLP topic queries failed with HTTP 429.

APC trap: ACM charged $250/$350 only in 2026, then $700/$1,000 (O, an ACM SIG page https://sigdoc.acm.org/blog/2025/10/31/acm-transition-to-open-access/). TalTech library lists no ACM, IEEE or Springer agreement (O https://taltech.ee/en/library/open-access-publishing). ACM's own participant list blocked (403). ANRW chairs offer limited help.

Journals
- ACM SIGCOMM CCR (O https://ccronline.sigcomm.org/instructions-for-submission/): 6 p, no page limit with replication artefacts; cut-offs 1 Mar, 1 Jun, 1 Sep, 1 Dec; 8-10 weeks. Fee not stated -> ask.
- Baltic Journal of Modern Computing (O https://www.bjmc.lu.lv/): EUR 1,000 fee only for authors outside EU/EFTA/NATO/Ukraine; Scopus, ESCI, DOAJ per its site. Text mixes residence and citizenship -> ask the editor.
- Journal of Computer Security (SAGE): TalTech in EIFL agreement to 31 Dec 2028 (O https://www.eifl.net/node/2755); whether this title is covered UNKNOWN.
- JSys: closes January 2027 (O https://www.jsys.org/) -> do not plan on it.

Doubtful / avoid: none of the above looked predatory. CSR, SECRYPT, CNSM, LCN, ACNS are legitimate but charge student authors full price.

## Not verified / failed
Springer Link, springer.com, springernature.com: 503 all session. HAL PDFs, DBLP web pages, nordsec2026.dk: bot checks, not bypassed. eprint.iacr.org, ACM, SAGE, ScienceDirect: 403.

## Planning conflict (D)
WTMC 2027 closes 15 Feb, WNDSS notifies 25 Feb, and the WNDSS call bans parallel submission. Same paper cannot go to both. ARES workshops (by 16 May) and ANRW (pattern: late April / early May) remain possible after a WNDSS rejection.
