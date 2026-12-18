#!/usr/bin/env bash

# Network troubleshooting script
# Given a hostname, check DNS, ICMP connectivity, TCP connectivity, and HTTP response.

hostname="google.com"

# DNS
timeout=5
record_type="A"
dns_server="8.8.8.8"
dns_output=$(dig @"$dns_server" "$hostname" "$record_type" +time="$timeout" +tries=1 +noall +comments +answer 2>&1)   
dns_status=$(awk -F'status: ' '/status:/ {print $2}' <<< "$dns_output" | cut -d',' -f1)
resolved_ip=$(awk '$4 == "A" {print $5; exit}' <<< "$dns_output")

echo "[DNS check]"
printf "%-12s %s\n" "Status" "$dns_status"
printf "%-12s %s\n" "Resolved IP" "$resolved_ip"

# ICMP
echo
echo "[ICMP check]"
packet_loss=$(ping -c 4 "$hostname" | awk -F',' '/packet loss/ {
    for (i=1; i<=NF; i++)
        if ($i ~ /packet loss/) {
            gsub(/[^0-9.]/, "", $i)
            print $i
        }
}')
echo "Packet loss: ${packet_loss}%"
if ((packet_loss > 0)); then 
    echo "Status: Fail"
else 
    echo "Status: Success"
fi

# TCP
echo 
echo "[TCP Check]"
port=443
echo "Port: $port"
if nc -z -w "$timeout" "$hostname" "$port" > /dev/null 2>&1; then 
    echo "TCP connectivity: SUCCESS"
else 
    echo "TCP connectivity: FAILED"
fi

# HTTP
echo 
echo "[HTTP Check]"

url="https://${hostname}"
printf "%-20s : %s\n" "URL" "$url"

# URL          : https://google.com
# Status       : SUCCESS
# HTTP Code    : 200
# Response Time: 0.250 seconds

http_output=$(curl -sL -o /dev/null --max-time "$timeout" -w "%{http_code} %{time_total}" https://"$hostname")
status_code=$(awk '{print $1}' <<< "$http_output")
response_time=$(awk '{print $2}' <<< "$http_output")

status=""
if (( status_code >= 200 && status_code <=299)); then 
    status="Success"
else 
    status="Failed"
fi
printf "%-20s : %s\n" "Status" "$status"
printf "%-20s : %s\n" "Status code" "$status_code"
printf "%-20s : %s\n" "Response time" "$response_time"