#!/bin/bash

# Automated Linux Application Setup Script
# Works with Arch Linux, Ubuntu/Debian, Fedora, and other major distributions
# Author: Auto-generated setup script

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"
}

warn() {
    echo -e "${YELLOW}[WARNING] $1${NC}"
}

error() {
    echo -e "${RED}[ERROR] $1${NC}"
}

info() {
    echo -e "${BLUE}[INFO] $1${NC}"
}

# Detect the Linux distribution
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
    else
        error "Cannot detect Linux distribution"
        exit 1
    fi
    
    log "Detected distribution: $DISTRO"
}

# Update system packages
update_system() {
    log "Updating system packages..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -Syu --noconfirm
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt update && sudo apt upgrade -y
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf update -y
            ;;
        "opensuse"|"opensuse-leap"|"opensuse-tumbleweed")
            sudo zypper update -y
            ;;
        *)
            warn "Unsupported distribution for automatic updates: $DISTRO"
            ;;
    esac
}

# Install essential development tools
install_dev_tools() {
    log "Installing development tools..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm base-devel git curl wget vim nano htop tree unzip zip
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y build-essential git curl wget vim nano htop tree unzip zip
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf install -y @development-tools git curl wget vim nano htop tree unzip zip
            ;;
        "opensuse"|"opensuse-leap"|"opensuse-tumbleweed")
            sudo zypper install -y -t pattern devel_basis
            sudo zypper install -y git curl wget vim nano htop tree unzip zip
            ;;
    esac
}

# Install common applications
install_common_apps() {
    log "Installing common applications..."
    
    case $DISTRO in
        "arch"|"manjaro")
            # Web browsers
            sudo pacman -S --noconfirm firefox chromium
            
            # Media players
            sudo pacman -S --noconfirm vlc mpv
            
            # Text editors and IDEs
            sudo pacman -S --noconfirm code gedit
            
            # System utilities
            sudo pacman -S --noconfirm neofetch btop fd ripgrep bat exa
            
            # Archive tools
            sudo pacman -S --noconfirm p7zip unrar
            
            # Network tools
            sudo pacman -S --noconfirm nmap wireshark-qt
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            # Web browsers
            sudo apt install -y firefox
            
            # Media players
            sudo apt install -y vlc mpv
            
            # Text editors
            sudo apt install -y gedit
            
            # System utilities
            sudo apt install -y neofetch btop fd-find ripgrep bat
            
            # Archive tools
            sudo apt install -y p7zip-full unrar
            
            # Network tools
            sudo apt install -y nmap wireshark
            ;;
        "fedora"|"centos"|"rhel")
            # Web browsers
            sudo dnf install -y firefox chromium
            
            # Media players
            sudo dnf install -y vlc mpv
            
            # Text editors
            sudo dnf install -y gedit
            
            # System utilities
            sudo dnf install -y neofetch btop fd-find ripgrep bat
            
            # Archive tools
            sudo dnf install -y p7zip unrar
            
            # Network tools
            sudo dnf install -y nmap wireshark
            ;;
    esac
}

# Install programming languages and tools
install_programming_tools() {
    log "Installing programming languages and tools..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm python python-pip nodejs npm go rust
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y python3 python3-pip nodejs npm golang-go
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf install -y python3 python3-pip nodejs npm go rust cargo
            ;;
        "opensuse"|"opensuse-leap"|"opensuse-tumbleweed")
            sudo zypper install -y python3 python3-pip nodejs npm go rust cargo
            ;;
    esac
    
    # Install common Python packages
    log "Installing common Python packages..."
    pip3 install --user requests beautifulsoup4 pandas numpy matplotlib seaborn jupyter
}

# Install multimedia codecs
install_multimedia_codecs() {
    log "Installing multimedia codecs..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y ubuntu-restricted-extras
            ;;
        "fedora")
            sudo dnf install -y @multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin
            ;;
    esac
}

# Install AUR helper (for Arch-based systems)
install_aur_helper() {
    if [[ "$DISTRO" == "arch" || "$DISTRO" == "manjaro" ]]; then
        log "Installing AUR helper (yay)..."
        if ! command -v yay &> /dev/null; then
            cd /tmp
            git clone https://aur.archlinux.org/yay.git
            cd yay
            makepkg -si --noconfirm
            cd ~
        else
            info "yay is already installed"
        fi
    fi
}

# Install snap packages (if available)
install_snap_packages() {
    if command -v snap &> /dev/null; then
        log "Installing snap packages..."
        sudo snap install discord
        sudo snap install spotify
        sudo snap install postman
    else
        info "Snapd not available, skipping snap packages"
    fi
}

# Install flatpak packages (if available)
install_flatpak_packages() {
    if command -v flatpak &> /dev/null; then
        log "Installing flatpak packages..."
        flatpak install -y flathub org.gimp.GIMP
        flatpak install -y flathub org.libreoffice.LibreOffice
        flatpak install -y flathub com.obsproject.Studio
    else
        info "Flatpak not available, skipping flatpak packages"
    fi
}

# Configure Git (optional)
configure_git() {
    log "Configuring Git..."
    read -p "Enter your Git username (or press Enter to skip): " git_username
    read -p "Enter your Git email (or press Enter to skip): " git_email
    
    if [[ -n "$git_username" ]]; then
        git config --global user.name "$git_username"
    fi
    
    if [[ -n "$git_email" ]]; then
        git config --global user.email "$git_email"
    fi
}

# Setup ZSH with Oh My Zsh (optional)
setup_zsh() {
    log "Setting up ZSH with Oh My Zsh..."
    
    # Install ZSH
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm zsh
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y zsh
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf install -y zsh
            ;;
        "opensuse"|"opensuse-leap"|"opensuse-tumbleweed")
            sudo zypper install -y zsh
            ;;
    esac
    
    # Install Oh My Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    else
        info "Oh My Zsh is already installed"
    fi
    
    # Change default shell to zsh
    if [[ "$SHELL" != */zsh ]]; then
        chsh -s $(which zsh)
        log "Default shell changed to ZSH. Please log out and log back in for changes to take effect."
    fi
}

# Main execution
main() {
    log "Starting automated Linux setup..."
    
    # Check if running as root
    if [[ $EUID -eq 0 ]]; then
        error "This script should not be run as root. Please run as a regular user."
        exit 1
    fi
    
    detect_distro
    
    echo
    info "This script will install the following:"
    echo "1. System updates"
    echo "2. Development tools"
    echo "3. Common applications (browsers, media players, etc.)"
    echo "4. Programming languages and tools"
    echo "5. Multimedia codecs"
    echo "6. AUR helper (Arch-based systems)"
    echo "7. Snap/Flatpak packages"
    echo "8. Git configuration"
    echo "9. ZSH with Oh My Zsh"
    echo
    
    read -p "Do you want to proceed? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Setup cancelled."
        exit 0
    fi
    
    update_system
    install_dev_tools
    install_common_apps
    install_programming_tools
    install_multimedia_codecs
    install_aur_helper
    install_snap_packages
    install_flatpak_packages
    configure_git
    
    read -p "Do you want to setup ZSH with Oh My Zsh? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        setup_zsh
    fi
    
    log "Setup completed successfully!"
    log "You may need to reboot your system for all changes to take effect."
}

# Run the main function
main "$@"
