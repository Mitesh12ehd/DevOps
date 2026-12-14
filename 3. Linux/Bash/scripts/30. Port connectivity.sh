#!/usr/bin/env bash

# Port connectivity checker
# Check TCP connectivity to multiple IP:port combinations.

ip="172.16.7.115"
port=80

nc -zv "$ip" "$port"