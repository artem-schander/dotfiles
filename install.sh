#!/usr/bin/env bash

cd "$(dirname "$0")" || exit 1

export RED="$(tput setaf 1)"
export GREEN="$(tput setaf 2)"
export YELLOW="$(tput setaf 3)"
export CYAN="$(tput setaf 6)"
export NORMAL="$(tput sgr0)"

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function for error handling
handle_error() {
    echo -e "\n${RED}Error: $1${NORMAL}"
    echo "Installation failed. Please check the error above and try again."
    exit 1
}

# Function for success messages
success_message() {
    echo -e "\n${GREEN}✓ $1${NORMAL}"
}

echo -e "\n\n${GREEN}Installing dotfiles"
echo -e "==============================${NORMAL}"
echo -e "Supporting: macOS, Ubuntu, Arch Linux (Manjaro)"

# Detect OS
source install/recognize-os.sh

if [ -z "$OS" ]; then
    handle_error "Unable to detect operating system. Supported: macOS, Ubuntu, Arch Linux"
fi

echo -e "\n${GREEN}Detected OS: $OS${NORMAL}"

# Install platform-specific packages
if [ "$OS" == "Darwin" ]; then
    echo -e "\n\nRunning on macOS"
    source install/brew.sh || handle_error "Homebrew installation failed"
    source install/osx.sh || handle_error "macOS setup failed"
elif [ "$OS" == "Ubuntu" ]; then
    echo -e "\n\nRunning on Linux (Ubuntu)"
    source install/apt.sh || handle_error "APT package installation failed"
elif [ "$OS" == "Arch" ]; then
    echo -e "\n\nRunning on Linux (Arch/Manjaro)"
    source install/pacman.sh || handle_error "Pacman package installation failed"
else
    handle_error "Unsupported operating system: $OS"
fi

success_message "Platform-specific packages installed"

# Setup zram (Linux with systemd only - memory compression like macOS)
if [ "$OS" != "Darwin" ] && [ -d /run/systemd/system ]; then
    echo -e "\n${GREEN}Setting up zram memory compression${NORMAL}"
    source install/zram.sh || handle_error "zram setup failed"
    success_message "zram configured"
fi

# Setup git
echo -e "\n${GREEN}Setting up git configuration${NORMAL}"
source install/git.sh || handle_error "Git setup failed"
success_message "Git configured"

# Install oh-my-zsh
echo -e "\n${GREEN}Installing Oh My Zsh${NORMAL}"
source install/omz.sh || handle_error "Oh My Zsh installation failed"
success_message "Oh My Zsh installed"

# Put the configuration in place with chezmoi (source: ~/.dotfiles/home, see README)
echo -e "\n${GREEN}Applying dotfiles with chezmoi${NORMAL}"
if ! command_exists chezmoi; then
    # Homebrew (Brewfile) and pacman provide it; Ubuntu 24.04 has no package
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin" || handle_error "chezmoi installation failed"
    export PATH="$HOME/.local/bin:$PATH"
fi
chezmoi init --source "$HOME/.dotfiles" --apply || handle_error "chezmoi apply failed"
# the first pass may have cloned the private repo; the second one links the files in it
chezmoi apply || handle_error "chezmoi apply failed"
success_message "Dotfiles applied"

# Install neovim and AstroNvim
echo -e "\n${GREEN}Installing Neovim and AstroNvim${NORMAL}"
source install/nvim.sh || handle_error "Neovim installation failed"
success_message "Neovim and AstroNvim installed"

# Install tmux
echo -e "\n${GREEN}Installing tmux${NORMAL}"
source install/tmux.sh || handle_error "Tmux installation failed"
success_message "Tmux installed"

# Install development tools
echo -e "\n${GREEN}Installing development tools${NORMAL}"
source install/dev.sh || handle_error "Development tools installation failed"
success_message "Development tools installed"

# Install composer
echo -e "\n${GREEN}Installing Composer${NORMAL}"
source install/composer.sh || handle_error "Composer installation failed"
success_message "Composer installed"

# Install node version manager
echo -e "\n${GREEN}Installing Node Version Manager${NORMAL}"
source install/nvm.sh || handle_error "NVM installation failed"
success_message "Node Version Manager installed"

# Install fonts
echo -e "\n${GREEN}Installing fonts${NORMAL}"
source install/fonts.sh || handle_error "Font installation failed"
success_message "Fonts installed"

# Dark color scheme (Linux only - read by browsers via xdg-desktop-portal)
if [ "$OS" != "Darwin" ]; then
    echo -e "\n${GREEN}Configuring color scheme${NORMAL}"
    source install/theme.sh || handle_error "Color scheme setup failed"
    success_message "Color scheme configured"
fi

# Final setup
echo -e "\n${GREEN}Performing final setup${NORMAL}"

# Create vim directories
mkdir -p ~/.vim-tmp

# Check if zsh is installed and set as default shell (not in CI or without a terminal: chsh asks for a password)
if ! command_exists zsh; then
    handle_error "zsh not found. Please install zsh and re-run installation"
elif [ "${CI:-}" = "true" ] || [ ! -t 0 ]; then
    echo -e "\n${YELLOW}Not interactive, skipping chsh.${NORMAL}"
elif ! [[ $SHELL =~ .*zsh.* ]]; then
    echo -e "\n${YELLOW}Configuring zsh as default shell${NORMAL}"
    chsh -s "$(which zsh)" || echo -e "${YELLOW}Warning: Could not change default shell to zsh. You may need to do this manually.${NORMAL}"
fi

echo -e "\n\n${GREEN}================================================================="
echo -e "✓ Dotfiles installation completed successfully!"
echo -e "=================================================================${NORMAL}"

echo -e "\n${CYAN}Next steps:${NORMAL}"
echo -e "  ${GREEN}1.${NORMAL} Restart your terminal or run: ${CYAN}source ~/.zshrc${NORMAL}"
echo -e "  ${GREEN}2.${NORMAL} Launch neovim: ${CYAN}nvim${NORMAL} (plugins will install automatically)"
echo -e "  ${GREEN}3.${NORMAL} Launch tmux and install plugins: ${CYAN}tmux${NORMAL} then press ${CYAN}prefix + I${NORMAL}"

echo -e "\n${YELLOW}Remember to install the plugins:${NORMAL}"
echo -e "  ${GREEN}→ vim:${NORMAL} Launch nvim and plugins will install automatically"
echo -e "  ${GREEN}→ tmux:${NORMAL} Run ${CYAN}prefix + I${NORMAL} inside a tmux session"

echo -e "\n"


