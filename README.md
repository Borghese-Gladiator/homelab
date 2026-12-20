# Homelab

Infrastructure as code for a single Ubuntu home server, prioritizing simplicity, maintainability, and recoverability.

## Services

| Service | Purpose | Enabled by default |
|---|---|---|
| Docker & Docker Compose | Container runtime | Yes |
| Tailscale | Private remote networking | Yes |
| Immich | Photo and video management | Yes |
| Dockge | Docker Compose management UI | Yes |
| Beszel | Server resource monitoring | No |
| Uptime Kuma | Service availability monitoring | No |
| Homepage | Application dashboard | No |

Coolify is intentionally separate and may be installed later for hosting personal applications.

## Prerequisites

- A machine running Ubuntu Server
- SSH access to the server
- A user with `sudo` privileges
- Internet connectivity
- A Tailscale account
- Sufficient storage for application data

Configure any dedicated storage drives and mounts before running the bootstrap script.

## Initial setup

All commands below should be executed on the Ubuntu server via SSH.

### 1. Connect to the server

From your local computer:

```bash
ssh username@server-ip
```

### 2. Install Git

```bash
sudo apt update
sudo apt install -y git
```

### 3. Clone the repository

```bash
sudo mkdir -p /opt/homelab
sudo chown "$USER":"$USER" /opt/homelab

git clone https://github.com/YOUR_USERNAME/homelab.git /opt/homelab
```

For a private repository, configure GitHub authentication before cloning.

### 4. Configure the infrastructure

Enter the repository directory:

```bash
cd /opt/homelab
```

Create the local configuration file:

```bash
cp -n config.env.example config.env
chmod 600 config.env
nano config.env
```

Review the storage paths, enabled services, and Immich release before proceeding.

### 5. Bootstrap the server

From inside `/opt/homelab`:

```bash
sudo bash bootstrap.sh
```

The bootstrap script installs the system dependencies, Docker, Tailscale, and enabled application stacks.

Follow the interactive Tailscale authentication instructions when prompted.

### 6. Verify the installation

```bash
sudo bash scripts/health-check.sh

sudo docker ps
tailscale status
sudo tailscale serve status
```

Complete the initial administrator account setup for Immich and Dockge.

## Everyday management

All subsequent management commands should be executed from the repository directory:

```bash
cd /opt/homelab
```

| Task | Command |
|---|---|
| Bootstrap infrastructure | `sudo bash bootstrap.sh` |
| Pull repository changes | `git pull` |
| Deploy configuration changes | `sudo bash scripts/deploy.sh` |
| Check server health | `sudo bash scripts/health-check.sh` |
| Update an application | `sudo bash scripts/update.sh <stack>` |
| Sync custom sites | `sudo bash scripts/sites-sync.sh` |
| Run a backup | `sudo bash scripts/backup.sh` |
| Enable scheduled backups | `sudo bash scripts/enable-backups.sh` |
| Restore backup files | `sudo bash scripts/restore.sh` |

## Infrastructure development workflow

Make infrastructure changes locally, commit them to Git, and deploy them to the server.

**On your local computer:**

```bash
git add .
git commit -m "Update infrastructure"
git push
```

**On the Ubuntu server:**

```bash
cd /opt/homelab
git pull
sudo bash scripts/deploy.sh
```

Rerun `bootstrap.sh` when changing system-level dependencies or infrastructure setup. For ordinary application configuration changes, use `deploy.sh`.

## Server directory structure

| Directory | Purpose |
|---|---|
| `/opt/homelab` | Version-controlled infrastructure repository |
| `/opt/stacks` | Deployed Docker Compose files and runtime secrets |
| `/srv/homelab` | Persistent application data by default |

Git is the source of truth for infrastructure configuration. Runtime secrets and persistent application data must never be committed to Git.

Dockge edits to deployed Compose files may be overwritten by `deploy.sh`. Copy intentional configuration changes back into the Git repository before redeploying.

## Immich version management

Immich's official Docker Compose file and environment template are fetched together during deployment and preserved on subsequent bootstrap runs.

Pin `IMMICH_RELEASE` in `config.env` for reproducible new installations. The deployed release is recorded in `release.txt`.

Review Immich's release notes and back up application data before upgrading.

## Backups and disaster recovery

Configure a separate backup destination and test both backup and recovery procedures.

**Do not upload irreplaceable photos before testing backups and recovery.**

Backups must include both Immich's media files and its database.

## Documentation

- [Server setup](docs/setup.md)
- [Networking and Tailscale](docs/networking.md)
- [Backup configuration](docs/backups.md)
- [Custom sites](docs/sites.md)
- [Disaster recovery](docs/disaster-recovery.md)
- [Optional Coolify setup](docs/coolify.md)