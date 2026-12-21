<div align="center">

# STDE202 — DevOps 1

### Secure deployment. Automated operations. Reproducible infrastructure.

An end-to-end DevOps engineering project built on **Ubuntu 24.04 LTS (WSL2)** — from provisioning a Linux server to deploying, securing, monitoring and recovering a live Python application.

![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04_LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Nginx](https://img.shields.io/badge/nginx-1.24-009639?style=for-the-badge&logo=nginx&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-Automation-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Git](https://img.shields.io/badge/Git-Feature_Workflow-F05032?style=for-the-badge&logo=git&logoColor=white)
![Systemd](https://img.shields.io/badge/systemd-Managed_Service-222222?style=for-the-badge&logo=linux&logoColor=white)

**Ayush Choudhury** · **2024SEOPVUGP0088**  
Vijaybhoomi School of Science and Technology · End-Term Project · December 2026

[Architecture](#architecture) · [Quick Start](#quick-start) · [Verification](#verification) · [Monitoring](#monitoring) · [Troubleshooting](#troubleshooting) · [Git Workflow](#git-workflow)

</div>

---

## Overview

This repository demonstrates how a DevOps engineer takes a simple web application from source code to a **secure, managed and observable service**. Rather than exposing the Python application directly, the deployment uses nginx as a reverse proxy, terminates HTTPS at nginx, and runs the backend as a non-login service user under systemd.

The entire infrastructure is documented and provisioned using version-controlled configuration and shell scripts.

| Capability | Implementation |
| --- | --- |
| Deployment | Python HTTP application managed by systemd |
| Reverse proxy | nginx with HTTP and self-signed HTTPS |
| Security | Restricted service account, SSH keys, UFW, private backend |
| Observability | CPU, memory, disk and application health monitoring |
| Automation | Repeatable `setup.sh` and scheduled cron checks |
| Collaboration | Feature branches, pull requests and documented conflict resolution |

## Architecture

```mermaid
flowchart LR
    CLIENT["Browser / curl"]
    REPO["GitHub repository"] --> SETUP["setup.sh"]
    subgraph WSL["WSL2 · Ubuntu 24.04 LTS"]
        direction LR
        UFW["UFW firewall<br/>22 · 80 · 443 TCP"]
        NGINX["nginx reverse proxy<br/>HTTP :80<br/>HTTPS :443"]
        APP["Python web application<br/>127.0.0.1:8000<br/>/ and /health"]
        SYSTEMD["systemd<br/>devopsapp service"]
        CRON["cron · monitor.sh"]
        LOG["Timestamped logs"]
        UFW --> NGINX
        NGINX -->|"HTTP over loopback"| APP
        SYSTEMD -. "Manages process" .-> APP
        CRON -. "GET /health" .-> NGINX
        CRON --> LOG
    end
    CLIENT -->|"HTTP / HTTPS ingress"| UFW
    SETUP -. "Provisions" .-> SYSTEMD
    SETUP -. "Configures" .-> NGINX
    classDef client fill:#e8faf5,stroke:#159a80,color:#124b40;
    classDef proxy fill:#e9f3ff,stroke:#397bb8,color:#164c79;
    classDef host fill:#f1f3f5,stroke:#89949f,color:#243746;
    class CLIENT,APP,CRON client;
    class NGINX,UFW proxy;
    class REPO,SETUP,SYSTEMD,LOG host;
```

### Network and request flow

1. **Resolution and routing:** DNS resolves a public hostname to an IP address. In this local deployment, `localhost` resolves to the loopback interface (`127.0.0.1`).
2. **TCP transport:** A connection is established on port `80` or `443` using the TCP three-way handshake.
3. **TLS:** HTTPS encrypts the connection between the client and nginx. The lab certificate can be explicitly trusted using `curl --cacert`.
4. **Reverse proxy:** nginx forwards the HTTP request to the Python backend on `127.0.0.1:8000` and returns the application's response to the client.
5. **Operations:** systemd manages the backend process; cron periodically runs the monitoring script to check server resources and `/health`.

| Port | Service | Exposure |
| :---: | --- | --- |
| `22/tcp` | OpenSSH | Allowed by UFW |
| `80/tcp` | nginx HTTP | Allowed by UFW |
| `443/tcp` | nginx HTTPS | Allowed by UFW |
| `8000/tcp` | Python backend | **Loopback only** |

> The diagram represents the intended ingress and management architecture. Localhost tests use the Linux loopback interface and do not independently demonstrate external firewall enforcement on the Windows host.

## Quick Start

### Prerequisites

- Ubuntu 24.04 LTS or a compatible Ubuntu VM with systemd enabled.
- A non-root administrator with `sudo` access.
- Git and internet connectivity for package installation.

Verify systemd before provisioning:

```bash
systemctl is-system-running
```

### 1. Clone the repository

```bash
git clone https://github.com/AyushC-0/STDE202-DevOps-Project.git
cd STDE202-DevOps-Project
```

### 2. Provision and deploy

```bash
sudo ./setup.sh
```

The script installs dependencies, provisions the service user and deployment directories, installs the Python application, configures systemd and nginx, generates TLS certificates if needed, configures UFW, and schedules monitoring. It preserves an existing environment file and certificate pair.

> [!IMPORTANT]
> Run the provisioning script only on a dedicated lab server or VM. It enables UFW, changes its default policies and restarts project services. The default execution skips SSH hardening to avoid accidentally locking out the administrator.

After separately configuring an authorized SSH public key, testing key login in another terminal, and retaining a recovery session, apply SSH hardening:

```bash
sudo env HARDEN_SSH=1 ./setup.sh
```

### 3. Access the application

| Endpoint | Purpose |
| --- | --- |
| `http://localhost/` | Application root |
| `https://localhost/` | TLS-encrypted access |
| `http://localhost/health` | Application health probe |
| `http://127.0.0.1:8000/health` | Direct backend diagnostic (local only) |

```bash
curl -i http://localhost/health
sudo curl --cacert /etc/nginx/ssl/devopsapp.crt -i https://localhost/health
```

Expected health response:

```json
{"status": "healthy"}
```

The certificate is **self-signed for local testing**. A public production deployment should use a trusted CA certificate and an appropriate hostname.

## Configuration

The application separates source code from deployment configuration.

| File | Responsibility |
| --- | --- |
| [`config/app.json`](config/app.json) | Application settings and response message |
| [`.env.example`](.env.example) | Documented environment variable template |
| [`config/devopsapp.service`](config/devopsapp.service) | Service identity, startup, automatic restart and logging |
| [`config/devopsapp.nginx`](config/devopsapp.nginx) | HTTP/HTTPS reverse proxy configuration |
| [`config/00-devopsapp-ssh.conf`](config/00-devopsapp-ssh.conf) | SSH hardening policy |

```dotenv
PORT=8000
APP_ENV=production
CONFIG_PATH=/opt/devopsapp/config/app.json
```

The real environment file is stored at `/opt/devopsapp/config/.env` with mode `600`. Its contents and private TLS/SSH keys must never be committed. If changing `PORT`, update the nginx upstream configuration to match.

### Security model

- **Least privilege:** `devopsapp` is a dedicated non-login service account. Root owns deployment code and configuration; the service user owns only the logs directory.
- **Filesystem permissions:** directories `750`, app/config files `640`, environment file `600`.
- **SSH:** key-based login enabled; password, keyboard-interactive and root login disabled after safe testing.
- **Firewall:** default deny incoming, allow outgoing; only SSH, HTTP and HTTPS TCP ports are explicitly allowed in the lab.
- **Backend isolation:** Python listens on `127.0.0.1:8000`, not an externally accessible address.

## Verification

The following results were recorded during the WSL2 lab deployment:

| Test | Command / Evidence | Observed result |
| --- | --- | --- |
| Application service | `systemctl status devopsapp` | Active and enabled |
| nginx configuration | `sudo nginx -t` | Syntax valid |
| HTTP / HTTPS | `curl` to `/health` | `200 OK`, healthy |
| Invalid endpoint | `curl http://localhost/notfound` | `404 Not Found` |
| Listening ports | `sudo ss -tulpn` | 22, 80, 443; backend on loopback 8000 |
| Firewall | `sudo ufw status verbose` | Active; deny incoming |
| SSH policy | `sudo sshd -T` + fresh key login | Key login verified after hardening |
| Network and DNS | `ping -c 3 8.8.8.8`, `dig example.com A` | 0% packet loss; DNS resolved |
| Setup rerun | `sudo env HARDEN_SSH=1 ./setup.sh` | Exit `0`; four active services, endpoints healthy |

To inspect the live deployment:

```bash
sudo systemctl status devopsapp nginx ssh cron --no-pager
sudo ss -tulpn
sudo nginx -t
sudo ufw status verbose
sudo journalctl -u devopsapp -n 20 --no-pager
```

## Monitoring

[`scripts/monitor.sh`](scripts/monitor.sh) collects resource metrics, validates the application's JSON health response, records ISO-style timestamps, and emits warnings when configured thresholds are reached.

```bash
./scripts/monitor.sh
```

**Recorded sample from the healthy lab environment:**

```text
[INFO] Starting monitoring checks
[OK] Disk usage: 2%
[OK] Memory usage: 13%
[OK] CPU usage: 0%
[OK] Application health endpoint is healthy
[INFO] Monitoring completed with exit code 0
```

The actual script prefixes every log entry with a timestamp. Resource readings vary at runtime.

### Thresholds and exit codes

| Variable | Default |
| --- | --- |
| `DISK_THRESHOLD` | 80% |
| `MEM_THRESHOLD` | 80% |
| `CPU_THRESHOLD` | 80% |
| `HEALTH_URL` | `http://localhost/health` |
| `LOG_FILE` | `$HOME/.local/state/devopsapp/monitor.log` |

Test the warning path without overloading the system:

```bash
DISK_THRESHOLD=0 MEM_THRESHOLD=0 CPU_THRESHOLD=0 ./scripts/monitor.sh
echo "Exit code: $?"
```

| Exit code | Meaning |
| :---: | --- |
| `0` | All checks passed |
| `1` | Threshold reached or application health check failed |
| `2` | Configuration or execution error |

### Scheduled monitoring

The setup script installs a cron entry at `/etc/cron.d/devopsapp-monitor` that runs the deployed monitor every five minutes under `devopsapp`.

```bash
sudo cat /etc/cron.d/devopsapp-monitor
sudo tail -n 10 /opt/devopsapp/logs/monitor.log
```

## Troubleshooting

Two deliberate incidents were introduced to demonstrate systematic diagnosis and recovery.

| Incident | Symptom | Root cause | Recovery |
| --- | --- | --- | --- |
| Backend outage | HTTP `502 Bad Gateway` | `devopsapp` stopped; upstream port `8000` unavailable | Start the service, wait for readiness and verify health |
| nginx upstream error | HTTP `502` despite direct backend `200` | `proxy_pass` pointed to port `8001` instead of `8000` | Restore tracked nginx config, validate, reload, retest |

### Repeatable diagnostic sequence

```bash
curl -i http://localhost/health
curl -i http://127.0.0.1:8000/health
sudo ss -tulpn
sudo systemctl status devopsapp --no-pager
sudo journalctl -u devopsapp -n 20 --no-pager
sudo tail -n 10 /var/log/nginx/devopsapp-error.log
sudo nginx -t
sudo ufw status
```

> **Key lesson:** `nginx -t` validates syntax, not upstream connectivity. A service marked `active` may also need a short period to become ready. Always verify the actual HTTP endpoint after restarting or reloading services.

Read the [full incident report](docs/troubleshooting.md).

## Git Workflow

The project uses meaningful commits, isolated feature branches and pull-request-based integration rather than building every change directly on `main`.

```mermaid
flowchart TD
    M["main · stable project"] --> F1["feature/health-monitor"]
    F1 --> P1["PR #1 · monitoring"]
    P1 --> M1["main · monitoring merged"]
    M1 --> F2["feature/setup-script"]
    F2 --> P2["PR #2 · deployment automation"]
    P2 --> I["main · setup merged"]
    I --> C["Independent README edits"]
    C --> R["Resolve content conflict"]
    R --> P3["PR #3 · documentation"]
    P3 --> FINAL["main · final documentation"]
```

| Pull request | Feature | Result |
| --- | --- | --- |
| [#1](https://github.com/AyushC-0/STDE202-DevOps-Project/pull/1) | Resource and health monitoring | Merged |
| [#2](https://github.com/AyushC-0/STDE202-DevOps-Project/pull/2) | Automated server setup | Merged |
| [#3](https://github.com/AyushC-0/STDE202-DevOps-Project/pull/3) | Resolved README conflict | Merged |

The repository has more than eight meaningful commits covering initialization, application/configuration, systemd, nginx/TLS, server security, troubleshooting, monitoring and deployment automation. A deliberate README conflict was resolved by combining both branches' changes, removing the conflict markers, staging the file and committing the resolution.

### Versioned release

The assignment requires an annotated `v1.0` tag and GitHub release. Release publication was not verified in the supplied lab evidence. Once `main` contains the final documentation and has been pushed, check available tags:

```bash
git log --oneline --graph --all
git tag -n
```

If `v1.0` does not already exist, create and push it:

```bash
git tag -a v1.0 -m "STDE202 DevOps project release"
git push origin v1.0
```

Publish the associated GitHub release from the repository's **Releases** page.

## Repository Structure

```text
STDE202-DevOps-Project/
├── app/
│   └── server.py
├── config/
│   ├── app.json
│   ├── devopsapp.service
│   ├── devopsapp.nginx
│   └── 00-devopsapp-ssh.conf
├── scripts/
│   └── monitor.sh
├── docs/
│   ├── setup.md
│   ├── security.md
│   ├── monitoring.md
│   ├── troubleshooting.md
│   ├── merge-conflict.md
│   └── screenshots/
├── .env.example
├── .gitignore
├── setup.sh
└── README.md
```

## Technical Documentation

| Document | What it covers |
| --- | --- |
| [Deployment](docs/setup.md) | Automated server setup and safe execution |
| [Security](docs/security.md) | SSH hardening, permissions and firewall |
| [Monitoring](docs/monitoring.md) | Health checks, thresholds, logs and cron |
| [Troubleshooting](docs/troubleshooting.md) | Failure simulation, diagnosis and recovery |
| [Merge conflict](docs/merge-conflict.md) | Git conflict reproduction and resolution |

## Scope and Limitations

The deployment, security configuration, tests, failure recovery and setup rerun were performed in **WSL2**. The repeatable setup completed successfully on the existing Ubuntu environment; a separate fresh VM was not tested. The HTTPS certificate is self-signed, and Windows host networking and public internet exposure are outside the scope of this lab.

---

<div align="center">

**Built by Ayush Choudhury**  
2024SEOPVUGP0088 · STDE202 (DevOps 1) · End-Term Project

<sub>Deploy reproducibly. Operate securely. Recover with confidence.</sub>

</div>
