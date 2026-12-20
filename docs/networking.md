# Networking
Tailscale runs on the host independently of Docker. Enable MagicDNS and HTTPS
certificates. Use `tailscale serve status` to see actual URLs. No public router
port forwarding or Tailscale Funnel is needed.

Ports: 443 Caddy (Homepage at /, custom sites at /<name>/ via stacks/caddy/sites.d); 8443 Dockge; 8444 Beszel; 8445 Uptime Kuma;
8446 Immich. The household is trusted to view every service, so no per-port
grants are needed for them; keep TCP 22 limited to administrators. Review
existing broad allow rules. Dockge's Docker socket is root-equivalent, and the
Beszel agent socket access is also privileged even with :ro, so the Dockge and
Beszel logins must stay private. Do not expose either to untrusted users.
SSH key login is recommended; verify it in a second session before changing password authentication.
Kuma runs on the host network, so add monitors with http://127.0.0.1:<port>. Configure notifications in its UI.
