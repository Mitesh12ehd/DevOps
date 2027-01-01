#!/usr/bin/env bash

# Value priority: CLI > environment > config file > default

# file="/mnt/c/Users/miteshch/Documents/Personal/Devops/3. Linux/Bash/scripts/safebackup/conf/safebackup.conf"

CONF_SOURCE_DIR=""
CONF_DEST_DIR=""
CONF_RETENTION_DAYS=""
CONF_LOG_LEVEL=""
CONG_LOCK_FILE=""

load_config (){
    local file line line_number key value
    file="${1:-}"
    line_number=0

    if [[ -f "$file" && -r "$file" ]]; then
        while IFS= read -r line || [[ -n "$line" ]]; do 
            line_number=$((line_number + 1))

            # skip empty lines
            if [[ "$line" =~ ^[[:space:]]*$ ]]; then
                continue
            fi

            # skip comments (line starting with #)
            if [[ "$line" == "#"* ]]; then 
                continue
            fi

            # check if line has =
            if [[ "$line" != *=* ]]; then 
                die "$file line ${line_number}: expected KEY=value, got '$line'" "$E_CONFIG"
            fi

            key="${line%%=*}"
            value="${line#*=}"

            case "$key" in
                SOURCE_DIR)
                    CONF_SOURCE_DIR="$value"
                    ;;
                DEST_DIR)
                    CONF_DEST_DIR="$value"
                    ;;
                RETENTION_DAYS)
                    CONF_RETENTION_DAYS="$value"
                    ;;
                LOG_LEVEL)
                    CONF_LOG_LEVEL="$value"
                    ;;
                LOCK_FILE)
                    CONF_LOCK_FILE="$value"
                    ;;
                *)
                    die "$file line $line_number: unknown key '$key'" "$E_CONFIG"
                    ;;
            esac
        done < "$file"
    else
        die "config file not found or not readable: '$file'" "$E_CONFIG"
    fi
}

resolve_config (){
    SOURCE_DIR="${CLI_SOURCE_DIR:-${SOURCE_DIR:-${CONF_SOURCE_DIR:-}}}"
    DEST_DIR="${CLI_DEST_DIR:-${DEST_DIR:-${CONF_DEST_DIR:-}}}"
    RETENTION_DAYS="${CLI_RETENTION_DAYS:-${RETENTION_DAYS:-${CONF_RETENTION_DAYS:-7}}}"
    LOG_LEVEL="${CLI_LOG_LEVEL:-${LOG_LEVEL:-${CONF_LOG_LEVEL:-INFO}}}"
    LOCK_FILE="${LOCK_FILE:-${CONF_LOCK_FILE:-/tmp/safebackup.lock}}"
}

validate_config (){
    if [[ -z "$SOURCE_DIR" ]]; then 
        die "source folder is not set (use --source or SOURCE_DIR)" "$E_CONFIG"
    fi 

    if [[ ! -d "$SOURCE_DIR" || ! -r "$SOURCE_DIR" ]]; then
        die "source folder not found or not readable: '$SOURCE_DIR'" "$E_CONFIG"
    fi

    if [[ -z "$DEST_DIR" ]]; then
        die "destination folder is not set (use --destination or DEST_DIR)" "$E_CONFIG"
    fi

    if ! is_positive_int "$RETENTION_DAYS"; then
        die "invalid RETENTION_DAYS: '$RETENTION_DAYS' (must be a whole number, 1 or more)" "$E_CONFIG"
    fi

    case "$LOG_LEVEL" in
        DEBUG|INFO|WARN|ERROR)
            ;;
        *)
            die "Invalid LOG_LEVEL: '$LOG_LEVEL' (use DEBUG, INFO, WARN or ERROR)" "$E_CONFIG"
            ;;
    esac
}   