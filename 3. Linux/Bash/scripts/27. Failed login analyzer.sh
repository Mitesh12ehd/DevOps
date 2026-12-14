#!/usr/bin/env bash

# Failed login analyzer
# Extract failed SSH login attempts from authentication logs.

sudo grep "Failed password" /var/log/auth.log