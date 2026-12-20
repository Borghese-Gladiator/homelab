# Custom sites
Sites live in a private repo. Its CI builds a Docker image and pushes it to GHCR.
This repo only lists which images to run; it never builds them.

## Add a site
1. Edit `stacks/sites/sites.conf`: `<name> <image> <container-port> <host-port>`
   e.g. `blog ghcr.io/you/blog:latest 80 9001`.
2. Commit, `git pull` on the server, then `sudo bash scripts/sites-sync.sh`.
3. Open `https://<tailscale-host>/blog/`.

`sites-sync.sh` writes `/opt/stacks/sites/compose.yaml` (one container per line,
published on `127.0.0.1:<host-port>`), writes a Caddy route per site into
`/opt/stacks/caddy/sites.d/`, pulls images, restarts only changed containers and
reloads Caddy. Removing a line removes its container and route.

## Auto-update (pull model)
`sudo bash scripts/enable-sites.sh` installs a systemd timer that runs the sync
every 5 minutes. With a moving tag like `:latest`, pushing from the private repo
deploys within minutes; pin a tag or digest in `sites.conf` for manual releases.

## Private images
Create a GitHub classic token with only `read:packages`, and set `GHCR_USER` and
`GHCR_TOKEN` in `config.env`. Public images need nothing.

## Constraints
- Sites are served under `/<name>/` with the prefix stripped. Static sites must
  use relative asset links; backend apps need a configurable base path.
  Otherwise give the app its own `tailscale serve --https=<port>` instead.
- Backends needing a database or volumes: not covered by `sites.conf`. Use a
  separate stack under `stacks/` and add a snippet to `sites.d/` by hand
  (see the example in `stacks/caddy/Caddyfile`; hand-written snippets are never
  deleted by the sync).
- Everything is tailnet-only; there is no public exposure.
