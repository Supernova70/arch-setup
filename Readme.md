# Automated Linux Setup Scripts

This repository contains a collection of automated setup scripts for Linux distributions, primarily focused on Arch Linux but compatible with Ubuntu/Debian, Fedora, and other major distributions.

## 🚀 Quick Start

1. **Clone or download this repository**
2. **Make scripts executable:**
   ```bash
   chmod +x *.sh
   ```
3. **Edit configuration file:**
   ```bash
   nano config.conf
   ```
4. **Run the main setup script:**
   ```bash
   ./advanced-setup.sh
   ```

## 📁 Available Scripts

### 1. `setup.sh` - Basic Setup Script
- Simple, interactive setup script
- Automatically detects your Linux distribution
- Installs essential development tools, common applications, and utilities
- Supports Arch, Ubuntu/Debian, Fedora, and openSUSE

### 2. `advanced-setup.sh` - Advanced Setup Script (Recommended)
- Uses configuration file for customization
- Modular installation based on your preferences
- More comprehensive package selection
- Better error handling and logging

### 3. `config.conf` - Configuration File
- Customize which applications to install
- Set your Git username and email
- Configure ZSH settings
- Add custom packages for different distributions

### 4. `dev-setup.sh` - Development Environment
- Programming languages (Python, Node.js, Go, Rust, Java, PHP)
- Databases (PostgreSQL, MySQL, Redis, MongoDB)
- Development tools (Docker, Kubernetes, Terraform, Ansible)
- IDEs and editors
- Language-specific development packages

### 5. `gaming-setup.sh` - Gaming Environment
- Steam, Lutris, Wine installation
- Gaming-specific drivers and libraries
- Performance optimization tools (GameMode)
- Graphics drivers for NVIDIA and AMD

### 6. `maintenance.sh` - System Maintenance
- Clean package cache and orphaned packages
- Remove temporary files
- Update system packages
- SSD optimization (TRIM)
- Generate system reports

## ⚙️ Configuration

Edit `config.conf` to customize your installation:

```bash
# Example configuration
INSTALL_FIREFOX=true
INSTALL_CHROMIUM=false
INSTALL_DISCORD=true
INSTALL_VSCODE=true
GIT_USERNAME="YourName"
GIT_EMAIL="your.email@example.com"
```

## 🔧 Supported Distributions

### Fully Supported:
- **Arch Linux** (pacman, AUR via yay)
- **Manjaro** (pacman, AUR via yay)
- **Ubuntu** (apt)
- **Debian** (apt)
- **Pop!_OS** (apt)
- **Linux Mint** (apt)
- **Fedora** (dnf)

### Partially Supported:
- **CentOS/RHEL** (dnf/yum)
- **openSUSE** (zypper)

## 📦 What Gets Installed

### Development Tools:
- Git, curl, wget, vim, nano
- Build tools (gcc, make, etc.)
- Python 3, pip, Node.js, npm
- Go, Rust, Java (optional)
- Visual Studio Code
- Docker, Kubernetes tools

### System Utilities:
- htop, btop, neofetch
- bat, exa, ripgrep, fd
- 7zip, unrar
- Network tools (nmap, wireshark)

### Applications:
- Web browsers (Firefox, Chromium, Brave)
- Media players (VLC, MPV)
- Communication (Discord)
- Office suite (LibreOffice)
- Image editing (GIMP)

### Shell Enhancement:
- ZSH with Oh My Zsh
- Useful plugins (autosuggestions, syntax highlighting)
- Custom themes

## 🎮 Gaming Setup

For gaming enthusiasts, run the gaming setup script:

```bash
./gaming-setup.sh
```

This installs:
- Steam (native Linux gaming)
- Lutris (Windows games via Wine)
- Wine and Winetricks
- Gaming performance tools
- Graphics drivers and libraries

## 🛠️ Development Environment

For developers, run the development setup script:

```bash
./dev-setup.sh
```

This sets up:
- Multiple programming languages
- Database servers
- Container tools (Docker, Kubernetes)
- Infrastructure tools (Terraform, Ansible)
- Development utilities

## 🧹 System Maintenance

Keep your system clean and optimized:

```bash
./maintenance.sh
```

This script:
- Updates all packages
- Cleans package cache
- Removes orphaned packages
- Cleans temporary files
- Optimizes SSD performance
- Generates system health report

## 📋 Usage Examples

### Complete Fresh Install Setup:
```bash
# 1. Basic system setup
./advanced-setup.sh

# 2. Development environment (optional)
./dev-setup.sh

# 3. Gaming setup (optional)
./gaming-setup.sh
```

### Regular Maintenance:
```bash
# Run weekly or monthly
./maintenance.sh
```

### Custom Configuration:
```bash
# Edit configuration first
nano config.conf

# Then run setup
./advanced-setup.sh
```

## 🔒 Security Notes

- Scripts require sudo privileges for system package installation
- Never run scripts as root user directly
- Review scripts before running on important systems
- Test on virtual machines first

## 🐛 Troubleshooting

### Common Issues:

1. **Permission Denied:**
   ```bash
   chmod +x *.sh
   ```

2. **Package Not Found:**
   - Update package databases first
   - Check if package name differs on your distribution

3. **AUR Helper Issues (Arch):**
   - Ensure base-devel is installed
   - Check internet connection

4. **Flatpak/Snap Issues:**
   - Install flatpak/snapd first if not available

### Getting Help:

- Check script output for error messages
- Ensure your distribution is supported
- Update your system before running scripts

## 🤝 Contributing

Feel free to:
- Add support for more distributions
- Improve existing scripts
- Add new applications to the setup
- Fix bugs and improve error handling

## 📝 License

These scripts are provided as-is for educational and personal use. Review and understand what each script does before running it on your system.

## 🔄 Updates

To update your setup with new applications or configurations:

1. Edit `config.conf` with new preferences
2. Run `./advanced-setup.sh` again
3. The script will only install newly enabled applications

---

**Happy Linux-ing! 🐧** 
