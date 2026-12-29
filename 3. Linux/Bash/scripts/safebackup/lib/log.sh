#!/usr/bin/env bash

# Private: convert a level name to a number (unknown names count as INFO)
_log_level_num (){
    case "${1:-}" in
        DEBUG) echo 0 ;;
        INFO)  echo 1 ;;
        WARN)  echo 2 ;;
        ERROR) echo 3 ;;
        *)     echo 1 ;;
    esac
}

# Private: print one log line to stderr
_log (){
    LOG_LEVEL="${LOG_LEVEL:-INFO}"

    local level="${1:-INFO}"
    local message="${2:-}"

    local lever_number min_number
    lever_number=$(_log_level_num "$level")
    min_number=$(_log_level_num "$LOG_LEVEL")
    if (( lever_number < min_number )); then 
        return 0
    fi

    local timestamp=""
    timestamp=$(date '+%Y-%m-%dT%H:%M:%S%:z')
    local script_name="${0##*/}"
    local curr_pid=$$

    printf '%s [%s] [%s:%s] %s\n' "$timestamp" "$level" "$script_name" "$curr_pid" "$message" >&2
}

log_debug (){
    _log DEBUG "$*"
}

log_info (){
    _log INFO "$*"
}

log_warn (){
    _log WARN "$*"
}

log_error (){
    _log ERROR "$*"
}