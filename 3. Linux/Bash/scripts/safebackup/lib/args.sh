#!/usr/bin/env bash

CLI_SOURCE_DIR=""
CLI_DEST_DIR=""
CLI_RETENTION_DAYS=""
CLI_CONFIG_FILE=""
DRY_RUN=false
CLI_LOG_LEVEL=""

usage (){
    cat <<EOF
Usage: safebackup [OPTIONS]

Back up a directory to timestamped archives and delete old backups.

Options:
  -s, --source DIR           Directory to back up
  -d, --destination DIR      Directory to store backups in
  -r, --retention-days N     Delete backups older than N days
  -c, --config FILE          Read settings from FILE
  -v, --verbose              Show debug messages
  -n, --dry-run              Show what would happen without changing anything
  -h, --help                 Show this help and exit

Examples:
  safebackup --source /data --destination /backups
  safebackup -c /etc/safebackup.conf --dry-run
EOF
}

# to check the required option have values
_requires_value (){
    local option="$1"
    local value="${2:-}"   

    if [[ -z "$value" || "$value" == -* ]]; then 
        die "option $option requires a value (try --help)" "$E_USAGE"
    fi
}

parse_args (){
    
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --source|-s)
                _requires_value "$1" "${2:-}"
                CLI_SOURCE_DIR="$2"
                shift 2
                ;;
            --destination|-d)
                _requires_value "$1" "${2:-}"
                CLI_DEST_DIR="$2"
                shift 2
                ;;
            --retention-days|-r)
                _requires_value "$1" "${2:-}"
                CLI_RETENTION_DAYS="$2"
                if ! is_positive_int "$CLI_RETENTION_DAYS"; then 
                    die "Bad value for retention days, must be number: $CLI_RETENTION_DAYS" "$E_USAGE"
                fi
                shift 2
                ;;
            --config|-c)
                _requires_value "$1" "${2:-}"
                CLI_CONFIG_FILE="$2"
                shift 2
                ;;
            --verbose|-v)
                CLI_LOG_LEVEL="DEBUG"
                shift 1
                ;;
            --dry-run|-n)
                DRY_RUN=true
                shift 1
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            --*=*)
                local arg name value
                arg="$1"
                name="${arg%%=*}"
                value="${arg#*=}"
                set -- "$name" "$value" "${@:2}"
                ;;
            *)
                die "Unknown option: $1 (try --help)" "$E_USAGE"
                ;;
        esac
    done

}

