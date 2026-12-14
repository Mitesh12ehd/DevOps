#!/usr/bin/env bash

# SSL certificate expiry checker
# Check domain certificate expiry and warn when fewer than 15 days remain.

domains=("github.com" "google.com" "example.com" "expired.test")

printf "%-25s %-25s %-15s %s\n" "DOMAIN" "EXPIRY DATE" "DAYS LEFT" "STATUS"

for domain in "${domains[@]}"; do 

    # find end date 
    if enddate_output=$(echo | openssl s_client -servername "$domain" -connect "$domain":443 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null); then 

        enddate=$(date -d "${enddate_output#notAfter=}" "+%Y-%m-%d")

        # find days left
        todays_date=$(date +%s)
        future_date=$(date -d "$enddate" +%s)
        days_left=$(( (future_date - todays_date)/86400 ))

        # find status
        status=""
        if (( days_left < 0 )); then
            status="FAILED"
        elif (( days_left < 15 )); then 
            status="WARNING"
        elif (( days_left >= 15 )); then 
            status="VALID"
        fi
    
        printf "%-25s %-25s %-15s %s\n" "$domain" "$enddate" "$days_left" "$status"
    
    else
        printf "%-25s %-25s %-15s %s\n" "$domain" "-" "-" "FAILED"
    fi
done