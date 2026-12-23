#!/usr/bin/env bash

readonly E_GENERAL=1
readonly E_USAGE=2
readonly E_CONFIG=3
readonly E_LOCKED=4
readonly E_TIMEOUT=5
readonly E_RETRY=6

die (){
    local message exit_code
    message="${1:-}"
    exit_code="${2:-"$E_GENERAL"}"
    log_error "$message"
    exit "$exit_code"
}

# Private: log details of an unexpected failure
_on_error (){
    local exit_code="$1"
    local line_number="$2"
    local command="$3"

    log_error "command failed (exit $exit_code) at line $line_number: $command"
}

# Call once from the main script
setup_error_trap (){
    set -E
    trap '_on_error "$?" "$LINENO" "$BASH_COMMAND"' ERR
}