#!/usr/bin/env bash

CLEANUP_PATHS=()

register_cleanup (){
    CLEANUP_PATHS+=("$1")   
}

# remove every registered path
_cleanup (){
    local path
    for path in "${CLEANUP_PATHS[@]}"; do
        if ! rm -rf -- "$path"; then 
            log_warn "failed to clean up: $path" 
        fi
    done
}

setup_cleanup_traps (){
    trap '_cleanup' EXIT
    trap 'log_warn "interrupted (INT), stopping"; exit 130' INT
    trap 'log_warn "terminated (TERM), stopping"; exit 143' TERM
}