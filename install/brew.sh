#!/bin/bash

echo -e "\n\n${GREEN}Installing packages via Homebrew (macOS)${NORMAL}"
echo "==============================${NORMAL}"

# Install or update Homebrew
if ! command -v brew >/dev/null 2>&1; then
    echo -e "\n${GREEN}Installing Homebrew${NORMAL}"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == "arm64" ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
else
    echo -e "\n${GREEN}Updating Homebrew${NORMAL}"
    brew update
fi

echo -e "\n${GREEN}Installing Homebrew packages from install/Brewfile${NORMAL}"
# no --cleanup: packages that are not listed stay installed
brew bundle --file="$HOME/.dotfiles/install/Brewfile" || echo "Warning: some Brewfile entries failed"

# Install Python packages
echo -e "\n${GREEN}Installing Python packages${NORMAL}"
# PEP 668: system Python is externally managed, so use pipx (glances pulls in psutil)
if command -v pipx >/dev/null 2>&1; then
    pipx install glances || true
else
    echo "pipx not found, skipping Python packages (brew install pipx, then: pipx install glances)"
fi

# Run fzf install script
echo -e "\n${GREEN}Setting up fzf${NORMAL}"
if command -v fzf >/dev/null 2>&1; then
    fzf_install_path=$(brew --prefix)/opt/fzf/install
    if [ -f "$fzf_install_path" ]; then
        "$fzf_install_path" --all --no-bash --no-fish
    fi
fi

echo -e "\n${GREEN}Homebrew package installation completed!${NORMAL}"
