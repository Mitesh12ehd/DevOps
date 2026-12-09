#!/usr/bin/env bash

# Process monitoring
# Check whether a given process is running. Report its PID and resource usage.

set -euo pipefail

process_name=$1

if [[ -z "${process_name:-}" ]]; then 
    echo "Process name as input required"
    exit 1
fi

# pids is seperated by new line
pids=$(pgrep -x "$process_name" || true)

if [[ -z "$pids" ]]; then 
    echo "Process $process_name is not running"
    exit 0
fi

while read -r pid; do
    read -r cpu mem < <(ps -p "$pid" -o %cpu,%mem --no-headers)
    echo "PID: ${pid}   CPU: ${cpu}%    MEM: ${mem}%"
done <<< "$pids"