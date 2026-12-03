#!/usr/bin/env bash

# Find all regular files under the specified directory.
# Sort it in descending order by size
# display 10 largest file(path) with its human readable size
# Consider recursive directory

directory=""
no_of_files=10

while getopts ":d:n:" opt; do
    case "$opt" in
        d)
            directory=$OPTARG
            ;;
        n)
            no_of_files=$OPTARG
            ;;
        :)
            echo "Option $OPTARG requires a value"
            exit 1
            ;;
        \?)
            echo "Invalid options: -$OPTARG"
            echo "Usage: $0 -d <directory> -n <num of files>"
            exit 1
            ;;
    esac
done

if [[ -z "$directory" ]]; then
    echo "Error: Directory option (-d) is mandatory"
    exit 1
fi

if [[ ! -d "$directory" ]]; then
    echo "Error: Directory does not exist: $directory"
    exit 1
fi

find "$directory" -type f -printf '%s %p\n' | sort -nr | head -n "$no_of_files" |
    while IFS= read -r line; do 
        size=${line%% *}
        file=${line#* }
        human_size=$(numfmt --to=iec "$size")
        printf "%-12s %s\n" "$human_size" "$file"
    done