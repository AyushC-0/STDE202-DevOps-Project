# Application Monitoring

Run manually:
    ./scripts/monitor.sh

Default warning thresholds:
- Disk: 80%
- Memory: 80%
- CPU: 80%

Custom thresholds:
    DISK_THRESHOLD=90 MEM_THRESHOLD=85 CPU_THRESHOLD=90 ./scripts/monitor.sh

Log location:
    ~/.local/state/devopsapp/monitor.log

Configurable variables:
- DISK_THRESHOLD
- MEM_THRESHOLD
- CPU_THRESHOLD
- HEALTH_URL
- LOG_FILE

Exit codes:
- 0: All checks healthy
- 1: Threshold exceeded or health check failed
- 2: Configuration or execution error

Cron schedule:
    * * * * * /home/atopc/STDE202-DevOps-Project/scripts/monitor.sh >/dev/null 2>&1

Replace the script path with the actual repository location
when deploying on another server.
