#!/bin/bash

# Development Environment Setup Script
# Installs programming languages, IDEs, databases, and development tools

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

log "Setting up development environment for $DISTRO..."

# Install programming languages
install_languages() {
    log "Installing programming languages..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm python python-pip nodejs npm yarn
            sudo pacman -S --noconfirm go rust cargo
            sudo pacman -S --noconfirm jdk-openjdk openjdk-doc
            sudo pacman -S --noconfirm php composer
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y python3 python3-pip nodejs npm yarn
            sudo apt install -y golang-go
            curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
            sudo apt install -y default-jdk
            sudo apt install -y php composer
            ;;
        "fedora")
            sudo dnf install -y python3 python3-pip nodejs npm yarn
            sudo dnf install -y go rust cargo
            sudo dnf install -y java-latest-openjdk java-latest-openjdk-devel
            sudo dnf install -y php composer
            ;;
    esac
}

# Install databases
install_databases() {
    log "Installing databases..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm postgresql mysql redis mongodb-bin
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y postgresql postgresql-contrib mysql-server redis-server
            ;;
        "fedora")
            sudo dnf install -y postgresql postgresql-server mysql-server redis
            ;;
    esac
}

# Install development tools
install_dev_tools() {
    log "Installing development tools..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm docker docker-compose
            sudo pacman -S --noconfirm kubectl helm
            sudo pacman -S --noconfirm terraform
            sudo pacman -S --noconfirm ansible
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            # Docker
            curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
            echo "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
            sudo apt update && sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
            
            # Kubernetes tools
            curl -s https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo apt-key add -
            echo "deb https://apt.kubernetes.io/ kubernetes-xenial main" | sudo tee -a /etc/apt/sources.list.d/kubernetes.list
            sudo apt update && sudo apt install -y kubectl
            
            # Other tools
            sudo apt install -y ansible
            ;;
        "fedora")
            sudo dnf install -y docker docker-compose
            sudo dnf install -y kubernetes-client
            sudo dnf install -y ansible
            ;;
    esac
    
    # Add user to docker group
    sudo usermod -aG docker $USER
}

# Install IDEs and editors
install_editors() {
    log "Installing IDEs and editors..."
    
    # VS Code (already covered in main script)
    
    # JetBrains Toolbox
    case $DISTRO in
        "arch"|"manjaro")
            if command -v yay &> /dev/null; then
                yay -S --noconfirm jetbrains-toolbox
            fi
            ;;
    esac
    
    # Vim/Neovim setup
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm neovim vim
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y neovim vim
            ;;
        "fedora")
            sudo dnf install -y neovim vim
            ;;
    esac
}

# Install version control tools
install_vcs_tools() {
    log "Installing version control tools..."
    
    case $DISTRO in
        "arch"|"manjaro")
            sudo pacman -S --noconfirm git git-lfs gitui lazygit
            ;;
        "ubuntu"|"debian"|"pop"|"linuxmint")
            sudo apt install -y git git-lfs
            ;;
        "fedora")
            sudo dnf install -y git git-lfs
            ;;
    esac
}

# Install Python development tools
setup_python_dev() {
    log "Setting up Python development environment..."
    
    # Install pipenv and poetry
    pip3 install --user pipenv poetry
    
    # Install common Python packages
    pip3 install --user \
        requests beautifulsoup4 pandas numpy matplotlib seaborn \
        jupyter jupyterlab flask django fastapi \
        pytest black flake8 mypy \
        sqlalchemy psycopg2-binary
}

# Install Node.js development tools
setup_nodejs_dev() {
    log "Setting up Node.js development environment..."
    
    # Install global packages
    npm install -g \
        @angular/cli @vue/cli create-react-app \
        typescript ts-node \
        eslint prettier \
        nodemon pm2 \
        express-generator
}

# Main function
main() {
    info "This script will install:"
    echo "1. Programming languages (Python, Node.js, Go, Rust, Java, PHP)"
    echo "2. Databases (PostgreSQL, MySQL, Redis, MongoDB)"
    echo "3. Development tools (Docker, Kubernetes, Terraform, Ansible)"
    echo "4. IDEs and editors (Neovim, Vim)"
    echo "5. Version control tools"
    echo "6. Language-specific development packages"
    echo
    
    read -p "Do you want to proceed? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        info "Setup cancelled."
        exit 0
    fi
    
    install_languages
    install_databases
    install_dev_tools
    install_editors
    install_vcs_tools
    setup_python_dev
    setup_nodejs_dev
    
    log "Development environment setup completed!"
    log "Please log out and log back in for Docker group changes to take effect."
}

main "$@"
