#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
[[ $EUID == 0 ]] || { echo 'Run with sudo' >&2; exit 1; }
[[ -f $ROOT/config.env ]] || { echo 'Copy config.env.example to config.env first' >&2; exit 1; }
source "$ROOT/config.env"
: "${STACKS_DIR:?}" "${DATA_DIR:?}" "${TIMEZONE:?}"
log() { printf '\n>>> %s\n' "$*"; }
compose() { local stack=$1; shift; (cd "$STACKS_DIR/$stack" && docker compose "$@"); }
lock() { mkdir -p /run/lock; exec 9>/run/lock/homelab.lock; flock -n 9 || { echo 'Another homelab operation is running' >&2; exit 1; }; }
