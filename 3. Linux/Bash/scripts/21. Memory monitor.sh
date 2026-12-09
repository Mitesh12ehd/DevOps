#!/usr/bin/env bash

# Memory monitoring
# Check memory utilization and alert when it crosses a threshold.

threshold=50

warn() {
    statement=$1
    if [[ -n "${statement:-}" ]]; then 
        echo "WARNING: ${statement}"
    fi
}

memory_usage=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')

echo "Memory usage: ${memory_usage}%"

if awk -v usage="$memory_usage" -v limit="$threshold" 'BEGIN { exit !(usage > limit) }'; then
    warn "Memory usage: ${memory_usage}% is above threshold"
fi