# Networking
Tailscale runs on the host independently of Docker. Enable MagicDNS and HTTPS
certificates. Use `tailscale serve status` to see actual URLs. No public router
port forwarding or Tailscale Funnel is needed.

Ports: 443 Immich; 8443 Dockge; 8444 Beszel; 8445 Uptime Kuma; 8446 Homepage.
Restrict spouse access to TCP 443 on the server using tailnet grants/ACLs;
restrict TCP 22 and management ports to administrators. Review existing broad
allow rules, which may otherwise grant access. Dockge's Docker socket is
root-equivalent. Beszel agent socket access is also privileged even with :ro.
Do not expose either to untrusted users. SSH key login is recommended; verify
it in a second session before changing password authentication.
For Kuma, add monitors using reachable tailnet URLs or container-host routing;
localhost inside Kuma is not the host. Configure notifications in its UI.
