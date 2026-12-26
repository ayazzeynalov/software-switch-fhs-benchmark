#!/usr/bin/env python3
"""Figures from the measurement CSVs. Reads results/*.csv, writes results/figures/."""
import csv, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = os.environ.get("REPO", os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RES = os.path.join(HERE, "results")
os.makedirs(os.path.join(RES, "figures"), exist_ok=True)

def load(name):
    p = os.path.join(RES, name)
    if not os.path.exists(p):
        return []
    with open(p) as f:
        return list(csv.DictReader(f))

# ---- Figure 1: RA-guard bypass by variant, nft vs OVS (guard ON) ----
variants = ["plain", "eh", "hbh", "rh", "2eh", "frag", "ehfrag"]
def col(rows, key):
    d = {r["variant"]: int(r[key]) for r in rows if r["guard"] == "on"}
    return [d.get(v, 0) for v in variants]

nft = load("linux_bridge_nft_ra.csv")
ovs = load("ovs_openflow_ra.csv")
if nft and ovs:
    x = np.arange(len(variants)); w = 0.38
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(12, 4.3))
    a1.bar(x - w/2, col(nft, "crossed"), w, label="nftables (Linux bridge)")
    a1.bar(x + w/2, col(ovs, "crossed"), w, label="OpenFlow (Open vSwitch)")
    a1.set_xticks(x); a1.set_xticklabels(variants, rotation=20)
    a1.set_ylabel("trials RA reached victim"); a1.set_title("(a) Did the RA cross the guard?")
    a1.legend(fontsize=8)
    a2.bar(x - w/2, col(nft, "guard_hits"), w, label="nftables (Linux bridge)")
    a2.bar(x + w/2, col(ovs, "guard_hits"), w, label="OpenFlow (Open vSwitch)")
    a2.set_xticks(x); a2.set_xticklabels(variants, rotation=20)
    a2.set_ylabel("packets matched by guard"); a2.set_title("(b) Did the guard match? (0 = bypass)")
    a2.legend(fontsize=8)
    fig.suptitle("IPv6 RA-Guard on software switches (guard ON): only ehfrag bypasses both", fontsize=11)
    fig.tight_layout(rect=[0, 0, 1, 0.95])
    fig.savefig(os.path.join(RES, "figures", "ra_guard_bypass.png"), dpi=140)
    print("wrote ra_guard_bypass.png")

# ---- Figure 2: end-to-end success WITHOUT a guard, across controls (IPv4 vs IPv6) ----
def frac(rows, variant, key):
    for r in rows:
        if r["variant"] == variant and r["guard"] == "off":
            return int(r[key]) / int(r["trials"])
    return 0.0
ra = load("linux_bridge_nft_ra.csv")
arp = load("linux_bridge_nft_arp.csv")
nd = load("linux_bridge_nft_nd.csv")
if ra and arp and nd:
    labels = ["RA\n(rogue router)", "ARP\n(gratuitous)", "ND/NA\n(override)"]
    vals = [frac(ra, "plain", "took"), frac(arp, "garp", "poisoned"), frac(nd, "na", "poisoned")]
    fig2, ax = plt.subplots(figsize=(6, 4))
    bars = ax.bar(labels, vals, color=["#4C78A8", "#F58518", "#54A24B"])
    ax.set_ylim(0, 1.05); ax.set_ylabel("fraction of trials the attack succeeded end-to-end")
    ax.set_title("End-to-end success on a modern Linux victim (no switch guard)")
    for b, v in zip(bars, vals):
        ax.text(b.get_x() + b.get_width()/2, v + 0.02, f"{v:.0%}", ha="center", fontsize=9)
    fig2.tight_layout()
    fig2.savefig(os.path.join(RES, "figures", "control_endtoend.png"), dpi=140)
    print("wrote control_endtoend.png")
