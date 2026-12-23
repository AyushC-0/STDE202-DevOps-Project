#!/usr/bin/env bash
set -euo pipefail

log() { echo "[SETUP] $*"; }
fail() { echo "[ERROR] $*" >&2; exit 1; }
trap 'echo "[ERROR] Setup failed at line $LINENO" >&2' ERR

[[ $EUID -eq 0 ]] || fail "Run using sudo."
[[ -d /run/systemd/system ]] || fail "Systemd must be enabled."

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR=/opt/devopsapp

export DEBIAN_FRONTEND=noninteractive

log "Installing required packages"
apt-get update
apt-get install -y git nginx python3 curl dnsutils \
    iputils-ping iproute2 ufw openssh-server openssl cron logrotate

log "Creating dedicated service user"
getent group devopsapp >/dev/null || groupadd --system devopsapp

if ! id devopsapp >/dev/null 2>&1; then
    useradd --system --gid devopsapp --no-create-home \
        --shell /usr/sbin/nologin devopsapp
fi

[[ "$(id -gn devopsapp)" == devopsapp ]] || fail "Unexpected service user group."

log "Creating deployment directories"
install -d -o root -g devopsapp -m 750 \
    "$APP_DIR" "$APP_DIR/app" "$APP_DIR/config" "$APP_DIR/bin"

install -d -o devopsapp -g devopsapp -m 750 "$APP_DIR/logs"

log "Installing application and configuration"
install -o root -g devopsapp -m 640 \
    "$ROOT/app/server.py" "$APP_DIR/app/server.py"

install -o root -g devopsapp -m 640 \
    "$ROOT/config/app.json" "$APP_DIR/config/app.json"

if [[ ! -f "$APP_DIR/config/.env" ]]; then
    install -o root -g root -m 600 \
        "$ROOT/.env.example" "$APP_DIR/config/.env"
fi

chown root:root "$APP_DIR/config/.env"
chmod 600 "$APP_DIR/config/.env"

log "Configuring systemd service"
install -m 644 "$ROOT/config/devopsapp.service" \
    /etc/systemd/system/devopsapp.service

systemctl daemon-reload
systemctl enable devopsapp
systemctl restart devopsapp

log "Configuring TLS certificate"
install -d -o root -g root -m 700 /etc/nginx/ssl

if [[ ! -f /etc/nginx/ssl/devopsapp.crt || ! -f /etc/nginx/ssl/devopsapp.key ]]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/devopsapp.key \
        -out /etc/nginx/ssl/devopsapp.crt \
        -subj "/CN=localhost" \
        -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
fi

chmod 600 /etc/nginx/ssl/devopsapp.key

log "Installing nginx reverse proxy"
SITE=/etc/nginx/sites-available/devopsapp
LINK=/etc/nginx/sites-enabled/devopsapp

install -m 644 "$ROOT/config/devopsapp.nginx" "$SITE"

if [[ ! -e "$LINK" && ! -L "$LINK" ]]; then
    ln -s "$SITE" "$LINK"
fi

[[ "$(readlink -f "$LINK")" == "$SITE" ]] || fail "Unexpected nginx site link."

rm -f /etc/nginx/sites-enabled/default

nginx -t || fail "Nginx configuration is invalid."

systemctl enable --now nginx
systemctl reload nginx

log "Configuring SSH server"
systemctl enable --now ssh

if [[ "${HARDEN_SSH:-0}" == 1 ]]; then
    ADMIN="${SUDO_USER:-}"
    [[ -n "$ADMIN" && "$ADMIN" != root ]] ||
        fail "Use sudo from a non-root administrator account."

    ADMIN_HOME="$(getent passwd "$ADMIN" | cut -d: -f6)"
    [[ -s "$ADMIN_HOME/.ssh/authorized_keys" ]] ||
        fail "No authorized SSH key found."

    if [[ ! -f /etc/ssh/sshd_config.stde202.bak ]]; then
        cp -a /etc/ssh/sshd_config /etc/ssh/sshd_config.stde202.bak
    fi

    install -m 644 "$ROOT/config/00-devopsapp-ssh.conf" \
        /etc/ssh/sshd_config.d/00-devopsapp-ssh.conf

    sshd -t || fail "SSH configuration validation failed."
    systemctl reload ssh
else
    log "SSH hardening skipped until key login is verified."
fi

log "Configuring firewall"
ufw default deny incoming
ufw default allow outgoing

for port in 22 80 443; do
    ufw allow "$port/tcp"
done

ufw --force enable

log "Installing automated monitoring"
install -o root -g devopsapp -m 750 \
    "$ROOT/scripts/monitor.sh" "$APP_DIR/bin/monitor.sh"

cat > /etc/cron.d/devopsapp-monitor <<'CRON'
*/5 * * * * devopsapp LOG_FILE=/opt/devopsapp/logs/monitor.log /opt/devopsapp/bin/monitor.sh >/dev/null 2>>/opt/devopsapp/logs/monitor.log
CRON

chmod 644 /etc/cron.d/devopsapp-monitor
systemctl enable --now cron

log "Installing monitor log rotation"
install -m 644 "$ROOT/config/devopsapp-monitor.logrotate" \
    /etc/logrotate.d/devopsapp-monitor
systemctl enable --now logrotate.timer

log "Verifying deployed services"
systemctl is-active devopsapp nginx ssh cron

log "Testing HTTP endpoint"
curl -fsS --retry 5 --retry-connrefused http://localhost/health
echo

log "Testing HTTPS endpoint"
curl -fsS --cacert /etc/nginx/ssl/devopsapp.crt https://localhost/health
echo

log "Setup completed successfully."
