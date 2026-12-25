#!/bin/bash

GREEN="$(tput setaf 2)"
YELLOW="$(tput setaf 3)"
NORMAL="$(tput sgr0)"

echo -e "\n\n${GREEN}Installing Tmux"
echo "==============================${NORMAL}"

if [ -z "$OS" ]; then
    QUIET=true source "$(dirname "${BASH_SOURCE[0]}")/recognize-os.sh"
fi

if command -v tmux >/dev/null 2>&1; then
    echo "tmux already installed... skipping."
elif [ "$OS" == "Darwin" ]; then
    brew install tmux
elif [ "$OS" == "Ubuntu" ]; then
    sudo apt update
    sudo apt install -y tmux
elif [ "$OS" == "Arch" ]; then
    sudo pacman -S --noconfirm --needed tmux
fi

if [ -d ~/.tmux/plugins/tpm ]; then
    # printf "${YELLOW}You already have Tmux Plugin Manager installed.${NORMAL}\n"
    git -C ~/.tmux/plugins/tpm fetch
    git -C ~/.tmux/plugins/tpm pull
else
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi
