#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
lock
source "$ROOT/backup.env"
[[ $# == 2 ]] || { echo 'Usage: restore.sh SNAPSHOT /absolute/empty/staging-directory'; exit 1; }
[[ $2 == /* && $2 != / && ! -e $2 ]] || { echo 'Choose a new absolute staging path'; exit 1; }
mkdir -m 0700 "$2"
restic restore "$1" --target "$2"
echo 'Files staged. Follow docs/disaster-recovery.md; no live files overwritten.'
