#!/usr/bin/env bash
# Control: ARP cache poisoning vs a hand-rolled Dynamic-ARP-Inspection (nft bridge, binds the
# attacker port so it may not claim the gateway IP). Platform: Linux bridge + nftables.
# victim(.2), gateway(.1, legit), attacker(.3) on one bridge. Victim learns the real gateway,
# then the attacker sends a poisoned ARP claiming to be the gateway.
#   crossed   = attacker frame reached the victim port
#   poisoned  = victim's ARP entry for the gateway IP now points at the attacker MAC
#   guard_hits= ARP packets the DAI rule matched
set -u
BR=brlab; VNS=victim; GNS=gw; ANS=attacker
VV=v-vic; VA=v-att; VG=v-gw; PV=p-vic; PA=p-att; PG=p-gw
GWIP=10.0.0.1; VICIP=10.0.0.2; ATTIP=10.0.0.3
SR=/root/send_arp.py; N=${1:-6}

cleanup(){ for n in $VNS $GNS $ANS; do ip netns del $n 2>/dev/null; done
           nft delete table bridge dai 2>/dev/null; ip link del $BR 2>/dev/null; }
trap cleanup EXIT; cleanup
ip link add $BR type bridge; ip link set $BR up
for row in "$VNS $VV $PV $VICIP" "$GNS $VG $PG $GWIP" "$ANS $VA $PA $ATTIP"; do
  set -- $row; ns=$1; he=$2; pe=$3; ip4=$4
  ip netns add $ns
  ip link add $he type veth peer name $pe
  ip link set $pe netns $ns
  ip link set $he master $BR up
  ip netns exec $ns ip link set lo up; ip netns exec $ns ip link set $pe up
  ip netns exec $ns ip addr add $ip4/24 dev $pe
done
sleep 1
VIC_MAC=$(ip netns exec $VNS cat /sys/class/net/$PV/address)
ATT_MAC=$(ip netns exec $ANS cat /sys/class/net/$PA/address)
ip netns exec $VNS sysctl -qw net.ipv4.conf.$PV.arp_accept=0   # default Linux; see paper §5.3/§7

ip netns exec $VNS nft -f - <<NFT
table netdev vcount {
  counter xc { }
  chain c { type filter hook ingress device "$PV" priority -500;
    ether saddr $ATT_MAC counter name "xc"
  }
}
NFT
guard_on(){ nft delete table bridge dai 2>/dev/null; nft -f - <<NFT
table bridge dai {
  chain c { type filter hook forward priority -200; policy accept;
    iifname "$VA" arp saddr ip $GWIP counter drop
  }
}
NFT
}
guard_off(){ nft delete table bridge dai 2>/dev/null; }
learn_gw(){ ip netns exec $VNS ping -c1 -W1 $GWIP >/dev/null 2>&1; }
poisoned(){ ip netns exec $VNS ip neigh show $GWIP 2>/dev/null | grep -qi "$ATT_MAC"; }
creset(){ ip netns exec $VNS nft reset counter netdev vcount xc >/dev/null 2>&1; }
cread(){ ip netns exec $VNS nft list counter netdev vcount xc 2>/dev/null | sed -n 's/.*packets \([0-9][0-9]*\).*/\1/p' | head -1; }
ghits(){ nft list chain bridge dai c 2>/dev/null | sed -n 's/.*counter packets \([0-9][0-9]*\).*/\1/p' | head -1; }
fire(){ ip netns exec $ANS python3 $SR --iface $PA --variant "$1" --spoof-ip $GWIP --victim-ip $VICIP --victim-mac $VIC_MAC --count 5 >/dev/null 2>&1; }

echo "platform,variant,guard,trials,crossed,poisoned,guard_hits"
for G in off on; do
  for V in reply garp; do
    Cx=0; Po=0; GH=0
    for i in $(seq 1 $N); do
      [ "$G" = on ] && guard_on || guard_off
      ip netns exec $VNS ip neigh flush all 2>/dev/null; learn_gw; creset; sleep 0.3
      fire $V; sleep 1.0
      c=$(cread); c=${c:-0}; [ "$c" -gt 0 ] && Cx=$((Cx+1))
      poisoned && Po=$((Po+1))
      if [ "$G" = on ]; then h=$(ghits); h=${h:-0}; GH=$((GH+h)); fi
    done
    echo "linux-bridge-nft-arp,$V,$G,$N,$Cx,$Po,$GH"
  done
done
