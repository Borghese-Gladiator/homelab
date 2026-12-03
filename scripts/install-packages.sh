#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
apt-get update
apt-get install -y ca-certificates curl git jq openssl htop ncdu tmux rsync smartmontools restic unattended-upgrades util-linux
printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/52homelab-security
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer
timedatectl set-timezone "$TIMEZONE"
