# Setup and updates
1. Verify Ubuntu is supported by Docker. Check `lsblk -f`, `df -h`, and RAM.
2. Mount intended storage persistently in /etc/fstab before bootstrapping.
   Set DATA_DIR in config.env. No disk is formatted by these scripts.
3. Run bootstrap.sh over SSH. Authenticate Tailscale when prompted.
4. Create admin accounts immediately; restrict access rules first.
5. Enable optional apps in config.env and rerun bootstrap. Disabling a flag
   does not remove an existing stack or Serve endpoint; stop it manually.
6. For Beszel, add a local system using /beszel_socket/beszel.sock in the UI,
   copy its KEY and TOKEN into /opt/stacks/beszel/.env as BESZEL_KEY and
   BESZEL_TOKEN, then run `sudo docker compose --profile agent up -d` in that stack.
7. Configure Homepage links using the actual Tailscale DNS name and ports.

## Updates
Back up before updating. For ordinary apps run `sudo scripts/update.sh STACK`.
Image tags for optional services are moving tags; pin tested versions in Git
if exact rebuilds matter. For Immich consult release notes and official upgrade
instructions, download the matching Compose and example env for the target
release, diff against deployed configuration, retain secrets and storage paths,
retain the localhost binding, update IMMICH_VERSION, validate and deploy.
Do not blindly replace the existing .env or downgrade the database.
See https://docs.immich.app/install/upgrading/.
