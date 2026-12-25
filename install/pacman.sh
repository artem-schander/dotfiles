#!/bin/bash

echo -e "\n\n${GREEN}Installing packages via Pacman/Yay (Arch/Manjaro)${NORMAL}"
echo "==============================${NORMAL}"

# Function to check if package is installed
package_installed() {
    pacman -Q "$1" >/dev/null 2>&1
}

# Function to check if AUR package is installed
aur_package_installed() {
    yay -Q "$1" >/dev/null 2>&1 || pacman -Q "$1" >/dev/null 2>&1
}

# Update system
echo "Updating system packages..."
sudo pacman -Syu --noconfirm

# Packages come from install/packages/pacman.txt
echo "Installing packages..."
while read -r package <&3; do
    if ! package_installed "$package"; then
        echo "Installing $package..."
        sudo pacman -S "$package" --noconfirm || echo "Warning: Failed to install $package"
    else
        echo "$package already installed, skipping..."
    fi
done 3< <(grep -vE '^\s*(#|$)' "$HOME/.dotfiles/install/packages/pacman.txt")

# Install yay (AUR helper) if not present
if ! command -v yay >/dev/null 2>&1; then
    echo "Installing yay (AUR helper)..."
    pushd /tmp >/dev/null
    rm -rf /tmp/yay
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    popd >/dev/null
fi

# AUR packages
if command -v yay >/dev/null 2>&1; then
    echo "Installing AUR packages..."
    
    while read -r package <&3; do
        if ! aur_package_installed "$package"; then
            echo "Installing $package from AUR..."
            yay -S "$package" --noconfirm || echo "Warning: Failed to install $package"
        else
            echo "$package already installed, skipping..."
        fi
    done 3< <(grep -vE '^\s*(#|$)' "$HOME/.dotfiles/install/packages/aur.txt")
fi

# Setup services
echo "Setting up services..."

# Docker service
if package_installed docker; then
    if ! systemctl is-active --quiet docker; then
        echo "Enabling and starting Docker service..."
        sudo systemctl enable docker
        sudo systemctl start docker
    fi
    
    # Add user to docker group
    sudo usermod -aG docker "${USER}" 2>/dev/null || true
fi

# NTP service
if package_installed ntp; then
    echo "Enabling network time protocol..."
    sudo timedatectl set-ntp true
fi

# Install Python packages
echo "Installing Python packages..."
# PEP 668: system Python is externally managed, so use pipx (glances pulls in psutil)
if command -v pipx >/dev/null 2>&1; then
    pipx install glances || true
else
    echo "pipx not found, skipping Python packages (pacman -S python-pipx, then: pipx install glances)"
fi

# Install Node.js packages globally
if command -v npm >/dev/null 2>&1; then
    echo "Installing global Node.js packages..."
    # yarn comes from packages/pacman.txt; the global npm root (/usr/lib/node_modules) belongs to root
    sudo npm install -g neovim
fi

echo -e "\n${GREEN}Pacman/Yay package installation completed!${NORMAL}"

# Display post-installation notes
echo -e "\n${YELLOW}Post-installation notes:${NORMAL}"
echo "• Log out and back in for group changes to take effect"
echo "• Docker service has been enabled and started"
echo "• NTP has been enabled for automatic time synchronization"
