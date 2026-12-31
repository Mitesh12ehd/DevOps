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
    local source_path dest_path archive_path partial_path
    source_path=$(realpath "$SOURCE_DIR")
    dest_path=$(realpath "$DEST_DIR")
    archive_path="$(realpath "$DEST_DIR")/backup-$(date +'%Y%m%d-%H%M%S').tar.gz"

    if ! partial_path=$(mktemp "$dest_path/.partial-XXXXXX"); then 
        die "failed to create temporary file in '$dest_path'" "$E_GENERAL"
    fi
    register_cleanup "$partial_path"

    log_info "backup starting: $source_path > $archive_path"

    if ! tar -czf "$partial_path" -C "$(dirname "$source_path")" "$(basename "$source_path")"; then 
        die "failed to create backup of '$source_path'" "$E_GENERAL"
    fi 

    if ! mv -- "$partial_path" "$archive_path"; then 
        die "Failed to move backup to '$archive_path'" "$E_GENERAL"
    fi

    log_info "successfully created backup: file $archive_path"
    printf '%s\n' "$archive_path"
}

delete_old_backups (){
    local dest_dir file deleted_count
    dest_dir=$(realpath "$DEST_DIR")

    deleted_count=0
    while IFS= read -r -d '' file; do
        if rm -- "$file"; then
            log_info "deleted old backup: $file"
            deleted_count=$((deleted_count + 1))
        else 
            log_warn "failed to delete backup: $file"
        fi
    done < <(find "$dest_dir" -maxdepth 1 -type f -name "backup-*.tar.gz" -mmin +"$((RETENTION_DAYS * 24 * 60))" -print0)

    log_info "$deleted_count backup files deleted"
}