# A2 notes: adjacent prior art (host location hijacking, L2 attacks, protection-abuse DoS)
Started 2026-12-25. Access levels: FULL TEXT READ / ABSTRACT ONLY / SNIPPET ONLY.

## 1. TopoGuard - FULL TEXT READ
- Sungmin Hong*, Lei Xu*, Haopei Wang, Guofei Gu (Texas A&M). "Poisoning Network Visibility in Software-Defined Networks: New Attacks and Countermeasures." NDSS 2015 (8-11 Feb 2015, San Diego). ISBN 1-891562-38-X. DOI 10.14722/ndss.2015.23283
- Threat model: adversary has 1+ compromised host/VM in the OpenFlow net, raw packet r/w; control channel assumed protected by TLS.
- Attack: Host Tracking Service (HTS) updates host profile on any Packet-In from new port; "ignorance of authentication". "adversary needs to race with the target host, because any traffic initiated from the target host can correct host location information" -> choose passive server as victim. Scapy periodic injection. Web client harvesting demo.
- Setup: Mininet 2.0 + hardware testbed (TP-Link WR1043ND, Linksys WRT54G w/ OpenWRT+OpenFlow; Core2 Quad PCs). Source-code analysis of 8 controllers (Ryu, Maestro, NOX, POX, Floodlight, OpenDaylight, OpenIRIS, Beacon) Table III. HLH shown live on Floodlight master.
- POX warns if a move happens within < 60 s ("minimum expected time") -> "simple verification easy to bypass".
- Defence: precondition (Port-Down seen from old location) + postcondition (old location unreachable: ICMP echo, 1 s timeout), ~700 LoC Java + 130 LoC HMAC-LLDP.
- Metrics: effectiveness only as console-output demonstration (NO success rate, NO duration, NO trials, NO FP rate). Overheads: LLDP constr. 0.431 ms first time/0.005 ms after; verification 0.005 ms; Port manager 0.02 ms LLDP, 0.032 ms host pkts.
- Table VI compares HLH vs ARP cache poisoning (location restriction, target visibility, packet type). NOTE: does not compare with 'port stealing'/MAC-table poisoning in legacy switches (only port-security ref [2], ARP poisoning [26] Ornaghi & Valleri BH Europe 2003).
- Static defence (MAC to port binding) dismissed as tedious -> matches EVPN "sticky/static MAC".
- NOT covered: any BGP/EVPN/VXLAN, distributed control plane, sequence numbers.

## 2. SPHINX - FULL TEXT READ
- Mohan Dhawan, Rishabh Poddar, Kshiteej Mahajan, Vijay Mann (IBM Research). "SPHINX: Detecting Security Attacks in Software-Defined Networks." NDSS 2015. DOI 10.14722/ndss.2015.23064
- Threat model: trusted controller, untrusted hosts AND switches, honest majority of switches on a path.
- Binding invariant MAC-IP-Switch-Port; flow graphs; alarms go to administrator.
- Setup: 10 servers + 14 IBM RackSwitch G8264 three-tier; Mininet 100..10K hosts; Cbench; ODL v0.1.0, Floodlight v0.90 (attacks also on POX, Maestro).
- Metrics: detection time = offending packet received -> alarm; each scenario repeated 10 times. ARP poisoning 44 us (testbed)/60 us (1K Mininet); fake topology 66/80 us; controller DoS 75/900; network DoS 75/164. False alarms: 3 benign traces (14 min LBNL, 65 min, 2 h) -> 0 alarms at tau=1.045; 6 alarms for 8 competing flows over 5 min. Overheads: 1K policies 245 us; CPU ~6%, mem ~14.5%.
- VM migrations discussed (IX-C.2): needs RARP/port status from source+dest or orchestrator messages to avoid false alarms. "it would be unable to generate a valid sequence of messages from both source and destination switches in the absence of an accomplice".
- !! IX-C.1 network virtualisation: explicitly says MAC-over-IP/VXLAN "extends this attack surface": rogue endpoints can "hijack MAC addresses"; cites [40] G. P. Reyes, "Security assessment on a VXLAN-based network", MSc, Univ. Amsterdam 2014 -> VXLAN susceptible to ARP poisoning and MAC flooding. => VXLAN MAC hijack is not new as an idea.

## 3. DSN 2018 - FULL TEXT READ
- Richard Skowyra, Lei Xu, Guofei Gu, Veer Dedhia, Thomas Hobson, Hamed Okhravi, James Landry. "Effective Topology Tampering Attacks and Defenses in Software-Defined Networks." IEEE/IFIP DSN 2018. Open copy par.nsf.gov/servlets/purl/10065098 (12 pp).
- Port Probing: wait until victim offline (migration/maintenance), then claim its identity: "first end-host claiming to be the target will be treated as such". Port Amnesia: port-down resets port type (link fabrication).
- Probe timing (1000 scans): ICMP 0.91+-0.04 ms; TCP SYN 492.3+-1.4; ARP 133.5+-1.6; TCP idle 1.8+-0.1. ifconfig identity change avg 9.94 ms (heavy tail to 160 ms) [other place 4.1 ms]; iface up as victim avg 478 ms; victim-down -> controller accepts attacker avg 549 ms. Live migration downtime 'order of seconds'.
- !! "Alert Floods": detection itself abusable; "TopoGuard and SPHINX could be modified to automatically isolate end-hosts ... can be leveraged by an attacker to mount denial-of-service attacks by causing the controller to isolate arbitrary victims for some period of time." => The idea 'automatic isolation on duplicate => victim DoS' is stated (hypothetically, not measured) in 2018. EVPN duplicate detection with freeze/blackhole is the standardised real instance.
- After victim rejoins, HTS "will begin oscillating between switch ports based on last seen packet" = MAC flapping.
- TopoGuard+ : CMM (port-up/down during LLDP) + LLI (latency IQR). HLH port probing NOT defended - defers to SecureBinder. Mininet testbed 5 ms links, 10 ms OOB; overhead 0.134 ms constr., 0.299 ms processing.

## 4. Persona Hijacking / SecureBinder - FULL TEXT READ
- Samuel Jero, William Koch, Richard Skowyra, Hamed Okhravi, Cristina Nita-Rotaru, David Bigelow. "Identifier Binding Attacks and Defenses in Software-Defined Networks." 26th USENIX Security Symposium 2017, Vancouver, pp. 415-432. ISBN 978-1-931971-40-9.
- Definition 1 identifier binding attack. Four causes incl. "(2) Treating binding creation and changes as the same operation".
- Claim that in *traditional* networks "distributed control state" LIMITS L2 attacks to the broadcast domain -> EVPN breaks this assumption (L2 stretched over L3 with distributed control plane). GOOD POSITIONING HOOK.
- Setup: Mininet 2.2.1, OVS 2.4.0, ONOS 1.5.1 + Ryu, single switch, 3 hosts (attacker, victim, user). 10 trials.
- Results: Persona hijack avg 90.39 s to acquire IP; Ryu 90% success; ONOS always. In evaluation on ONOS 49.8 s, effects indefinite. ARP poisoning effect lasted 41 s; HLH lasted avg 51 s until victim sent traffic. SecureBinder blocks all; host join 505+-578 -> 3505+-678 ms; new flow 8+-4 -> 6+-5 ms; pkt-ins 131+-2 -> 193+-8 (+47%). Flow rules 26+13*edge+internal (638 for 48 ports).
- SPIN/Promela model, up to 20 hosts; found ARP spoof, HLH, IP takeover, flow poisoning, rogue DHCP; none with SecureBinder.
- Ethics/no EVPN.

## 5. UvA VXLAN security assessment - FULL TEXT READ (rp.os3.nl/2013-2014/p57/report.pdf, 30 pp, 11 Mar 2014)
- Guido Pineda Reyes, "Security assessment on a VXLAN-based network", MSc SNE research project report (RP1, four weeks), University of Amsterdam, 2014. (SPHINX cites as "Master's thesis"; it is actually a 4-week research project report.) Supervisors at Vancis.
- Setup: 2 Debian hosts, Linux kernel 3.12.8 VXLAN with multicast flood&learn (NO control plane - says "VXLAN as in VLAN has no control plane"), VirtualBox VMs, VNI 6010/7777.
- Attacks: MAC flooding (macof) - success from overlay(underlay) net on physical switch 24 -> 6012 entries of 6K CAM, failed from tenant; double encapsulation - failed (malformed packet); ARP spoof (arpspoof) - success from both; UDP flood 3600 s - failed.
- Explicitly leaves FDB redirection ("changing it in order to redirect all traffic to the attacker") as FURTHER RESEARCH, out of scope. No numbers/trials. NO EVPN, no MAC mobility, no duplicate detection.
=> Our paper answers precisely the open item (FDB takeover) in the EVPN control-plane setting. Nice, honest hook.

## 6. Bull & Matthews - FULL TEXT READ
- Ronny L. Bull, Jeanna N. Matthews. "Critical analysis of layer 2 network security in virtualised environments." Int. J. Communication Networks and Distributed Systems 17(3):315-333, 2016 (Inderscience). Revised/expanded version of DEF CON 23 (9 Aug 2015) paper "Exploring layer 2 network security in virtualized environments".
- 7 configs of 4 hypervisor families: Xen+Linux bridge, Xen+OVS 1.11.0, Xen+OVS 2.0.0, Citrix XenServer 6.2, MS Server 2008 R2 Hyper-V, Hyper-V 2008 free, ESXi 5.5. Cisco 2950 as physical control.
- Attacks: MAC flooding (macof), rogue DHCP (4 scenarios: shellshock opt 100, poisoned DNS, invalid GW, malicious GW). Result = vendor x attack checkmark matrix. MAC flood eavesdrop works on OVS 1.11, OVS 2.0, XenServer; all 4 DHCP scenarios succeed on all 7. Hyper-V has MAC spoof protection. Latency plot w/ ping; attack from ping 61 to 241; box-and-whisker.
- Disclosure: notified OVS Feb 2015; patch "MAC-learning: implement per-port MAC learning fairness", commit 2577b934.
- Accident: flood escaped lab, >100 upstream campus switches went to hub mode => argument for isolated lab.
- VMware EULA prevented publishing performance numbers => check cEOS/SR Linux licence re publication!
- NOT covered: MAC spoof/move hijack, overlays, EVPN.

## 7. AirSnitch - FULL TEXT READ (closest recent neighbour!)
- Xin'an Zhou, Juefei Pu, Zhutian Liu, Zhiyun Qian, Zhaowei Tan, Srikanth V. Krishnamurthy, Mathy Vanhoef. "AirSnitch: Demystifying and Breaking Client Isolation in Wi-Fi Networks." NDSS 2026 (23-27 Feb 2026). DOI 10.14722/ndss.2026.241282. ISBN 979-8-9919276-8-0. Artifact zenodo 17905486.
- Repurposes *classic Ethernet port stealing* [Ornaghi & Valleri, BlackHat Europe 2003]: attacker sends frames w/ victim source MAC from own port -> L2 learning rebinds. Downlink & uplink (spoof gateway MAC); cross-AP by hijacking MAC-port mapping at the *distribution switch*. MitM return path: gateway bouncing, GTK abuse, client/server-triggered port restoration. "attacker has to send spoofed frames continuously" to hold.
- Matrix: 11 devices (7 home incl. DD-WRT/OpenWrt; Ubiquiti x2, Cisco Catalyst 9130, LANCOM LX-6500); Tables II & III (injection, down/uplink port stealing by BSSID pair). Every device vulnerable to >=1 attack. Two university networks (authorised, own devices, weekend nights).
- Perf: iPerf3 10 Mbps UDP, 1 min, repeated 5 times: loss 1.7/3.1/7.0 %, 5/5 success; full attack ~2 s on R8000.
- Mitigation proposals: VLAN per untrusted BSSID, port security, "disconnecting clients whose MAC appears on multiple BSSIDs" (Tenda) - NOT analysed for DoS abuse. MACsec.
- Root cause text: lack of standardisation of client isolation. EVPN contrast: here the reaction IS standardised (RFC 7432 s15.1) yet implementations may diverge.
- Says original port stealing was misclassified as ARP spoofing (Conti et al. survey 2016), so DAI is flawed defence.
- cites Buhr et al. WOOT 2011 MAC spoofing vs port security.
=> Proves reviewers accept 'old primitive + new environment + systematic vendor matrix'.

## 8. Standards facts (FULL TEXT of the sections READ)
- RFC 7432 (Feb 2015) s15: seq number +1 on local learn; same seq -> lowest PE IP wins. s15.1: M=180 s, N=5 default; "MUST alert the operator and stop sending and processing any BGP MAC/IP Advertisement routes for that MAC address until a corrective action is taken by the operator"; "other PEs ... will forward the traffic for the duplicate MAC address to one of the PEs advertising the duplicate MAC". Cause assumed: *misconfigured* hosts. s15.2 sticky MAC. s19 Security Considerations explicitly: "It is also important to help limit malicious traffic into a network for an impostor MAC address. The mechanism described in Section 15.1 shows how duplicate MAC addresses can be detected and continuous false MAC mobility can be prevented..."
  => THE STANDARD ALREADY NAMES THE IMPOSTOR THREAT. Not our discovery. Also standard leaves unspecified who keeps traffic when frozen.
- RFC 9161 (Proxy ARP/ND in EVPN) s3.7 Duplicate IP detection; AS-MAC anti-spoofing MAC option; see below.
- RFC 3756 (May 2004) s4.1.3 "Duplicate Address Detection DoS Attack": attacker claims address on every DAD probe -> host never gets address. => 'duplicate detection abused for DoS' is a 20+ year-old idea.
- RFC 7113 (Feb 2014, F. Gont, Informational, updates 6105): RA-Guard evasion by ext headers + fragmentation; fragmentation vector "effective against all existing implementations of RA-Guard".
- CERT/CC VU#855201 (first published 2022-09-27; revised 2025-12-15 rev 10). CVE-2021-27853/27854/27861/27862. Reporter Etienne Champetier. VLAN 0 / LLC-SNAP / invalid length stacking bypasses DAI, ND protection, RA guard; explicitly says cloud virtual networking extends L2 beyond LAN; refs neutron bug 1884341.

## 9. !!! APNIC blog 28 Oct 2026 - FULL TEXT READ (closest EVPN description; no measurements)
- Sabina Anja (Broadcom), "The EVPN trust challenge: How to detect and contain internal MAC hijacks", APNIC Blog, 2026-10-28. https://blog.apnic.net/2026/10/28/the-evpn-trust-challenge-how-to-detect-and-contain-internal-mac-hijacks/
- Already describes in prose: forged source MAC -> local learn -> Type-2 with seq+1 -> all leaves redirect; persists (no ageing) until victim re-advertises; idle victims best; DoS "more interesting approach is to weaponize the protection mechanisms. Trigger five moves within 180 seconds, and the workload may lose connectivity... attacker can simply repeat once timer expires"; stay below threshold; counters per PE so spreading evades; control-plane exhaustion; IP hijack by GARP/unsol. NA w/o MAC move -> duplicate-MAC detection never triggered; RR/BMP detection heuristics (slow churn, sequence jumps, unexpected sticky, tie-break flapping).
- Vendor remarks: "Juniper suppresses the MAC until manually cleared, while Nokia SR OS uses five moves within 180 seconds, flushes the MAC, and retries after a 90-minute recovery period" (90 min looks doubtful - check Nokia docs).
- NO testbed, NO versions, NO numbers, NO trials, figures 'Generated with AI'.
=> Concept novelty for our paper = none after Oct 2026. Remaining room = measurement: verify/falsify these claims across implementations with repeated trials.

## 10. Buhr et al. WOOT 2011 - FULL TEXT READ
- Andrew Buhr, Dale Lindskog, Pavol Zavarsky, Ron Ruhl. "Media Access Control Address Spoofing Attacks against Port Security." 5th USENIX Workshop on Offensive Technologies (WOOT '11), San Francisco, Aug 2011. 8 pp. Concordia Univ. College of Alberta (student-type work accepted at WOOT).
- Shows vendor-recommended Cisco port security is ineffective against MAC spoof of *indirectly connected* (other-switch) nodes and *decreases* attack difficulty: "port security locks a secure MAC address to a specific secure interface, which in turn removes certain race conditions troublesome to an attacker". 3 attacks (impersonation 2 edge switches; full MITM 2 edge; full MITM 3 edge). Outcome matrices by placement (Tables 2,4). Catalyst 3550/2960. No trial counts, no timing numbers.
- "no suitable secure inter-switch deregistration mechanism" -> EVPN mobility withdraw = exactly such mechanism.
- PRECEDENT for: protection mechanism freezing the attacker's claim in.
- cites Wilkins & Taranis "Invisible traffic redirection on Ethernet switches" (BlackHat USA 2002) and Ornaghi & Valleri 2003, Ettercap port stealing.

## 11. HAuth 2016 - FULL TEXT READ (first ~2/3)
- Xin Wang, Neng Gao, Ling-chen Zhang. "HAuth: A Novel Approach for Network Visibility Protection." CNCT 2016 (Atlantis ACSR vol. 54, 2017), pp. 128-?. "Host Usurp Attack": claim identity while server offline; when real server returns TopoGuard's host prober treats it as the attacker and blocks it. => demonstrated (Floodlight+TopoGuard) that protection locks out the legitimate host.
- (HAuth cont.) rest READ: physical testbed 5 servers + Netgear WR3800 OpenWRT; auth time 2.6 ms / 3.8 ms / 33.5 ms; no trials/success rate.

## 12. NIST BGP RFD - FULL TEXT READ (method model for 'protection amplifies outage')
- Kotikalapudi Sriram, Doug Montgomery, Oliver Borchert, Okhee Kim, D. Richard Kuhn. "Study of BGP Peering Session Attacks and Their Impacts on Routing Performance." IEEE JSAC 24(10):1901-1915, Oct 2006. DOI 10.1109/JSAC.2006.877218
- RFD designed for benign flaps; attacker exploits it to amplify isolation. Analytical + SSFNet simulation (16x16 grid = 256 BGP nodes; down-sampled real topology 256 AS / 753 links), attacks 500 s, Q=25%.
- Unreachability time per node-prefix ~4500 s WITH RFD vs ~350 s WITHOUT; count span ~4000 s vs ~560 s ("about eight times longer"); grid 4500 vs 2339 pairs; realistic: 25300 vs 5000 pairs, 3500 s vs 500 s. Three successful attacks enough to exceed cutoff (Vendor A). Vendor A vs B parameters compared (Table I) - vendor default sensitivity.
- "attackers can effectively tune the attack rate ... trigger isolation within minutes, and sustain with a much slower rate of additional attacks".
- => copy: ablation design (protection ON vs OFF), 'unreachability time', 'sustenance' at low rate, vendor-parameter comparison.

## 13. Follow-ups / vendor facts (bibliographic, verified via Crossref/OpenAlex/vendor docs)
- EventScope: Ujcich, Jero, Skowyra, Gomez, Bates, Sanders, Okhravi. NDSS 2020. DOI 10.14722/ndss.2020.24080. ONOS host-mobility/ARP-reply spoofing -> HOST_MOVED -> ACL deny-rule removal (CVE-2018-12691, CVE-2019-11189). FULL TEXT READ (key parts). Says ONOS <=1.14.0 has NO protection vs adversarial host-generated dataplane input.
- Marionette: Chen, La Porta, Taylor, Araujo, Jaeger. CCS 2024. DOI 10.1145/3658644.3690345. CVE-2024-37018. 5 controllers, 9 discovery protocols. ABSTRACT ONLY.
- "An In-depth Look Into SDN Topology Discovery Mechanisms" CCS 2019 DOI 10.1145/3319535.3354194; "Combination Attacks and Defenses on SDN Topology Discovery" IEEE/ACM ToN 2022 DOI 10.1109/TNET.2022.3203561. SNIPPET.
- Framing Frames: Schepers, Ranganathan, Vanhoef. USENIX Sec 2023, pp.53-68. CVE-2022-47522. MAC-stealing/client-isolation bypass. ABSTRACT ONLY (not read full).
- Account lockouts: Liu, Squires, Taylor, Walls, Shue. SecureComm 2019, LNICST 305, pp.26-46. 58-77% of 2066 orgs vulnerable; 13 KB/s suffices. FULL TEXT READ (core). protection(lockout)->DoS precedent, student-friendly venue.
- Vendor duplicate-detection defaults (for methodology/positioning, verified in vendor docs):
  * RFC 7432 s15.1: M=180 s, N=5; MUST stop processing until operator acts.
  * Nokia SR OS: num-moves 5, window 3 min, retry 9 min (retry >= 2x window). SR Linux mac-duplication: num-moves then type=duplicate, blackhole-MAC discards; detects among subinterfaces+EVPN of same MAC-VRF.
  * Juniper: window 180 s, threshold 5.
  * FRR/Cumulus: DAD disabled by default; mac moves threshold (2-1000), freeze 30-3600 s or permanent; warning-only action exists. (verify FRR exact defaults in frr docs / zebra: default max-moves 5, time 180 s, freeze optional.)
- APNIC 2026 says Nokia "retries after 90-minute recovery" - CONFLICTS with Nokia docs (retry 9 min). Flag as discrepancy; do not cite 90 min.
