#!/bin/bash

echo -e "\n\n${GREEN}Installing neovim and setting up AstroNvim"
echo "==============================${NORMAL}"

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

QUIET=true source $HOME/.dotfiles/install/recognize-os.sh

# Install neovim based on OS
if [ "$OS" == "Darwin" ]; then
    if ! command_exists nvim; then
        echo "Installing neovim via Homebrew..."
        brew install neovim
    else
        echo "Neovim already installed, skipping..."
    fi
elif [ "$OS" == "Ubuntu" ]; then
    if ! command_exists nvim; then
        echo "Installing neovim via apt..."
        sudo apt update
        sudo apt install -y neovim
    else
        echo "Neovim already installed, skipping..."
    fi
elif [ "$OS" == "Arch" ]; then
    if ! command_exists nvim; then
        echo "Installing neovim via pacman..."
        sudo pacman -S --noconfirm neovim
    else
        echo "Neovim already installed, skipping..."
    fi
fi

# Create backup of existing nvim config if it exists and is not our config
if [ -d ~/.config/nvim ] && [ ! -L ~/.config/nvim ]; then
    backup=~/.config/nvim.bak
    [ -e "$backup" ] && backup="$backup.$(date +%Y%m%d%H%M%S)"
    echo "Backing up existing nvim config to $backup"
    mv ~/.config/nvim "$backup"
fi

# Create symlink to our AstroNvim config
if [ ! -L ~/.config/nvim ]; then
    echo "Creating symlink to AstroNvim configuration..."
    mkdir -p ~/.config
    ln -sf ~/.dotfiles/config/nvim ~/.config/nvim
    echo "AstroNvim configuration linked successfully!"
else
    echo "Neovim config symlink already exists, skipping..."
fi

# Install dependencies for neovim
echo "Installing additional dependencies..."
if [ "$OS" == "Darwin" ]; then
    # Install additional tools via Homebrew
    brew install ripgrep fd tree-sitter-cli
elif [ "$OS" == "Ubuntu" ]; then
    # Install additional tools via apt
    sudo apt install -y ripgrep fd-find
elif [ "$OS" == "Arch" ]; then
    # Install additional tools via pacman
    sudo pacman -S --noconfirm ripgrep fd tree-sitter-cli
fi

# Install neovim-remote (nvr) for lazygit file-open integration
if ! command_exists nvr; then
    echo "Installing neovim-remote (nvr)..."
    if command_exists pipx; then
        pipx install neovim-remote
    else
        echo "pipx not found, skipping neovim-remote (install pipx, then: pipx install neovim-remote)"
    fi
else
    echo "neovim-remote already installed, skipping..."
fi

echo -e "\n${GREEN}AstroNvim setup complete!${NORMAL}"
echo "Run 'nvim' to start and the plugins will install automatically on first launch."
