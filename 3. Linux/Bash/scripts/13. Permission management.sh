#!/usr/bin/env bash

while getopts ":c:" opt; do
    case "$opt" in
        c)
            CONFIG_FILE=$OPTARG
            ;;
        :)
            echo "Option $OPTARG requires a value"
            exit 1
            ;;
        \?)
            echo "Invalid options: -$OPTARG"
            exit 1
            ;;
    esac
done

echo "Permission file: ${CONFIG_FILE}"
if [[ -e "$CONFIG_FILE" && -f "$CONFIG_FILE" ]]; then
    line=0
    while IFS=' ' read -r directory owner group permission; do
        
        # skip first line
        ((line++))
        if ((line==1)); then
            continue
        fi

        # change ownership
        sudo chown "$owner":"$group" "$directory"

        # set specific permissions
        sudo chmod "$permission" "$directory"

        # see permissions
        ls -ld "$directory"
    done < "$CONFIG_FILE"
else
    echo "Entered path is not valid file"
fi