#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
install -d -m 0750 "$STACKS_DIR" "$DATA_DIR"
bash "$ROOT/stacks/immich/prepare.sh"
compose immich up -d
stacks=(dockge)
[[ ${ENABLE_MONITORING:-false} == true ]] && stacks+=(beszel uptime-kuma)
[[ ${ENABLE_HOMEPAGE:-false} == true ]] && stacks+=(homepage)
for stack in "${stacks[@]}"; do
  dir=$STACKS_DIR/$stack
  install -d -m 0750 "$dir"
  install -d -m 0750 "$DATA_DIR/$stack"
  # Git owns Compose definitions. Runtime env and app state are preserved.
  cp "$ROOT/stacks/$stack/compose.yaml" "$dir/compose.yaml"
  if [[ ! -f $dir/.env ]]; then
    (umask 077; printf 'DATA_DIR=%s\nSTACKS_DIR=%s\n' "$DATA_DIR" "$STACKS_DIR" > "$dir/.env")
  fi
  if [[ $stack == homepage && ! -d $dir/config ]]; then cp -R "$ROOT/stacks/homepage/config" "$dir/config"; fi
  compose "$stack" config --quiet
  compose "$stack" up -d
done
