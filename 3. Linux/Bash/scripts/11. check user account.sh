#!/usr/bin/env bash

set -Eeuo pipefail

username=$1

if [[ -z "$username:-" ]]; then 
    echo "Enter username"
    exit 1
fi

status=$(sudo passwd -S "$username" | awk '{print $2}')
if [[ "$status" == "L" ]]; then 
    echo "User account is locked"
else
    echo "User account is not locked"
fi