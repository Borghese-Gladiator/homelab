#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
if ! command -v tailscale >/dev/null; then
  tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
  curl -fsSL https://tailscale.com/install.sh -o "$tmp"
  sh "$tmp"
fi
systemctl enable --now tailscaled
if [[ $(tailscale status --json | jq -r .BackendState) != Running ]]; then tailscale up; fi
