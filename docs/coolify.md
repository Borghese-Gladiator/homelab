# Optional Coolify
Install only if you want Git-driven application hosting. See https://coolify.io/docs/.
Keep its workloads separate from Dockge-managed infrastructure. Check ports,
proxy configuration and Tailscale access rules before installing. Coolify has
its own control-plane state and backup requirements; this repo does not install
or back it up. Prefer a separate machine or VM if you need strong isolation.
