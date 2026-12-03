# Homelab
Single Ubuntu server, native Tailscale, Docker Compose, Immich and Dockge.
Optional Beszel, Uptime Kuma and Homepage. Coolify is intentionally separate.

## Quick start
Clone to `/opt/homelab` on Ubuntu, then run:

    cd /opt/homelab
    sudo cp config.env.example config.env
    sudo chmod 600 config.env
    sudoedit config.env
    sudo ./bootstrap.sh

Configure storage mounts first. See docs/setup.md and docs/networking.md.
Do not upload irreplaceable photos before testing backups and recovery.
Git owns configuration; `/opt/stacks` holds deployed Compose files and runtime
secrets; `/srv/homelab` holds app data by default. Never commit runtime secrets.
Dockge edits to deployed Compose files may be overwritten by deploy.sh: copy
intentional changes back to Git first. Immich's official Compose and env are
fetched together at deployment and preserved on reruns. Pin IMMICH_RELEASE for
new installs; the deployed release is recorded in release.txt.
