#!/bin/bash

# Advanced Automated Linux Application Setup Script
# Supports Arch Linux, Ubuntu/Debian, Fedora, and other major distributions
# Uses configuration file for customization

set -e

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config.conf"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Logging functions
log() { echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] $1${NC}"; }
warn() { echo -e "${YELLOW}[WARNING] $1${NC}"; }
error() { echo -e "${RED}[ERROR] $1${NC}"; }
info() { echo -e "${BLUE}[INFO] $1${NC}"; }

# Load configuration
load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
        log "Configuration loaded from $CONFIG_FILE"
    else
        warn "Configuration file not found at $CONFIG_FILE"
        warn "Using default settings"
    fi
}

# Detect distribution
detect_distro() {
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        DISTRO=$ID
        VERSION=$VERSION_ID
    else
        error "Cannot detect Linux distribution"
        exit 1
    fi
    log "Detected: $PRETTY_NAME"
}

# Package manager functions
install_package() {
    local package=$1
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm "$package" 2>/dev/null || warn "Failed to install $package"
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y "$package" 2>/dev/null || warn "Failed to install $package"
            ;;
        "fedora"|"centos"|"rhel")
            sudo dnf install -y "$package" 2>/dev/null || warn "Failed to install $package"
            ;;
        "opensuse"|"opensuse-leap"|"opensuse-tumbleweed")
            sudo zypper install -y "$package" 2>/dev/null || warn "Failed to install $package"
            ;;
    esac
}

# System update
update_system() {
    if [[ "$UPDATE_SYSTEM" == "true" ]]; then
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
        esac
    fi
}

# Install development tools
install_dev_tools() {
    if [[ "$INSTALL_DEV_TOOLS" == "true" ]]; then
        log "Installing development tools..."
        case $DISTRO in
            "arch"|"manjaro")
                sudo pacman -S --noconfirm base-devel git curl wget
                ;;
            "ubuntu"|"debian"|"pop"|"linuxmint")
                sudo apt install -y build-essential git curl wget
                ;;
            "fedora"|"centos"|"rhel")
                sudo dnf groupinstall -y "Development Tools"
                sudo dnf install -y git curl wget
                ;;
        esac
    fi
}

# Install web browsers
install_browsers() {
    if [[ "$INSTALL_FIREFOX" == "true" ]]; then
        log "Installing Firefox..."
        install_package "firefox"
    fi
    
    if [[ "$INSTALL_CHROMIUM" == "true" ]]; then
        log "Installing Chromium..."
        install_package "chromium"
    fi
    
    if [[ "$INSTALL_BRAVE" == "true" ]]; then
        log "Installing Brave browser..."
        case $DISTRO in
            "arch"|"manjaro")
                if command -v yay &> /dev/null; then
                    yay -S --noconfirm brave-bin
                fi
                ;;
            "ubuntu"|"debian"|"pop"|"linuxmint")
                curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
                echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg] https://brave-browser-apt-release.s3.brave.com/ stable main" | sudo tee /etc/apt/sources.list.d/brave-browser-release.list
                sudo apt update && sudo apt install -y brave-browser
                ;;
            "fedora")
                sudo dnf config-manager --add-repo https://brave-browser-rpm-release.s3.brave.com/x86_64/
                sudo rpm --import https://brave-browser-rpm-release.s3.brave.com/brave-core.asc
                sudo dnf install -y brave-browser
                ;;
        esac
    fi
}

# Install media applications
install_media_apps() {
    if [[ "$INSTALL_VLC" == "true" ]]; then
        log "Installing VLC..."
        install_package "vlc"
    fi
    
    if [[ "$INSTALL_MPV" == "true" ]]; then
        log "Installing MPV..."
        install_package "mpv"
    fi
}

# Install system utilities
install_system_utilities() {
    [[ "$INSTALL_NEOFETCH" == "true" ]] && install_package "neofetch"
    [[ "$INSTALL_HTOP" == "true" ]] && install_package "htop"
    [[ "$INSTALL_BTOP" == "true" ]] && install_package "btop"
    
    if [[ "$INSTALL_BAT" == "true" ]]; then
        case $DISTRO in
            "ubuntu"|"debian"|"pop"|"linuxmint")
                install_package "batcat"
                ;;
            *)
                install_package "bat"
                ;;
        esac
    fi
    
    if [[ "$INSTALL_EXA" == "true" ]]; then
        install_package "exa"
    fi
    
    if [[ "$INSTALL_RIPGREP" == "true" ]]; then
        case $DISTRO in
            "ubuntu"|"debian"|"pop"|"linuxmint")
                install_package "ripgrep"
                ;;
            *)
                install_package "ripgrep"
                ;;
        esac
    fi
    
    if [[ "$INSTALL_FD" == "true" ]]; then
        case $DISTRO in
            "ubuntu"|"debian"|"pop"|"linuxmint")
                install_package "fd-find"
                ;;
            *)
                install_package "fd"
                ;;
        esac
    fi
}

# Install programming languages
install_programming_languages() {
    if [[ "$INSTALL_PROGRAMMING_LANGUAGES" == "true" ]]; then
        log "Installing programming languages..."
        
        # Python
        case $DISTRO in
            "arch"|"manjaro")
                install_package "python python-pip"
                ;;
            *)
                install_package "python3 python3-pip"
                ;;
        esac
        
        # Node.js
        install_package "nodejs npm"
        
        # Go
        case $DISTRO in
            "ubuntu"|"debian"|"pop"|"linuxmint")
                install_package "golang-go"
                ;;
            *)
                install_package "go"
                ;;
        esac
        
        # Rust
        install_package "rust"
    fi
}

# Install VS Code
install_vscode() {
    if [[ "$INSTALL_VSC" == "true" ]]; then
        log "Installing Visual Studio Code..."
        case $DISTRO in
            "arch"|"manjaro")
                if command -v yay &> /dev/null; then
                    yay -S --noconfirm visual-studio-code-bin
                else
                    install_package "code"
                fi
                ;;
            "ubuntu"|"debian"|"pop"|"linuxmint")
                wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
                sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
                sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
                sudo apt update && sudo apt install -y code
                ;;
            "fedora"|"centos"|"rhel")
                sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
                sudo sh -c 'echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" > /etc/yum.repos.d/vscode.repo'
                sudo dnf install -y code
                ;;
        esac
    fi
}

# Install AUR helper
install_aur_helper() {
    if [[ "$DISTRO" == "arch" || "$DISTRO" == "manjaro" ]]; then
        if ! command -v yay &> /dev/null; then
            log "Installing AUR helper (yay)..."
            cd /tmp
            git clone https://aur.archlinux.org/yay.git
            cd yay
            makepkg -si --noconfirm
            cd ~
        fi
    fi
}

# Install flatpak packages
install_flatpak_packages() {
    if command -v flatpak &> /dev/null; then
        log "Installing Flatpak packages..."
        
        [[ "$INSTALL_LIBREOFFICE" == "true" ]] && flatpak install -y flathub org.libreoffice.LibreOffice
        [[ "$INSTALL_GIMP" == "true" ]] && flatpak install -y flathub org.gimp.GIMP
        [[ "$INSTALL_OBS_STUDIO" == "true" ]] && flatpak install -y flathub com.obsproject.Studio
        [[ "$INSTALL_DISCORD" == "true" ]] && flatpak install -y flathub com.discordapp.Discord
        [[ "$INSTALL_SPOTIFY" == "true" ]] && flatpak install -y flathub com.spotify.Client
        
        # Custom flatpak packages
        if [[ -n "$CUSTOM_FLATPAK_PACKAGES" ]]; then
            for package in $CUSTOM_FLATPAK_PACKAGES; do
                flatpak install -y flathub "$package"
            done
        fi
    fi
}

# Setup ZSH
setup_zsh() {
    if [[ "$SETUP_ZSH" == "true" ]]; then
        log "Setting up ZSH..."
        install_package "zsh"
        
        if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
            sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
            
            # Install plugins
            git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
            git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
        fi
        
        # Change default shell
        if [[ "$SHELL" != */zsh ]]; then
            chsh -s $(which zsh)
        fi
    fi
}

# Configure Git
configure_git() {
    if [[ "$INSTALL_GIT" == "true" && -n "$GIT_USERNAME" && -n "$GIT_EMAIL" ]]; then
        log "Configuring Git..."
        git config --global user.name "$GIT_USERNAME"
        git config --global user.email "$GIT_EMAIL"
    fi
}

# Install custom packages
install_custom_packages() {
    case $DISTRO in
        "arch"|"manjaro")
            if [[ -n "$CUSTOM_ARCH_PACKAGES" ]]; then
                log "Installing custom Arch packages..."
                sudo pacman -S --noconfirm $CUSTOM_ARCH_PACKAGES
            fi
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            if [[ -n "$CUSTOM_DEB_PACKAGES" ]]; then
                log "Installing custom Debian packages..."
                sudo apt install -y $CUSTOM_DEB_PACKAGES
            fi
            ;;
        "fedora"|"centos"|"rhel")
            if [[ -n "$CUSTOM_RPM_PACKAGES" ]]; then
                log "Installing custom RPM packages..."
                sudo dnf install -y $CUSTOM_RPM_PACKAGES
            fi
            ;;
    esac
}

# Main function
main() {
    log "Starting advanced Linux setup..."
    
    # Check if running as root
    if [[ $EUID -eq 0 ]]; then
        error "Don't run this script as root!"
        exit 1
    fi
    
    load_config
    detect_distro
    
    echo
    info "Configuration loaded. Starting installation process..."
    echo
    
    update_system
    install_dev_tools
    install_aur_helper
    install_browsers
    install_media_apps
    install_system_utilities
    install_programming_languages
    install_vscode
    install_flatpak_packages
    configure_git
    setup_zsh
    install_custom_packages
    
    log "Setup completed successfully!"
    log "Please reboot to ensure all changes take effect."
    
    if [[ "$SETUP_ZSH" == "true" ]]; then
        info "ZSH has been set as your default shell. Please log out and log back in."
    fi
}

# Execute main function
main "$@"
