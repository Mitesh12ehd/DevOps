#!/usr/bin/env bash

# input
# 1. directory
# 2. days

# task
# 1. find files older than specified days
# 2. display files
# 3. provide dry run mode
# 4. Print failure faced during deletion

directory=""
age=""
dry_run=false

while getopts ":d:a:n" opt; do
    case "$opt" in
        d)
            directory=$OPTARG
            ;;
        a)
            age=$OPTARG
            ;;
        n)
            dry_run=true
            ;;
        :)
            echo "Option $OPTARG requires a value"
            exit 1
            ;;
        \?)
            echo "Invalid options: -$OPTARG"
            echo "Usage: $0 -d <directory> -a <days> [-n]"
            exit 1
            ;;
    esac
done

# validate directory
if [[ ! -d "$directory" ]]; then 
    echo "Error: Directory does not exist: $directory"
    exit 1
fi

# validate age 
if [[ ! "$age" =~ ^[0-9]+$ ]]; then 
    echo "Error: Age must be a non-negative integer"
    exit 1
fi

# find file modified more than [days] days ago
readarray -t files < <(find "$directory" -type f -mtime +"$age")

# Display files
echo "Files to be deleted: "
for file in "${files[@]}"; do 
    printf "%s\n" "$file"

    # if dry run, do not delete files
    if [[ ! "$dry_run" == "true" ]]; then 
        if rm "$file"; then 
            echo "Deleted file: $file"
        else
            echo "Failed to delete file: $file"
        fi
    fi
done