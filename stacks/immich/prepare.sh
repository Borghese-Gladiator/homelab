#!/usr/bin/env bash
source "$(dirname "$0")/../../scripts/common.sh"
install -d -m 0750 "$STACKS_DIR/immich" "$DATA_DIR/immich" "$DATA_DIR/immich/library" "$DATA_DIR/immich/postgres"
cd "$STACKS_DIR/immich"
if [[ -f compose.yaml && -f .env ]]; then exit 0; fi
if [[ -e compose.yaml || -e .env ]]; then echo 'Partial Immich configuration: inspect manually'; exit 1; fi
# Resolve latest once so Compose and env come from the same release.
tag=${IMMICH_RELEASE:-latest}
if [[ $tag == latest ]]; then
  tag=$(curl -fsSL https://api.github.com/repos/immich-app/immich/releases/latest | jq -er .tag_name)
fi
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+([.-][a-zA-Z0-9.-]+)?$ ]] || { echo 'Invalid release tag'; exit 1; }
base=https://github.com/immich-app/immich/releases/download/$tag
umask 077
curl -fsSL "$base/docker-compose.yml" -o compose.yaml.tmp
curl -fsSL "$base/example.env" -o .env.tmp
# Fail closed if upstream changes its port mapping.
grep -q '2283:2283' compose.yaml.tmp
sed -i 's/2283:2283/127.0.0.1:2283:2283/g' compose.yaml.tmp
for key in UPLOAD_LOCATION DB_DATA_LOCATION DB_PASSWORD IMMICH_VERSION; do grep -q "^$key=" .env.tmp; done
sed -i -e "s|^UPLOAD_LOCATION=.*|UPLOAD_LOCATION=$DATA_DIR/immich/library|" \
 -e "s|^DB_DATA_LOCATION=.*|DB_DATA_LOCATION=$DATA_DIR/immich/postgres|" \
 -e "s|^DB_PASSWORD=.*|DB_PASSWORD=$(openssl rand -hex 32)|" \
 -e "s|^IMMICH_VERSION=.*|IMMICH_VERSION=$tag|" .env.tmp
printf '\nTZ=%s\n' "$TIMEZONE" >> .env.tmp
docker compose --env-file .env.tmp -f compose.yaml.tmp config --quiet
mv .env.tmp .env
mv compose.yaml.tmp compose.yaml
printf '%s\n' "$tag" > release.txt
