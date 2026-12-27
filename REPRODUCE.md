# Reproduce

Everything runs in one isolated Linux container; no external network is touched.

## 1. Bring up the lab (once)
Requires Docker. On Apple Silicon/macOS, Docker Desktop's LinuxKit kernel (6.12) is enough.

```bash
docker run -d --privileged --name l2lab ubuntu:24.04 sleep infinity
docker exec l2lab bash -lc 'export DEBIAN_FRONTEND=noninteractive; apt-get update -qq && \
  apt-get install -y -qq nftables iproute2 python3-scapy tcpdump iputils-ping \
  openvswitch-switch python3-matplotlib'
# start Open vSwitch daemons (no systemd in a container)
docker exec l2lab bash -lc 'mkdir -p /var/run/openvswitch /etc/openvswitch; \
  [ -f /etc/openvswitch/conf.db ] || ovsdb-tool create /etc/openvswitch/conf.db /usr/share/openvswitch/vswitch.ovsschema; \
  pgrep ovsdb-server >/dev/null || ovsdb-server /etc/openvswitch/conf.db \
    --remote=punix:/var/run/openvswitch/db.sock --pidfile --detach; \
  ovs-vsctl --no-wait init; \
  pgrep ovs-vswitchd >/dev/null || ovs-vswitchd --pidfile --detach'
```

## 2. Run everything
```bash
./run_all.sh 20
```
This syncs the scripts, runs the two RA campaigns and the ND campaign at N=20 per cell,
runs ARP at a fixed N=100, regenerates the figures, and saves Wilson 95% confidence
intervals to `results/stats_ci.txt`. The argument changes RA/ND trial counts only. Outputs land in `results/` (CSVs and `figures/`).

## 3. Run a single control by hand
```bash
docker exec l2lab bash /root/vm.sh  20   # RA Guard on Linux bridge + nftables
docker exec l2lab bash /root/ovs.sh 20   # RA Guard on Open vSwitch (OpenFlow)
docker exec l2lab bash /root/arp.sh 100   # ARP poisoning vs nft DAI
docker exec l2lab bash /root/na.sh  20   # IPv6 ND (NA) spoofing vs nft ND guard
```

The commands above assume the scripts have already been synced by `run_all.sh`.
Running the campaigns overwrites the canonical CSVs and figures; save a copy first if needed.

## Recorded software versions
Ubuntu 24.04 container; kernel 6.12.54 (LinuxKit); nftables 1.0.9; Open vSwitch 3.3.9;
scapy 2.5.0. Host: Apple M2 (arm64). The x86 cross-check has not been performed.
The install commands use repository packages, not exact version pins; record the versions
in a new environment before comparing results. This documentation review did not rerun the lab.

## Teardown
```bash
docker rm -f l2lab
```
