#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
tailscale serve --bg --https=8446 2283
tailscale serve --bg --https=8443 5001
if [[ ${ENABLE_MONITORING:-true} == true ]]; then
  tailscale serve --bg --https=8444 8090
  tailscale serve --bg --https=8445 3001
fi
if [[ ${ENABLE_HOMEPAGE:-true} == true ]]; then
  host=$(tailscale status --json | jq -er '.Self.DNSName | rtrimstr(".")')
  envfile=$STACKS_DIR/homepage/.env
  sed -i '/^HOMEPAGE_ALLOWED_HOSTS=/d;/^HOMEPAGE_VAR_TS_HOST=/d' "$envfile"
  printf 'HOMEPAGE_ALLOWED_HOSTS=%s,localhost:3000\nHOMEPAGE_VAR_TS_HOST=%s\n' "$host" "$host" >> "$envfile"
  compose homepage up -d
fi
# Caddy is the root URL (https://<host>/): Homepage at /, custom sites at /<name>/.
tailscale serve --bg --https=443 8080
tailscale serve status
