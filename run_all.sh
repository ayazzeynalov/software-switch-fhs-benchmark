#!/usr/bin/env bash
# One-command reproduction of the measurement campaigns + figures + stats.
# Requires Docker and the running lab container `l2lab` (see REPRODUCE.md for bring-up).
# Usage: ./run_all.sh [N]        (N = trials per cell, default 20)
set -eu
IMG=l2lab
N=${1:-20}
cd "$(dirname "$0")"

echo "[1/4] syncing scripts into $IMG"
for f in attacks/send_ra.py attacks/send_arp.py attacks/send_na.py; do
  docker cp "$f" "$IMG:/root/$(basename "$f")"
done
docker cp measure/variant_matrix.sh  "$IMG:/root/vm.sh"
docker cp measure/platform_ovs.sh    "$IMG:/root/ovs.sh"
docker cp measure/platform_arp_nft.sh "$IMG:/root/arp.sh"
docker cp measure/platform_na_nft.sh  "$IMG:/root/na.sh"

echo "[2/4] running campaigns (N=$N) — this takes a while"
docker exec "$IMG" bash /root/vm.sh  "$N" > results/linux_bridge_nft_ra.csv
docker exec "$IMG" bash /root/ovs.sh "$N" > results/ovs_openflow_ra.csv
docker exec "$IMG" bash /root/arp.sh 100 > results/linux_bridge_nft_arp.csv   # fixed N=100: unguarded ARP is timing-sensitive at small N (paper §5.3/§7)
docker exec "$IMG" bash /root/na.sh  "$N" > results/linux_bridge_nft_nd.csv

echo "[3/4] figures (matplotlib runs in the container)"
docker exec "$IMG" mkdir -p /root/results/figures
for c in linux_bridge_nft_ra ovs_openflow_ra linux_bridge_nft_arp linux_bridge_nft_nd; do
  docker cp "results/$c.csv" "$IMG:/root/results/$c.csv"
done
docker cp analysis/plot.py "$IMG:/root/plot.py"
docker exec "$IMG" bash -lc 'cd /root && REPO=/root python3 plot.py'
docker cp "$IMG:/root/results/figures/." results/figures/

echo "[4/4] confidence intervals"
python3 analysis/stats.py | tee results/stats_ci.txt || echo "(install python3 or run analysis/stats.py in the container)"
echo "done. CSVs + figures are in results/."
