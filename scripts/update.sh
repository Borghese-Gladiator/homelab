#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
[[ $# == 1 ]] || { echo 'Usage: update.sh STACK'; exit 1; }
case $1 in dockge|beszel|uptime-kuma|homepage|caddy) ;; immich) echo 'Use the version-specific Immich upgrade procedure in docs/setup.md'; exit 1;; *) exit 1;; esac
lock
compose "$1" pull
compose "$1" up -d
compose "$1" ps
