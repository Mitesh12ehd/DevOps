#!/usr/bin/env bash

# Stop if another run already hold the lock
# End of execution, lock automatically released
acquire_lock (){
    local lock_fd

    if ! exec {lock_fd}>"$LOCK_FILE"; then 
        die "cannnot open lock file '$LOCK_FILE'" "$E_GENERAL"
    fi
    
    if ! flock -n "$lock_fd"; then 
        log_warn "another run is already in progress, stopping (lock: $LOCK_FILE)"
        exit "$E_LOCKED"
    fi

    log_debug "lock acquired: $LOCK_FILE"
}