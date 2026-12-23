# Troubleshooting Report

## Case 1: Backend Service Failure

- **Symptom:** nginx returned HTTP 502 Bad Gateway.
- **Simulation:** `sudo systemctl stop devopsapp`
- **Diagnosis:** Used curl, ss, systemctl status, journalctl,
  nginx error logs, nginx -t and ufw status.
- **Root cause:** Python service was stopped; port 8000
  was no longer listening.
- **Fix:** `sudo systemctl start devopsapp`
- **Verification:** /health returned HTTP 200 OK.
- **Prevention:** Automated health monitoring and systemd
  restart-on-failure for unexpected crashes.

## Case 2: Incorrect nginx Upstream Port

- **Symptom:** nginx returned HTTP 502 while the backend
  remained healthy.
- **Simulation:** Changed proxy_pass from port 8000 to 8001.
- **Diagnosis:** Direct backend curl returned HTTP 200.
  Socket inspection confirmed port 8000 was listening.
  nginx error logs identified connection refused on port 8001.
- **Root cause:** Incorrect upstream port in nginx configuration.
- **Fix:** Restored the version-controlled nginx configuration,
  validated using nginx -t and reloaded nginx.
- **Verification:** /health returned HTTP 200 OK through nginx.
- **Prevention:** Version-controlled configuration and
  post-deployment endpoint testing.

## Evidence
- [Backend failure](screenshots/14-break-backend-502.png)
- [Backend diagnosis](screenshots/15-diagnose-backend-service.png)
- [Root cause](screenshots/16-backend-root-cause.png)
- [Verified backend recovery](screenshots/17-backend-recovery-verified.png)
- [Incorrect upstream diagnosis](screenshots/20-nginx-root-cause.png)
- [Upstream recovery](screenshots/21-fix-nginx-upstream.png)
