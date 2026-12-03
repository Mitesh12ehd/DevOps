#!/usr/bin/env bash

directory=""

while getopts ":d:n:" opt; do
    case "$opt" in
        d)
            directory=$OPTARG
            ;;
        :)
            echo "Option $OPTARG requires a value"
            exit 1
            ;;
        \?)
            echo "Invalid options: -$OPTARG"
            echo "Usage: $0 -d <directory>"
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

find "$directory" -empty