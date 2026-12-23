# Application Monitoring

Run manually:
    ./scripts/monitor.sh

Default warning thresholds:
- Disk: 80%
- Memory: 80%
- CPU: 80%

Custom thresholds:
    DISK_THRESHOLD=90 MEM_THRESHOLD=85 CPU_THRESHOLD=90 ./scripts/monitor.sh

Configurable variables:
- DISK_THRESHOLD
- MEM_THRESHOLD
- CPU_THRESHOLD
- HEALTH_URL
- LOG_FILE
- DISK_PATH (defaults to /)

Exit codes:
- 0: All checks healthy
- 1: Threshold exceeded or health check failed
- 2: Configuration or execution error

Manual log: ~/.local/state/devopsapp/monitor.log

Deployed log: /opt/devopsapp/logs/monitor.log

## Automated monitoring

Cron configuration:
    */5 * * * * devopsapp LOG_FILE=/opt/devopsapp/logs/monitor.log /opt/devopsapp/bin/monitor.sh >/dev/null 2>>/opt/devopsapp/logs/monitor.log

The monitor runs every five minutes as devopsapp.
Logs rotate daily, retaining seven rotations.
