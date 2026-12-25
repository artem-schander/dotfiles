#!/bin/bash

echo -e "\n\n${GREEN}Installing development tools${NORMAL}"
echo "==============================${NORMAL}"

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

QUIET=true source $HOME/.dotfiles/install/recognize-os.sh

# Platform-specific development tool installation
if [ "$OS" == "Darwin" ]; then
    echo "Installing macOS development tools (packages are in install/Brewfile)..."
    
    # Install Xcode command line tools if not present
    if ! command_exists git; then
        echo "Installing Xcode command line tools..."
        xcode-select --install
    fi

fi

# Install common development tools
echo "Setting up common development tools..."

# Setup directories
mkdir -p ~/Projects
mkdir -p ~/bin

echo -e "\n${GREEN}Development tools installation completed!${NORMAL}"
