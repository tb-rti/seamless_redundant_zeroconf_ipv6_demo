#!/usr/bin/env bash
set -x
set -e
CMD="podman"

# 3. Assign veth links
configure_node() {
  local PID1=$1
  local PID2=$2
  sudo ip link add eth1 netns $PID1 type veth peer name eth0 netns $PID2
  sudo nsenter -t $PID1 -n ip link set eth1 up
  sudo nsenter -t $PID2 -n ip link set eth0 up
}

for i in $(seq 1 5); do
        PID1=$($CMD inspect -f '{{.State.Pid}}' router-node-${i})
        PID2=$($CMD inspect -f '{{.State.Pid}}' router-node-$((${i}+1)))
        configure_node $PID1 $PID2 
done

PID1=$($CMD inspect -f '{{.State.Pid}}' router-node-6)
PID2=$($CMD inspect -f '{{.State.Pid}}' router-node-1)
configure_node $PID1 $PID2 
