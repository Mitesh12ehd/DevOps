#!/usr/bin/env bash

# DNS resolution checker
# Validate DNS resolution using dig or nslookup.

timeout=3
readarray -t domains < "files/domains.txt"
record_type="A"

# google's dns server
dns_server="8.8.8.8"

if [[ "${#domains[@]}" == 0 ]]; then 
    echo "Input domain list is empty"
    exit 1
fi

printf "%-25s %-15s %s\n" "DOMAIN" "STATUS" "RESULT"

for domain in "${domains[@]}"; do

    dns_output=$(dig @"$dns_server" "$domain" "$record_type" +time="$timeout" +tries=1 +noall +comments +answer 2>&1)
   
    dns_status=$(awk -F'status: ' '/status:/ {print $2}' <<< "$dns_output" | cut -d',' -f1)
    resolved_ip=$(awk '$4 == "A" {print $5; exit}' <<< "$dns_output")

    printf "%-25s %-15s %s\n" "$domain" "$dns_status" "$resolved_ip"
done