#!/usr/bin/env bash 

readarray -t services < "files/services.txt"
logs_file="files/services.log"

for service in "${services[@]}"; do 
    # check service exists
    if sudo systemctl cat "$service".service > /dev/null 2>&1; then 
        # check service status
        if sudo systemctl is-active --quit "$service"; then 
            echo "Service $service is running."
        else
            echo "Service $service is not running."
            if sudo systemctl start "$service" >> "$logs_file" 2>&1; then 
                echo "Service $service started"
            else 
                echo "Failed to start service $service"
            fi
        fi
    else
        echo "Service $service is not present"
    fi
done