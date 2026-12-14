#!/usr/bin/env bash

# Host connectivity checker
# Accept multiple hostnames/IPs and check connectivity using ping.

while read endpoint; do 
    if ping -c 5 "$endpoint" > /dev/null 2>&1; then 
        echo "$endpoint - reachable"
    else
        echo "$endpoint - unreachable"
    fi
done <<EOF
google.com
172.16.7.115
productnginx.com
EOF