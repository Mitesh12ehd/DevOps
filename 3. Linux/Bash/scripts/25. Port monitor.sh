#!/usr/bin/env bash

# Port monitoring
# Check whether specified ports are listening using ss or nc.

readarray -t ports < "files/ports.txt"

for port in "${ports[@]}"; do 

    line_count=$(sudo ss -tulnp "sport = :$port" | grep -c ":$port")

    if ((line_count > 0)); then 
        echo "$port - listening"
    else 
        echo "$port - not listening"
    fi
done