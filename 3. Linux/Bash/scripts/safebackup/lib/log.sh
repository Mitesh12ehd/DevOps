#!/usr/bin/env bash

# logging

# output goes to stderr

_log (){
    local level=$1
    local message=$2

    local timestamp=""
    timestamp=$(date '+%Y-%m-%dT%H:%M:%S%:z')
    local script_name="${0##*/}"
    local curr_pid=$$

    printf '%s [%s] [%s:%s] %s\n' "$timestamp" "$level" "$script_name" "$curr_pid" "$message" >&2
}
