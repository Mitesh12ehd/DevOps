#!/usr/bin/env bash

# Application health checker
# Check an HTTP endpoint using curl and validate the response status code.

endpoint=$1

if [[ -z "${endpoint:-}" ]]; then 
    echo "Endpoint as input required"
    exit 1
fi

status_code=$(curl -s -o /dev/null -w "%{http_code}" "$endpoint")

if (( status_code >= 200 && status_code <=299)); then 
    echo "${endpoint} healthy, status code:${status_code}"
else 
    echo "${endpoint} unhealthy, status code:${status_code}"
fi