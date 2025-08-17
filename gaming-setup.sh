#!/bin/bash

# Gaming Setup Script for Linux
# Installs Steam, Lutris, Wine, and gaming-related packages

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO] $1${NC}"; }
warn() { echo -e "${YELLOW}[WARNING] $1${NC}"; }
error() { echo -e "${RED}[ERROR] $1${NC}"; }

# Detect distribution
if [[ -f /etc/os-release ]]; then
    source /etc/os-release
    DISTRO=$ID
else
    error "Cannot detect distribution"
    exit 1
fi

log "Setting up gaming environment for $DISTRO..."

case $DISTRO in
    "arch"|"manjaro")
        # Enable multilib repository
        sudo sed -i '/\[multilib\]/,/Include/s/^#//' /etc/pacman.conf
        sudo pacman -Sy
        
        # Install gaming packages
        sudo pacman -S --noconfirm steam lutris wine wine-gecko wine-mono winetricks
        sudo pacman -S --noconfirm lib32-nvidia-utils nvidia-utils # For NVIDIA users
        sudo pacman -S --noconfirm lib32-mesa vulkan-radeon lib32-vulkan-radeon # For AMD users
        sudo pacman -S --noconfirm gamemode lib32-gamemode
        ;;
    "ubuntu"|"debian"|"pop"|"linuxmint")
        # Enable 32-bit architecture
        sudo dpkg --add-architecture i386
        sudo apt update
        
        # Install gaming packages
        sudo apt install -y steam lutris wine winetricks
        sudo apt install -y gamemode
        
        # Install additional libraries
        sudo apt install -y libgl1-mesa-dri:i386 mesa-vulkan-drivers mesa-vulkan-drivers:i386
        ;;
    "fedora")
        # Enable RPM Fusion
        sudo dnf install -y https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
        sudo dnf install -y https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
        
        # Install gaming packages
        sudo dnf install -y steam lutris wine winetricks
        sudo dnf install -y gamemode
        ;;
    *)
        warn "Gaming setup not fully supported for $DISTRO"
        ;;
esac

log "Gaming setup completed!"
log "You may need to reboot for all drivers to work properly."
