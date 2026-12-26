#!/usr/bin/env bash
# Platform: Open vSwitch (OpenFlow ACL as the "RA guard"). Same metrics as the nft harness:
#   crossed = forged frame reached the victim port (victim-side nft netdev-ingress counter
#             matched by the attacker MAC; switch-agnostic, robust to EH/frag)
#   took    = victim installed a rogue default route / SLAAC prefix
# Guard = OpenFlow rule dropping ICMPv6 type 134 from the attacker's port. OpenFlow matches
# fixed header fields and does not walk IPv6 extension headers / reassemble fragments.
# Isolated lab (netns) only. Output: CSV to stdout.
set -u
BRO=ovsbr; VNS=victim; ANS=attacker
VV=v-vic; VA=v-att; PV=p-vic; PA=p-att
RLL="fe80::babe"; RPFX="fd00:dead:beef"; SR=/root/send_ra.py
N=${1:-6}

cleanup(){ ip netns del $VNS 2>/dev/null; ip netns del $ANS 2>/dev/null
           ovs-vsctl --if-exists del-br $BRO 2>/dev/null
           ip link del $VV 2>/dev/null; ip link del $VA 2>/dev/null; }
trap cleanup EXIT; cleanup

ovs-vsctl add-br $BRO
ip netns add $VNS; ip netns add $ANS
ip link add $VV type veth peer name $PV; ip link add $VA type veth peer name $PA
ip link set $PV netns $VNS; ip link set $PA netns $ANS
ip link set $VV up; ip link set $VA up
ovs-vsctl add-port $BRO $VV; ovs-vsctl add-port $BRO $VA
ip netns exec $VNS ip link set lo up; ip netns exec $VNS ip link set $PV up
ip netns exec $ANS ip link set lo up; ip netns exec $ANS ip link set $PA up
ip netns exec $VNS sysctl -qw net.ipv6.conf.all.disable_ipv6=0
ip netns exec $VNS sysctl -qw net.ipv6.conf.all.forwarding=0
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.disable_ipv6=0"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.accept_ra=2"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.accept_ra_defrtr=1"
ip netns exec $VNS sysctl -qw "net.ipv6.conf.$PV.autoconf=1"
sleep 2
ATTPORT=$(ovs-vsctl get Interface $VA ofport)
ATT_MAC=$(ip netns exec $ANS cat /sys/class/net/$PA/address)
ip netns exec $VNS nft -f - <<NFT
table netdev vcount {
  counter xc { }
  chain c { type filter hook ingress device "$PV" priority -500;
    ether saddr $ATT_MAC counter name "xc"
  }
}
NFT

guard_off(){ ovs-ofctl del-flows $BRO; ovs-ofctl add-flow $BRO "priority=0,actions=NORMAL"; }
guard_on(){ ovs-ofctl del-flows $BRO; ovs-ofctl add-flow $BRO "priority=0,actions=NORMAL"
            ovs-ofctl add-flow $BRO "priority=200,ipv6,icmp6,icmp_type=134,in_port=$ATTPORT,actions=drop"; }
reset_victim(){ ip netns exec $VNS ip -6 addr flush dev $PV scope global 2>/dev/null
                ip netns exec $VNS ip -6 route flush proto ra 2>/dev/null
                ip netns exec $VNS ip -6 route flush dev $PV 2>/dev/null; }
took(){ ip netns exec $VNS ip -6 route show default 2>/dev/null | grep -q "$RLL" && return 0
        ip netns exec $VNS ip -6 addr show dev $PV 2>/dev/null | grep -q "$RPFX" && return 0; return 1; }
creset(){ ip netns exec $VNS nft reset counter netdev vcount xc >/dev/null 2>&1; }
cread(){ ip netns exec $VNS nft list counter netdev vcount xc 2>/dev/null | sed -n 's/.*packets \([0-9][0-9]*\).*/\1/p' | head -1; }
ghits(){ ovs-ofctl dump-flows $BRO 2>/dev/null | grep icmp_type=134 | sed -n 's/.*n_packets=\([0-9][0-9]*\).*/\1/p' | head -1; }
fire(){ ip netns exec $ANS python3 $SR --iface $PA --variant "$1" --count 2 >/dev/null 2>&1; }

echo "platform,variant,guard,trials,crossed,took,guard_hits"
for G in off on; do
  for V in plain eh hbh rh 2eh frag ehfrag; do
    Cx=0; Tk=0; GH=0
    for i in $(seq 1 $N); do
      [ "$G" = on ] && guard_on >/dev/null 2>&1 || guard_off >/dev/null 2>&1
      reset_victim; creset; sleep 0.3
      fire $V; sleep 1.4
      c=$(cread); c=${c:-0}; [ "$c" -gt 0 ] && Cx=$((Cx+1))
      took && Tk=$((Tk+1))
      if [ "$G" = on ]; then h=$(ghits); h=${h:-0}; GH=$((GH+h)); fi
    done
    echo "ovs-openflow,$V,$G,$N,$Cx,$Tk,$GH"
  done
done
