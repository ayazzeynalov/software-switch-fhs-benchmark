# Round-1 Control-Plane / Routing / Overlay Research Topic Re-check
Date: 2026-12-25. Student: 3rd-yr BSc, CCNA/CCNP ENCOR, Python/Linux/Ansible, virtual lab (containerlab/FRR/BIRD), journal+arXiv target.

## METHOD LOG

## TOPIC 1 — EVPN-VXLAN duplicate-detection measurement
PRIOR ART verified:
- APNIC "The EVPN trust challenge" (Sabina Anja, Broadcom, 28 Oct 2026): EXPLANATORY only, NO experiments, NO cross-vendor conformance, only Juniper(manual-clear) vs Nokia SR OS(5-in-180, 90min recovery) contrast. Cites RFC7432/9721/9161/7854.
- routopsy (SensePost, tkempheks) PR#67 --evpn-hijack Type-2 MAC hijack validated FRR 10.7; PR#65 containerlab EVPN fabric. OFFENSIVE tool, not defensive/conformance.
- OpenAlex EVPN security academic: NONE (only SDN survey, honeypot book). => no academic pre-emption.
- FRR DAD/freeze bugs CONFIRMED OPEN: #24278 "DAD freeze state lost when frozen MAC deleted from kernel FDB"; #25051 "fix stale EVPN entries after switching DAD to freeze"; #24864 "resend EVPN MAC-IP and DAD settings". => low dull-result risk.
RESIDUAL GAP: reproducible cross-impl (FRR + SR Linux [+cEOS]) duplicate-detection conformance to RFC7432 §15.1, tenant-host trigger, incl. freeze/robustness bugs + BMP detection.
FEASIBILITY: FRR easy; SR Linux container ~1-2GB/node heavy on 8GB Mac (ok 16GB WSL2); cEOS needs Arista free account.

## TOPIC 2 — BGP OTC(RFC9234)/ASPA ROUTER conformance  *** TOP PICK ***
PRIOR ART verified:
- "Mind the Gap: Differential Security Analysis of ASPA Validator Implementations" (Shreyas S, SSRN 6506328, Apr 2026): tests Routinator + rpki-client = VALIDATORS/RELYING PARTIES, 1128 crafted objects, 46 findings (30 disagree,16 both-accept). NOT routers. [SSRN 403 to curl; abstract via search]
- Qrator Radar #226 (15 Dec 2025) "mysterious BGP session resets caused by malformed OTC": production-only, observed FOUR router reactions (silent drop / EL-flag rewrite / forward malformed / session reset), could NOT attribute to implementation, NO lab test. malformed=len!=4; RFC7606 says treat-as-withdraw, some did RFC4271 reset.
- Cloudflare "BGP Role model: tracking adoption of RFC 9234": BMP+live probe, 67 ASes set OTC, GTT(AS3257)&Arelion(AS1299) STRIP OTC. Wild measurement, not lab conformance.
- "Securing BGP ASAP" NDSS2025 (Furuness UConn, par.nsf.gov/10587744): SIMULATION (BGPy), ASPA≈OTC for accidental leaks, proposes ASPAwN. Notes not all routers enforce-first-AS. NOT conformance.
- SoK Introspective Analysis of RPKI Security (USENIX Sec 2025, arXiv 2408.12359): RP software vulns (18 new), DoS vs RP. RP-focused, not router conformance.
- Hobbyist GitHub harnesses (NOT published, fragmented, DISAGREE): bgp4r#69 "fault matrix: only talk to router under test, check RIB probe" (FRR 8.4.4 resets vs RFC7606 TAW; BIRD 2.14 differs); librouting#184 "Grade BGP UPDATE attribute defects per RFC7606"; rustbgpd interop.md (BIRD3.3.2/OpenBGPD9.2/GoBGP4.8.0/FRR10.3.1 AS_SET). Cover generic RFC7606/AS_SET, NOT OTC/ASPA. => PRE-EMPTION FLAG but also building blocks + motivation.
- GoBGP RFC9234 issue #3244 still OPEN => GoBGP lacks OTC (negative data point). FRR/BIRD/OpenBGPD support; RouterOS unknown.
RESIDUAL GAP: reproducible cross-daemon (FRR/BIRD/OpenBGPD/GoBGP[/RouterOS]) conformance to RFC9234 OTC ingress/egress role enforcement + malformed-OTC error handling (map to Qrator's 4 behaviors) + ASPA verification outcomes, version-pinned, RFC-clause-indexed.
FEASIBILITY: HIGH, all daemons lightweight in containerlab; exabgp/scapy to craft malformed OTC; student BGP expertise applies.

## TOPIC 3 — Overlay/mesh VPN established-flow revocation (R5b)
- OpenZiti v2.0.9 (Nov 2026) release notes CONFIRM: router now closes circuits on dial-access revocation (prev. existing conns kept flowing); controller now verifies dial policy. PR#4082 endpoint-scoped teardown. CVE-2026-152874 (filter injection) through 2.0.9.
- Tailscale passes non-SYN TCP; NetBird accepts established conntrack; Nebula re-checks (open bug) — per round-1 code reading (not re-verified in depth).
- Academic venues weak: IJSREM, PJLSS (low quality); Aalto MSc OpenZiti vs WireGuard (perf). arXiv post-quantum rekeying.
RISK: contribution reads as engineering/doc unless framed as reproducible security benchmark (metric: stale-flow lifetime / time-to-enforce revocation); heavier RAM (multiple control planes); journal venue weaker.

## FURTHER TOPICS
- BMP-based detection of control-plane anomalies (MAC mobility/route leaks) in emulation: feasible, complements T1/T2, moderate novelty (APNIC suggests BMP; RFC7854). Could be section of T1.
- RPKI RP<->router RTR interaction (stale cache / malformed PDU, draft-ietf-sidrops-8210bis): overlaps SoK RPKI + T2; moderate.
- Control/data-plane verifier false-positives vs emulation ground truth (Batfish vs containerlab): feasible, novelish, tooling-heavy, less "security".
- SRv6 security knobs (HMAC/SID filtering FRR/VPP): AVOID — academic landscape thin/SDN-zero-trust, VPP heavy, hard clean cross-impl on these laptops.
- MANRS compliance measurement: AVOID — done at scale (Mind your MANRS IMC2022; Why MANRS Action1 Not Followed NDSS2024; RScope IMC2026), needs route-collector data not lab.
