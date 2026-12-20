#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
[[ $ROOT == /opt/homelab ]] || { echo 'Timer expects repo at /opt/homelab'; exit 1; }
bash "$ROOT/scripts/sites-sync.sh"
install -m 0644 "$ROOT"/systemd/homelab-sites.{service,timer} /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now homelab-sites.timer
