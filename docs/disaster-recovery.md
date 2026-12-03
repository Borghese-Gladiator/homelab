# Disaster recovery
1. Provision a replacement server and mount storage. Recover Git, Restic credentials,
   and backup.env. Install host packages, Docker and Tailscale independently;
   do not bootstrap fresh Immich over restored data.
2. List snapshots with Restic. Run `sudo scripts/restore.sh SNAPSHOT /srv/recovery-test`.
   This stages files only; it never overwrites the live server.
3. Inspect the staged tree. Recover config.env, deployed Compose and .env files,
   and application data to their original paths while apps are stopped. Locate
   the SQL dump under the staged var/tmp/homelab-backup.* directory.
4. Restore Immich using the backed-up release and a fresh empty PostgreSQL
   data directory. Follow the official version-specific restore procedure at
   https://docs.immich.app/administration/backup-and-restore/ (including any
   required SQL transformations and database initialization sequence).
   Never import into an existing production database blindly.
5. Start applications, validate accounts, albums and random original photos.
   Reconfigure Tailscale access and test remote clients.
6. Record a successful recovery test before deleting original copies.
