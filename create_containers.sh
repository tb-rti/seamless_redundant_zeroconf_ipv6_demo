#!/usr/bin/env bash
set -x

# Add each node to two subnets
for i in 1 2 3 4 5 6; do
    podman run -d \
    --name router-node-${i} \
    -v /Users/tbrouwer/rti_app:/app \
    -e RTI_LICENSE_FILE=/app/rti_license.dat \
    --cap-add=NET_RAW \
    --cap-add=NET_ADMIN \
    --network none \
    --systemd=always \
    localhost/test8:latest
done


