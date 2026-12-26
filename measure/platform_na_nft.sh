#!/usr/bin/env bash
# Control: IPv6 Neighbor Advertisement (ND) cache poisoning vs an nft ND guard
# (drop NAs from the untrusted attacker port). Platform: Linux bridge + nftables.
# victim(fd00::2), gateway(fd00::1 legit), attacker(fd00::3) on one bridge. Victim learns the
# real gateway neighbour, then the attacker spoofs an NA claiming to be the gateway.
#   crossed   = attacker frame reached the victim port
#   poisoned  = victim's ND entry for the gateway now points at the attacker MAC
#   guard_hits= NAs the guard matched
set -u
BR=brlab; VNS=victim; GNS=gw; ANS=attacker
VV=v-vic; VA=v-att; VG=v-gw; PV=p-vic; PA=p-att; PG=p-gw
GW6=fd00::1; VIC6=fd00::2; ATT6=fd00::3
SR=/root/send_na.py; N=${1:-6}

cleanup(){ for n in $VNS $GNS $ANS; do ip netns del $n 2>/dev/null; done
           nft delete table bridge ndguard 2>/dev/null; ip link del $BR 2>/dev/null; }
trap cleanup EXIT; cleanup
ip link add $BR type bridge; ip link set $BR up
for row in "$VNS $VV $PV $VIC6" "$GNS $VG $PG $GW6" "$ANS $VA $PA $ATT6"; do
  set -- $row; ns=$1; he=$2; pe=$3; ip6=$4
  ip netns add $ns
  ip link add $he type veth peer name $pe
  ip link set $pe netns $ns
  ip link set $he master $BR up
  ip netns exec $ns ip link set lo up; ip netns exec $ns ip link set $pe up
  ip netns exec $ns sysctl -qw net.ipv6.conf.all.disable_ipv6=0
  ip netns exec $ns sysctl -qw "net.ipv6.conf.$pe.disable_ipv6=0"
  ip netns exec $ns ip -6 addr add $ip6/64 dev $pe
done
sleep 2
VIC_MAC=$(ip netns exec $VNS cat /sys/class/net/$PV/address)
ATT_MAC=$(ip netns exec $ANS cat /sys/class/net/$PA/address)

ip netns exec $VNS nft -f - <<NFT
table netdev vcount {
  counter xc { }
  chain c { type filter hook ingress device "$PV" priority -500;
    ether saddr $ATT_MAC counter name "xc"
  }
}
NFT
guard_on(){ nft delete table bridge ndguard 2>/dev/null; nft -f - <<NFT
table bridge ndguard {
  chain c { type filter hook forward priority -200; policy accept;
    iifname "$VA" icmpv6 type 136 counter drop
  }
}
NFT
}
guard_off(){ nft delete table bridge ndguard 2>/dev/null; }
learn_gw(){ ip netns exec $VNS ping -6 -c1 -W1 $GW6 >/dev/null 2>&1; }
poisoned(){ ip netns exec $VNS ip -6 neigh show $GW6 2>/dev/null | grep -qi "$ATT_MAC"; }
creset(){ ip netns exec $VNS nft reset counter netdev vcount xc >/dev/null 2>&1; }
cread(){ ip netns exec $VNS nft list counter netdev vcount xc 2>/dev/null | sed -n 's/.*packets \([0-9][0-9]*\).*/\1/p' | head -1; }
ghits(){ nft list chain bridge ndguard c 2>/dev/null | sed -n 's/.*counter packets \([0-9][0-9]*\).*/\1/p' | head -1; }
fire(){ ip netns exec $ANS python3 $SR --iface $PA --variant "$1" --target-ip $GW6 --victim-ip $VIC6 --victim-mac $VIC_MAC --count 5 >/dev/null 2>&1; }

echo "platform,variant,guard,trials,crossed,poisoned,guard_hits"
for G in off on; do
  for V in na gna; do
    Cx=0; Po=0; GH=0
    for i in $(seq 1 $N); do
      [ "$G" = on ] && guard_on || guard_off
      ip netns exec $VNS ip -6 neigh flush all 2>/dev/null; learn_gw; creset; sleep 0.3
      fire $V; sleep 1.0
      c=$(cread); c=${c:-0}; [ "$c" -gt 0 ] && Cx=$((Cx+1))
      poisoned && Po=$((Po+1))
      if [ "$G" = on ]; then h=$(ghits); h=${h:-0}; GH=$((GH+h)); fi
    done
    echo "linux-bridge-nft-nd,$V,$G,$N,$Cx,$Po,$GH"
  done
done
