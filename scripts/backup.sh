#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
lock
source "$ROOT/backup.env"
if [[ -n ${BACKUP_MOUNT:-} ]]; then mountpoint -q "$BACKUP_MOUNT" || { echo 'Backup disk not mounted'; exit 1; }; fi
restic snapshots >/dev/null
umask 077
work=$(mktemp -d /var/tmp/homelab-backup.XXXXXX)
stopped=()
immich_stopped=false
cleanup() {
  local rc=$?; trap - EXIT
  for stack in "${stopped[@]}"; do compose "$stack" start || rc=1; done
  if [[ $immich_stopped == true ]]; then compose immich start immich-server || rc=1; fi
  rm -rf -- "$work"
  exit "$rc"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# Stop writers for a consistent database/media snapshot.
if [[ -n $(compose immich ps --status running -q immich-server) ]]; then
  immich_stopped=true
  compose immich stop immich-server
fi
compose immich exec -T database sh -c 'pg_dump --clean --if-exists -U "$POSTGRES_USER" -d "$POSTGRES_DB"' | gzip > "$work/immich.sql.gz"
for stack in dockge uptime-kuma beszel homepage; do
  [[ -f $STACKS_DIR/$stack/compose.yaml ]] || continue
  if [[ -n $(compose "$stack" ps --status running -q) ]]; then
    stopped+=("$stack")
    compose "$stack" stop
  fi
done
# Include configuration and secrets in encrypted repository; exclude live PG files.
restic backup "$ROOT/config.env" "$STACKS_DIR" "$DATA_DIR" "$work/immich.sql.gz" --exclude "$DATA_DIR/immich/postgres" --tag homelab
