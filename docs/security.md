# Server Security

## SSH
- Ed25519 key-based authentication
- Password and keyboard-interactive authentication disabled
- Root SSH login disabled
- Key login verified before and after hardening
- Original SSH configuration backed up

## Firewall
- Default incoming policy: deny
- Default outgoing policy: allow
- Allowed TCP ports: 22 (SSH), 80 (HTTP), 443 (HTTPS)
- Firewall enabled on startup

## UFW Configuration
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable

## WSL2 Limitation
Security was verified within the WSL2 Ubuntu environment.
Windows host firewall and external network access are separate.
