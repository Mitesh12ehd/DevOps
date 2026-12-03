#!/usr/bin/env bash 

# Package installation
# Check whether packages are installed; install missing packages using apt or dnf.

# Input the list of packages from file
# Check existing packages
# check missing packages are available in apt repository
# if available, install those packages

readarray -t packages < "files/packages.txt"

# update repository
if ! sudo apt update >> package_installation.log 2>&1; then
    echo "Failed to update package repository"
    exit 1
fi

for package in "${packages[@]}"; do

    # check if package is already installed on the system
    if dpkg -s "$package" > /dev/null 2>&1; then 
        echo "Package: ${package} is already installed"
    else 
        # Check package is available in apt repository
        if apt-cache show "$package" >> package_installation.log 2>&1; then 
            echo "Installing package: $package"
            if sudo apt install -y "$package" >> package_installation.log 2>&1; then 
                echo "Installed package: $package"
            else 
                echo "Failed to install package: $package"
            fi
        else 
            echo "Package: $package is not available in apt repository"
        fi
    fi
done