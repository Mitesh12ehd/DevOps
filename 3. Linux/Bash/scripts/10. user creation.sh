#!/usr/bin/env bash

username_file="./usernames.txt"

if [[ -e "$username_file" && -f "$username_file" ]]
then
    while IFS= read username
    do 
        echo "$username"
        if id "$username" > /dev/null 2>&1; then
            echo "user already exists"
            sudo userdel "$username"
        else 
            echo "user not exists, creating user"
            if sudo useradd "$username"
            then
                echo "User created successfully"

                # delete user
                # sudo userdel "$username"
            else
                echo "Failed to create user"
            fi
        fi
        echo "------------"

    done < "$username_file"
else
    echo "Entered path is not valid file"
fi