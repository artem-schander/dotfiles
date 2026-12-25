#!/bin/bash

echo -e "\n\n${GREEN}Installing packages via APT (Ubuntu/Debian)${NORMAL}"
echo "==============================${NORMAL}"

# Function to check if package is installed
package_installed() {
    dpkg -s "$1" >/dev/null 2>&1
}

# Update package lists
echo "Updating package lists..."
sudo apt update

# Add necessary repositories
echo "Adding repositories..."

sudo install -m 0755 -d /etc/apt/keyrings

# Yarn repository
if [ ! -f /etc/apt/sources.list.d/yarn.list ]; then
    curl -fsSL https://dl.yarnpkg.com/debian/pubkey.gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/yarn.gpg
    echo "deb [signed-by=/etc/apt/keyrings/yarn.gpg] https://dl.yarnpkg.com/debian/ stable main" | sudo tee /etc/apt/sources.list.d/yarn.list
fi

# Docker repository
if [ ! -f /etc/apt/sources.list.d/docker.list ]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list
fi

# neovim comes from the regular apt package below (may be older than upstream);
# lazygit has no apt package here, so it is skipped on Ubuntu.
echo "Skipping lazygit on Ubuntu (install it from its GitHub release if needed)."

# Update after adding repositories
sudo apt update

# Essential packages
echo "Installing essential packages..."
essential_packages=(
    software-properties-common
    build-essential
    libssl-dev
    apt-transport-https
    ca-certificates
    curl
    wget
    git
    unzip
    zip
)

for package in "${essential_packages[@]}"; do
    if ! package_installed "$package"; then
        echo "Installing $package..."
        sudo apt install -y "$package"
    else
        echo "$package already installed, skipping..."
    fi
done

# Development tools
echo "Installing development tools..."
dev_packages=(
    python3
    python3-pip
    nodejs
    npm
    php
    php-cli
    php-mbstring
    php-curl
    php-xml
    neovim
    tmux
    zsh
    ripgrep
    fd-find
    tree
    htop
    silversearcher-ag
    ack
    universal-ctags
    git-flow
    highlight
    yarn
    jq
    cmake
    ninja-build
    gettext
    libtool
    libtool-bin
    autoconf
    automake
    pkg-config
    unzip
    curl
    doxygen
)

for package in "${dev_packages[@]}"; do
    if ! package_installed "$package"; then
        echo "Installing $package..."
        sudo apt install -y "$package" || echo "Warning: Failed to install $package"
    else
        echo "$package already installed, skipping..."
    fi
done

# Optional packages (UI and additional tools)
echo "Installing additional tools..."
additional_packages=(
    flatpak
    gnome-software-plugin-flatpak
    xclip
    xsel
    net-tools
    neofetch
    fzf
    bat
    docker-ce
    docker-compose
)

for package in "${additional_packages[@]}"; do
    if ! package_installed "$package"; then
        echo "Installing $package..."
        sudo apt install -y "$package" || echo "Warning: Failed to install $package (may not be available)"
    else
        echo "$package already installed, skipping..."
    fi
done

# Setup Docker if installed
if package_installed docker-ce; then
    echo "Setting up Docker..."
    sudo usermod -aG docker "${USER}" 2>/dev/null || true
    
    # Install docker-compose if not installed via apt
    if ! command -v docker-compose >/dev/null 2>&1; then
        echo "Installing docker-compose..."
        sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
        sudo chmod +x /usr/local/bin/docker-compose
    fi
fi

# Setup flatpak
if package_installed flatpak; then
    echo "Setting up Flatpak..."
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
fi

# Install Node.js LTS if nodejs is old
node_version=$(node --version 2>/dev/null | cut -d'v' -f2 | cut -d'.' -f1)
if [ "$node_version" -lt 16 ] 2>/dev/null; then
    echo "Installing Node.js LTS..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt install -y nodejs
fi

echo -e "\n${GREEN}APT package installation completed!${NORMAL}"
