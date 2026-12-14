#!/usr/bin/env bash

# Website availability monitor
# Check multiple URLs and report HTTP status, response time, and failures.

url_file="files/urls.txt"
readarray -t urls < "$url_file"

if [[ "${#urls[@]}" == 0 ]]; then 
    echo "No url to check"
    exit 1
fi

find_status() {
    http_code=$1
    local status=""
    if (( http_code>=200 && http_code<=299 )); then 
        status="AVAILABLE"
    elif (( http_code>=300 && http_code<=399 )); then
        status="AVAILABLE (redirect)"
    elif (( http_code>=400 && http_code<=599 )); then
        status="FAILED"
    elif (( http_code == 000)); then
        status="connection/DNS/timeout error"
    fi
    echo "$status"
}

printf "%-50s %-15s %-15s %s\n" "URL" "STATUS_CODE" "TIME_TAKEN" "STATUS"

for url in "${urls[@]}"; do 
    read http_code time_total < <(curl -sL -w "%{http_code} %{time_total}" --max-time 10 -o /dev/null "$url")
    status=$(find_status "$http_code")
    printf "%-50s %-15s %-15s %s\n" "$url" "$http_code" "$time_total" "$status"
done