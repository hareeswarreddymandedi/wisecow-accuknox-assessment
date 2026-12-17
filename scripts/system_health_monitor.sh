#!/usr/bin/env bash
set -euo pipefail

CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
PROC_THRESHOLD="${PROC_THRESHOLD:-300}"
LOG_FILE="${LOG_FILE:-./system_health.log}"

TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"
ALERT_COUNT=0

log() {
    local level="$1"
    local message="$2"
    echo "[$TIMESTAMP] [$level] $message" | tee -a "$LOG_FILE"
}

CPU_IDLE=$(top -bn1 | awk -F'id,' '/Cpu\(s\)/ { split($1, a, ","); print a[length(a)] }' | awk '{print $1}')
CPU_USAGE=$(awk -v idle="${CPU_IDLE:-0}" 'BEGIN { printf "%.0f", 100 - idle }')
MEM_USAGE=$(free | awk '/^Mem:/ { printf "%.0f", ($3 / $2) * 100 }')
DISK_USAGE=$(df -P / | awk 'NR==2 { gsub("%", "", $5); print $5 }')
PROC_COUNT=$(ps -e --no-headers | wc -l | tr -d ' ')

log "INFO" "Metrics -> CPU: ${CPU_USAGE}% | Memory: ${MEM_USAGE}% | Disk(/): ${DISK_USAGE}% | Processes: ${PROC_COUNT}"

if (( CPU_USAGE > CPU_THRESHOLD )); then
    log "ALERT" "High CPU usage detected: ${CPU_USAGE}% (threshold: ${CPU_THRESHOLD}%)"
    ((ALERT_COUNT++))
fi

if (( MEM_USAGE > MEM_THRESHOLD )); then
    log "ALERT" "High Memory usage detected: ${MEM_USAGE}% (threshold: ${MEM_THRESHOLD}%)"
    ((ALERT_COUNT++))
fi

if (( DISK_USAGE > DISK_THRESHOLD )); then
    log "ALERT" "High Disk usage on / detected: ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%)"
    ((ALERT_COUNT++))
fi

if (( PROC_COUNT > PROC_THRESHOLD )); then
    log "ALERT" "High process count detected: ${PROC_COUNT} (threshold: ${PROC_THRESHOLD})"
    ((ALERT_COUNT++))
fi

if (( ALERT_COUNT == 0 )); then
    log "OK" "All system health metrics are within normal thresholds."
    exit 0
else
    log "WARN" "Health check finished with ${ALERT_COUNT} alert(s). Top 5 CPU processes:"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG_FILE"
    exit 1
fi
