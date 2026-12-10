#!/usr/bin/env bash
URL="${1:-http://localhost:4499}"
LOG_FILE="app_health.log"
status=$(curl -k -s -o /dev/null -m 5 -w "%{http_code}" "$URL")
ts=$(date '+%F %T')
if [[ "$status" =~ ^[23][0-9][0-9]$ ]]; then
  echo "$ts [UP]   $URL responded with HTTP $status" | tee -a "$LOG_FILE"; exit 0
else
  echo "$ts [DOWN] $URL unavailable (HTTP $status)" | tee -a "$LOG_FILE"; exit 1
fi
