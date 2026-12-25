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
    # Ubuntu's apt neovim is far behind (0.9 on 24.04); the AstroNvim config needs a current release,
    # so the official stable build goes to /opt/nvim, linked from /usr/local/bin.
    if ! command_exists nvim || ! nvim --headless -c 'if has("nvim-0.12") | qa | else | cq | endif' >/dev/null 2>&1; then
        case "$(uname -m)" in
            aarch64|arm64) neovim_archive="nvim-linux-arm64" ;;
            *) neovim_archive="nvim-linux-x86_64" ;;
        esac
        echo "Installing the stable neovim release ($neovim_archive)..."
        neovim_download="$(mktemp -d)"
        if curl -fsSL "https://github.com/neovim/neovim/releases/download/stable/$neovim_archive.tar.gz" -o "$neovim_download/nvim.tar.gz"; then
            sudo rm -rf /opt/nvim
            sudo mkdir -p /opt/nvim
            sudo tar -xzf "$neovim_download/nvim.tar.gz" -C /opt/nvim --strip-components=1
            sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
        else
            echo "Could not download neovim; install a current release by hand."
        fi
        rm -rf "$neovim_download"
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
