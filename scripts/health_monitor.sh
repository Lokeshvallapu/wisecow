#!/usr/bin/env bash
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
PROC_THRESHOLD=300
LOG_FILE="$HOME/system_health.log"

log_alert() {
  local msg="$(date '+%F %T') [ALERT] $1"
  echo "$msg" | tee -a "$LOG_FILE"
}

cpu_idle=$(top -bn1 | grep "Cpu(s)" | sed 's/.*, *\([0-9.]*\) *id.*/\1/')
cpu_usage=$(awk "BEGIN {printf \"%.0f\", 100 - $cpu_idle}")
mem_usage=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')
disk_usage=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
proc_count=$(ps -e --no-headers | wc -l)

[ "$cpu_usage"  -gt "$CPU_THRESHOLD"  ] && log_alert "CPU usage ${cpu_usage}% > ${CPU_THRESHOLD}%"
[ "$mem_usage"  -gt "$MEM_THRESHOLD"  ] && log_alert "Memory usage ${mem_usage}% > ${MEM_THRESHOLD}%"
[ "$disk_usage" -gt "$DISK_THRESHOLD" ] && log_alert "Disk usage ${disk_usage}% > ${DISK_THRESHOLD}%"
[ "$proc_count" -gt "$PROC_THRESHOLD" ] && log_alert "Process count ${proc_count} > ${PROC_THRESHOLD}"

echo "$(date '+%F %T') [INFO] CPU=${cpu_usage}% MEM=${mem_usage}% DISK=${disk_usage}% PROCS=${proc_count}" | tee -a "$LOG_FILE"
