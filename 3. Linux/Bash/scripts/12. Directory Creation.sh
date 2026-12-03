#!/usr/bin/env bash

directories_file="./directories.txt"

if [[ -e "$directories_file" && -f "$directories_file" ]]
then
    while IFS= read dir_name
    do 
        echo "$dir_name"
        if ls "$dir_name" > /dev/null 2>&1; then
            echo "Directory already exists"
        else 
            echo "Directory not exists, creating directory"
            if mkdir -p "$dir_name"
            then
                echo "Directory created successfully"

                # delete directory
                # rm -r "$dir_name"
            else
                echo "Failed to create directory"
            fi
        fi
        echo "------------"

    done < "$directories_file"
else
    echo "Entered path is not valid file"
fi