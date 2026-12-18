#!/usr/bin/env bash
set -x
set -e
CMD="podman"

PID1=$($CMD inspect -f '{{.State.Pid}}' $1)
PID2=$($CMD inspect -f '{{.State.Pid}}' $2)
IF_NAME=$3

sudo ip link add $IF_NAME netns $PID1 type veth peer name $IF_NAME netns $PID2
sudo nsenter -t $PID1 -n ip link set $IF_NAME up
sudo nsenter -t $PID2 -n ip link set $IF_NAME up
