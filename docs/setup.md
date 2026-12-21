# Automated Deployment

Prerequisites:
- Ubuntu with systemd
- A non-root administrator with sudo access
- Internet connectivity for package installation

Run:
    sudo ./setup.sh

After independently verifying SSH key login:
    sudo env HARDEN_SSH=1 ./setup.sh

The script installs dependencies, creates the service user,
deploys the application, configures systemd, nginx, TLS,
UFW and automated monitoring.

Existing environment settings and TLS certificates are
preserved when present. Existing firewall rules are not reset.

Testing: Successfully executed on an existing WSL2 deployment.
All four services were active and HTTP/HTTPS checks passed
with exit code 0. An independent fresh VM was not tested.
