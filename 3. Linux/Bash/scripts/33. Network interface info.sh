#!/usr/bin/env bash

# Network interface report
# Display interfaces, IP addresses, default gateway, and routing table.

# Ip addresses
echo "--------------- IP Addresses ----------------"
printf "%-12s %-30s %-40s\n" "Interface" "IPv4 Address" "IPv6 Address"

ip -o addr show | awk '
{
    interface=$2
    if ($3 == "inet")
        ipv4[interface] = ipv4[interface] ? ipv4[interface] ", " $4 : $4
    else if ($3 == "inet6")
        ipv6[interface] = ipv6[interface] ? ipv6[interface] ", " $4 : $4
}
END {
    for (interface in ipv4)
        printf "%-12s %-30s %-40s\n", interface, ipv4[interface], ipv6[interface]
}'

echo
echo "--------------- DEFAULT GATEWAY ----------------"
printf "%-12s %-30s\n" "Interface" "Gateway"


ip route show default | awk '{
    gateway = $3
    interface = $5

    printf "%-12s %-30s\n", interface, gateway
}'

echo
echo "--------------- Routing Table ----------------"
printf "%-20s %-20s %-20s\n" "Destination" "Gateway" "Interface"

ip route | awk '{
    destination = $1
    gateway = "-"
    interface = "-"

    for (i = 1; i <= NF; i++) {

        if ($i == "via")
            gateway = $(i+1)

        else if ($i == "dev")
            interface = $(i+1)
    }

    printf "%-20s %-20s %-20s\n", destination, gateway, interface
}'