#!/usr/bin/env bash

# CPU monitoring
# Monitor CPU utilization and print a warning if it exceeds a configurable threshold.

threshold=80

warn() {
    statement=$1
    if [[ -n "${statement:-}" ]]; then 
        echo "WARNING: ${statement}"
    fi
}

cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
echo "CPU usage: ${cpu_usage}%"

if awk -v usage="$cpu_usage" -v limit="$threshold" 'BEGIN { exit !(usage > limit) }'; then
    warn "CPU usage: ${cpu_usage}% is above threshold"
fi