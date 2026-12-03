#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/scripts/common.sh"
lock
bash "$ROOT/scripts/install-packages.sh"
bash "$ROOT/scripts/install-docker.sh"
bash "$ROOT/scripts/install-tailscale.sh"
bash "$ROOT/scripts/deploy.sh"
bash "$ROOT/scripts/networking.sh"
bash "$ROOT/scripts/health-check.sh"
