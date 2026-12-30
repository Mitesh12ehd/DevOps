#!/usr/bin/env bash

prepare_destination (){
    local source_path dest_path
    source_path=$(realpath -m "$SOURCE_DIR")
    dest_path=$(realpath -m "$DEST_DIR")

    if [[ "$dest_path/" == "$source_path/"* ]]; then 
        die "DEST_DIR is equal to SOURCE_DIR or inside SOURCE_DIR" "$E_CONFIG"
    fi

    if ! mkdir -p "$dest_path"; then 
        die "failed to create destination directory $dest_path" "$E_GENERAL"
    fi

    # check destination directory is writable
    if [[ ! -w "$dest_path" ]]; then 
        die "destination directory $dest_path is not writable" "$E_GENERAL"
    fi

    log_info "destination ready: $dest_path"
}

create_backup (){
    local source_path archive_path
    source_path=$(realpath "$SOURCE_DIR")
    archive_path="$(realpath "$DEST_DIR")/backup-$(date +'%Y%m%d-%H%M%S').tar.gz"

    log_info "backup starting: $source_path > $archive_path"

    if ! tar -czf "$archive_path" -C "$(dirname "$source_path")" "$(basename "$source_path")"; then 
        die "failed to create backup of '$source_path'" "$E_GENERAL"
    fi 

    log_info "successfully created backup: file $archive_path"
    printf '%s\n' "$archive_path"
}