#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
for dir in "$STACKS_DIR"/*; do [[ -f $dir/compose.yaml ]] || continue; compose "${dir##*/}" ps -a; done
df -h "$DATA_DIR" "$STACKS_DIR"
free -h
systemctl --failed
tailscale status
