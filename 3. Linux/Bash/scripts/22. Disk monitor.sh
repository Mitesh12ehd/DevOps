#!/usr/bin/env bash

# Disk monitoring
# Check all mounted filesystems and alert when usage exceeds 80%.

threshold=80

warn() {
    statement=$1
    if [[ -n "${statement:-}" ]]; then 
        echo "WARNING: ${statement}"
    fi
}

df -P | awk 'NR>1 {gsub("%","",$5); print $5, $6}' | while read -r usage mount; do
    echo "Filesystem $mount usage: ${usage}%"
    if ((usage > threshold)); then 
        warn "Filesystem $mount usage: ${usage}% is above threshold"
    fi
done