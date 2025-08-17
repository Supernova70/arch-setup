#!/bin/bash

# System Maintenance and Optimization Script
# Cleans system, updates packages, and optimizes performance

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO] $1${NC}"; }
warn() { echo -e "${YELLOW}[WARNING] $1${NC}"; }
error() { echo -e "${RED}[ERROR] $1${NC}"; }
info() { echo -e "${BLUE}[INFO] $1${NC}"; }

# Detect distribution
if [[ -f /etc/os-release ]]; then
    source /etc/os-release
    DISTRO=$ID
else
    error "Cannot detect distribution"
    exit 1
fi

# Clean package cache
clean_package_cache() {
    log "Cleaning package cache..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -Sc --noconfirm
            if command -v yay &> /dev/null; then
                yay -Sc --noconfirm
            fi
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt autoremove -y
            sudo apt autoclean
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf autoremove -y
            sudo dnf clean all
            ;;
    esac
}

# Remove orphaned packages
remove_orphans() {
    log "Removing orphaned packages..."
    
    case $DISTRO in
        "arch"|"manjaro")
            orphans=$(pacman -Qdtq 2>/dev/null || true)
            if [[ -n "$orphans" ]]; then
                sudo pacman -Rns $orphans --noconfirm
            else
                info "No orphaned packages found"
            fi
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt autoremove -y
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf autoremove -y
            ;;
    esac
}

# Clean temporary files
clean_temp_files() {
    log "Cleaning temporary files..."
    
    # Clean /tmp
    sudo rm -rf /tmp/*
    
    # Clean user cache
    rm -rf ~/.cache/*
    
    # Clean journal logs older than 2 weeks
    sudo journalctl --vacuum-time=2weeks
    
    # Clean thumbnail cache
    rm -rf ~/.thumbnails/*
    rm -rf ~/.cache/thumbnails/*
}

# Update system
update_system() {
    log "Updating system packages..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -Syu --noconfirm
            if command -v yay &> /dev/null; then
                yay -Syu --noconfirm
            fi
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt update && sudo apt upgrade -y
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf update -y
            ;;
    esac
}

# Check disk usage
check_disk_usage() {
    log "Checking disk usage..."
    
    df -h | head -10
    echo
    
    # Show largest directories in home
    info "Largest directories in $HOME:"
    du -h "$HOME" 2>/dev/null | sort -hr | head -10
}

# Optimize SSD (if applicable)
optimize_ssd() {
    log "Checking for SSD optimization..."
    
    # Check if any drives are SSDs
    for disk in $(lsblk -nd -o NAME); do
        if [[ $(cat /sys/block/$disk/queue/rotational) == "0" ]]; then
            info "SSD detected: $disk"
            
            # Enable TRIM
            sudo systemctl enable fstrim.timer
            sudo systemctl start fstrim.timer
            
            # Run TRIM now
            sudo fstrim -av
            break
        fi
    done
}

# Clean browser cache
clean_browser_cache() {
    log "Cleaning browser cache..."
    
    # Firefox
    if [[ -d "$HOME/.mozilla/firefox" ]]; then
        find "$HOME/.mozilla/firefox" -name "*.sqlite" -exec sqlite3 {} "VACUUM;" \; 2>/dev/null || true
    fi
    
    # Chrome/Chromium
    for browser_dir in "$HOME/.config/google-chrome" "$HOME/.config/chromium"; do
        if [[ -d "$browser_dir" ]]; then
            find "$browser_dir" -name "*.sqlite" -exec sqlite3 {} "VACUUM;" \; 2>/dev/null || true
        fi
    done
}

# Generate system report
generate_report() {
    log "Generating system report..."
    
    report_file="/tmp/system_report_$(date +%Y%m%d_%H%M%S).txt"
    
    {
        echo "=== SYSTEM REPORT ==="
        echo "Date: $(date)"
        echo "Distribution: $PRETTY_NAME"
        echo "Kernel: $(uname -r)"
        echo "Uptime: $(uptime)"
        echo
        
        echo "=== DISK USAGE ==="
        df -h
        echo
        
        echo "=== MEMORY USAGE ==="
        free -h
        echo
        
        echo "=== TOP PROCESSES BY CPU ==="
        ps aux --sort=-%cpu | head -10
        echo
        
        echo "=== TOP PROCESSES BY MEMORY ==="
        ps aux --sort=-%mem | head -10
        echo
        
        echo "=== SYSTEMD FAILED SERVICES ==="
        systemctl --failed
        echo
        
        echo "=== RECENT KERNEL MESSAGES ==="
        dmesg | tail -20
        
    } > "$report_file"
    
    info "System report saved to: $report_file"
}

# Main function
main() {
    info "System Maintenance and Optimization Script"
    info "This script will:"
    echo "1. Update system packages"
    echo "2. Clean package cache"
    echo "3. Remove orphaned packages"
    echo "4. Clean temporary files"
    echo "5. Optimize SSD (if present)"
    echo "6. Clean browser cache"
    echo "7. Check disk usage"
    echo "8. Generate system report"
    echo
    
    read -p "Do you want to proceed? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Maintenance cancelled."
        exit 0
    fi
    
    update_system
    clean_package_cache
    remove_orphans
    clean_temp_files
    optimize_ssd
    clean_browser_cache
    check_disk_usage
    generate_report
    
    log "System maintenance completed!"
    log "Consider rebooting your system if kernel was updated."
}

main "$@"
