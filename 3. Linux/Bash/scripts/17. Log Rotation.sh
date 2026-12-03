#!/usr/bin/env bash

# Archive old log files, compress them, and remove archives past a retention period.

directory=/var/log/myapp/
age_of_archival=3
archive_retention=7

timestamp=$(date +"%Y_%m_%d_%H_%M-%S");

# Find old log file
readarray -d '' -t log_files < <(
    find "$directory" -maxdepth 1 -type f -mtime +"$age_of_archival" -name "*.log" -print0
)

if (( ${#log_files[@]} == 0 )); then 
    echo "No logs file found older than ${age_of_archival} to create compressed."
else
    for file in "${log_files[@]}"; do 
        base_name=$(basename "$file" .log)
        archival_name="logs_${base_name}_${timestamp}.tar.gz"
        if sudo tar -czf "${directory}${archival_name}" "$file"
        then 
            echo "Archive created successfully for ${file}"
            if sudo rm -- "$file"; then
                echo "Deleted: $file"
            else
                echo "Failed to delete: $file"
            fi
        else
            echo "Failed to create archive for ${file}"
        fi
    done
fi

# Delete archival that is created more than {retention} days ago
sudo find "$directory" -maxdepth 1 -type f \
    -mtime +"$archive_retention" \
    -name "*.tar.gz" \
    -print \
    -delete