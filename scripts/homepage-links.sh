#!/usr/bin/env bash
# Build Homepage's services.yaml: repo-owned base + a "Sites" group generated from sites.conf.
source "$(dirname "$0")/common.sh"
out=$STACKS_DIR/homepage/config/services.yaml
[[ -d $STACKS_DIR/homepage/config ]] || exit 0
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
cat "$ROOT/stacks/homepage/config/services.yaml" > "$tmp"
sites=$(awk '$1 !~ /^#/ && NF >= 4 {print $1}' "$ROOT/stacks/sites/sites.conf")
if [[ -n $sites ]]; then
  printf -- '- Sites:\n' >> "$tmp"
  while read -r name; do
    printf '    - %s:\n        icon: mdi-web\n        href: https://{{HOMEPAGE_VAR_TS_HOST}}/%s/\n        description: Custom site\n' "$name" "$name" >> "$tmp"
  done <<< "$sites"
fi
cp -f "$tmp" "$out"
