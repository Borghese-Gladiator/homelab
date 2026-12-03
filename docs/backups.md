# Backups
Provision a separate mounted disk or remote Restic repository. Copy backup.env.example
 to backup.env, edit it, and chmod 600. Create a strong Restic password file
outside Git, chmod 600, and store a recovery copy separately. As root, source
backup.env and run `restic init` once against the intended empty repository.
Run `sudo scripts/backup.sh` and inspect snapshots. This backup stops Immich
writes and other configured apps during the backup; schedule during quiet hours.
It includes an SQL dump, media, deployed configurations and other app data,
not live PostgreSQL files. External libraries outside DATA_DIR are not included;
add those paths if you use them. Keep an independent off-site backup.
Run `sudo scripts/enable-backups.sh` to test and enable the nightly timer.
Check `journalctl -u homelab-backup.service` and `systemctl list-timers`.
Periodically run `restic check` and a staging restore. Retention/prune is manual
until you choose a policy; watch backup capacity. Keep the Restic password safe.
