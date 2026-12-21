#!/usr/bin/env bash
set -euo pipefail
umask 077

DISK_THRESHOLD=${DISK_THRESHOLD:-80}
MEM_THRESHOLD=${MEM_THRESHOLD:-80}
CPU_THRESHOLD=${CPU_THRESHOLD:-80}
HEALTH_URL=${HEALTH_URL:-http://localhost/health}
LOG_FILE=${LOG_FILE:-$HOME/.local/state/devopsapp/monitor.log}
EXIT_CODE=0

for threshold in "$DISK_THRESHOLD" "$MEM_THRESHOLD" "$CPU_THRESHOLD"; do
    if [[ ! "$threshold" =~ ^(0|[1-9][0-9]?|100)$ ]]; then
        echo "ERROR: Thresholds must be integers from 0 to 100." >&2
        exit 2
    fi
done

mkdir -p "$(dirname "$LOG_FILE")"

log() {
    printf '%s [%s] %s\n' "$(date -Is)" "$1" "$2" | tee -a "$LOG_FILE"
}

check() {
    if (( $2 >= $3 )); then
        log WARNING "$1: $2% (threshold: $3%)"
        EXIT_CODE=1
    else
        log OK "$1: $2%"
    fi
}

trap 'echo "ERROR: Monitoring failed at line $LINENO" >&2; exit 2' ERR

DISK=$(df -P /opt/devopsapp | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
MEM=$(free | awk '/^Mem:/ {printf "%d",100*($2-$7)/$2}')

cpu_sample() {
    awk '/^cpu / {
        total=0
        for(i=2;i<=9;i++) total+=$i
        print total, $5+$6
        exit
    }' /proc/stat
}

read -r total1 idle1 < <(cpu_sample)
sleep 1
read -r total2 idle2 < <(cpu_sample)

CPU=$((100*((total2-total1)-(idle2-idle1))/(total2-total1)))

log INFO "Starting monitoring checks"

check "Disk usage" "$DISK" "$DISK_THRESHOLD"
check "Memory usage" "$MEM" "$MEM_THRESHOLD"
check "CPU usage" "$CPU" "$CPU_THRESHOLD"

if curl -fsS --max-time 5 "$HEALTH_URL" |
   python3 -c 'import sys,json; sys.exit(json.load(sys.stdin).get("status") != "healthy")' 2>/dev/null; then
    log OK "Application health endpoint is healthy"
else
    log WARNING "Application health check failed"
    EXIT_CODE=1
fi

log INFO "Monitoring completed with exit code $EXIT_CODE"
exit "$EXIT_CODE"
