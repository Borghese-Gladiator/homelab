#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
install -d -m 0750 "$STACKS_DIR" "$DATA_DIR"
bash "$ROOT/stacks/immich/prepare.sh"
compose immich up -d
stacks=(dockge caddy)
[[ ${ENABLE_MONITORING:-true} == true ]] && stacks+=(beszel uptime-kuma)
[[ ${ENABLE_HOMEPAGE:-true} == true ]] && stacks+=(homepage)
for stack in "${stacks[@]}"; do
  dir=$STACKS_DIR/$stack
  install -d -m 0750 "$dir"
  install -d -m 0750 "$DATA_DIR/$stack"
  # Git owns Compose definitions. Runtime env and app state are preserved.
  cp "$ROOT/stacks/$stack/compose.yaml" "$dir/compose.yaml"
  if [[ ! -f $dir/.env ]]; then
    (umask 077; printf 'DATA_DIR=%s\nSTACKS_DIR=%s\n' "$DATA_DIR" "$STACKS_DIR" > "$dir/.env")
  fi
  if [[ $stack == homepage ]]; then
    # Seed missing config files; services.yaml is repo-owned and always refreshed.
    install -d -m 0755 "$dir/config"
    cp -n "$ROOT"/stacks/homepage/config/*.yaml "$dir/config/"
    bash "$ROOT/scripts/homepage-links.sh"
  fi
  if [[ $stack == caddy ]]; then
    install -d -m 0755 "$dir/sites.d" "$DATA_DIR/caddy/data" "$DATA_DIR/caddy/config"
    cp "$ROOT/stacks/caddy/Caddyfile" "$dir/Caddyfile"
  fi
  compose "$stack" config --quiet
  compose "$stack" up -d
  # Caddyfile is a bind mount; reload so edits take effect without a restart.
  if [[ $stack == caddy ]]; then compose caddy exec -T caddy caddy reload --config /etc/caddy/Caddyfile || true; fi
done

# Beszel agent: needs the hub's key/token, which only exist after the hub's first run.
if [[ ${ENABLE_MONITORING:-true} == true ]]; then
  envfile=$STACKS_DIR/beszel/.env
  if [[ -n ${BESZEL_KEY:-} && -n ${BESZEL_TOKEN:-} ]]; then
    sed -i '/^BESZEL_KEY=/d;/^BESZEL_TOKEN=/d' "$envfile"
    printf 'BESZEL_KEY="%s"
BESZEL_TOKEN=%s
' "$BESZEL_KEY" "$BESZEL_TOKEN" >> "$envfile"
  fi
  if grep -q '^BESZEL_KEY=' "$envfile" && grep -q '^BESZEL_TOKEN=' "$envfile"; then
    compose beszel --profile agent up -d
  else
    log 'Beszel agent NOT started: set BESZEL_KEY and BESZEL_TOKEN in config.env (copy from Beszel UI > Add System), then re-run deploy.sh'
  fi
fi
