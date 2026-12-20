#!/usr/bin/env bash
# Build Homepage's services.yaml: repo-owned base + a "Sites" group generated from sites.conf.
source "$(dirname "$0")/common.sh"
out=$STACKS_DIR/homepage/config/services.yaml
[[ -d $STACKS_DIR/homepage/config ]] || exit 0
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
cat "$ROOT/stacks/homepage/config/services.yaml" > "$tmp"
# Line format: name image cport hport [icon] [| Title | Description]
sites=$(awk -F'|' '
  function trim(x) { gsub(/^[ \t]+|[ \t]+$/, "", x); return x }
  $0 !~ /^[ \t]*#/ && NF >= 1 {
    n = split($1, f, " "); if (n < 4) next
    icon = (n >= 5) ? f[5] : "mdi-web"
    title = trim($2); if (title == "") title = f[1]
    desc = trim($3); if (desc == "") desc = "Custom site"
    printf "%s\t%s\t%s\t%s\n", f[1], icon, title, desc
  }' "$ROOT/stacks/sites/sites.conf")
if [[ -n $sites ]]; then
  printf -- '- Sites:\n' >> "$tmp"
  while IFS=$'\t' read -r name icon title desc; do
    printf '    - "%s":\n        icon: "%s"\n        href: https://{{HOMEPAGE_VAR_TS_HOST}}/%s/\n        description: "%s"\n' "$title" "$icon" "$name" "$desc" >> "$tmp"
  done <<< "$sites"
fi
cp -f "$tmp" "$out"
