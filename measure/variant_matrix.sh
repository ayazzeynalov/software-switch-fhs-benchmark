#!/usr/bin/env bash
# Platform: Linux bridge + nftables. For each RA variant and guard state, run N trials.
# Two independent measurements per trial:
#   crossed = did the forged frame reach the victim port? (nft netdev-ingress counter on
#             the victim, matched by the ATTACKER's MAC -> robust to EH/fragmentation)
#   took    = did the victim install rogue default route / SLAAC prefix? (end-to-end)
# This separates "guard dropped it at the switch" from "victim stack rejected it".
# Isolated lab (netns) only. Output: CSV to stdout.
set -u
BR=brlab; VNS=victim; ANS=attacker
VV=v-vic; VA=v-att; PV=p-vic; PA=p-att
RLL="fe80::babe"; RPFX="fd00:dead:beef"; SR=/root/send_ra.py
N=${1:-6}

cleanup(){ ip netns del $VNS 2>/dev/null; ip netns del $ANS 2>/dev/null
           nft delete table bridge raguard 2>/dev/null; ip link del $BR 2>/dev/null; }
trap cleanup EXIT; cleanup

ip link add $BR type bridge; ip link set $BR up
ip netns add $VNS; ip netns add $ANS
ip link add $VV type veth peer name $PV; ip link add $VA type veth peer name $PA
ip link set $PV netns $VNS; ip link set $PA netns $ANS
ip link set $VV master $BR up; ip link set $VA master $BR up
ip netns exec $VNS ip link set lo up; ip netns exec $VNS ip link set $PV up
ip netns exec $ANS ip link set lo up; ip netns exec $ANS ip link set $PA up
ip netns exec $VNS sysctl -qw net.ipv6.conf.all.disable_ipv6=0
ip netns exec $VNS sysctl -qw net.ipv6.conf.all.forwarding=0
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.disable_ipv6=0"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.accept_ra=2"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.accept_ra_defrtr=1"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.autoconf=1"
sleep 2

ATT_MAC=$(ip netns exec $ANS cat /sys/class/net/$PA/address)
ip netns exec $VNS nft -f - <<NFT
table netdev vcount {
  counter xc { }
  chain c { type filter hook ingress device "$PV" priority -500;
    ether saddr $ATT_MAC counter name "xc"
  }
}
NFT

guard_on(){ nft delete table bridge raguard 2>/dev/null; nft -f - <<NFT
table bridge raguard {
  chain c { type filter hook forward priority -200; policy accept;
    iifname "$VA" icmpv6 type 134 counter drop
  }
}
NFT
}
guard_off(){ nft delete table bridge raguard 2>/dev/null; }
reset_victim(){ ip netns exec $VNS ip -6 addr flush dev $PV scope global 2>/dev/null
                ip netns exec $VNS ip -6 route flush proto ra 2>/dev/null
                ip netns exec $VNS ip -6 route flush dev $PV 2>/dev/null; }
took(){ ip netns exec $VNS ip -6 route show default 2>/dev/null | grep -q "$RLL" && return 0
        ip netns exec $VNS ip -6 addr show dev $PV 2>/dev/null | grep -q "$RPFX" && return 0; return 1; }
creset(){ ip netns exec $VNS nft reset counter netdev vcount xc >/dev/null 2>&1; }
cread(){ ip netns exec $VNS nft list counter netdev vcount xc 2>/dev/null | sed -n 's/.*packets \([0-9][0-9]*\).*/\1/p' | head -1; }
ghits(){ nft list chain bridge raguard c 2>/dev/null | sed -n 's/.*counter packets \([0-9][0-9]*\).*/\1/p' | head -1; }
fire(){ ip netns exec $ANS python3 $SR --iface $PA --variant "$1" --count 2 >/dev/null 2>&1; }

echo "platform,variant,guard,trials,crossed,took,guard_hits"
for G in off on; do
  for V in plain eh hbh rh 2eh frag ehfrag; do
    Cx=0; Tk=0; GH=0
    for i in $(seq 1 $N); do
      [ "$G" = on ] && guard_on || guard_off
      reset_victim; creset; sleep 0.3
      fire $V; sleep 1.4
      c=$(cread); c=${c:-0}; [ "$c" -gt 0 ] && Cx=$((Cx+1))
      took && Tk=$((Tk+1))
      if [ "$G" = on ]; then h=$(ghits); h=${h:-0}; GH=$((GH+h)); fi
    done
    echo "linux-bridge-nft,$V,$G,$N,$Cx,$Tk,$GH"
  done
done
