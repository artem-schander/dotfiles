#!/usr/bin/env bash

GREEN="$(tput setaf 2 2>/dev/null)"
NORMAL="$(tput sgr0 2>/dev/null)"

echo -e "\n\n${GREEN}Installing Node${NORMAL} (from nvm)${GREEN}"
echo "==============================${NORMAL}"

export NVM_DIR="$HOME/.nvm"
mkdir -p "$NVM_DIR"

if [ "$(uname)" == "Darwin" ]; then
    # nvm comes from the Brewfile
    source "$(brew --prefix nvm)/nvm.sh"
else
    if [ ! -s "$NVM_DIR/nvm.sh" ]; then
        # PROFILE=/dev/null: the installer must not edit ~/.zshrc, which loads nvm itself (lazily)
        curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | PROFILE=/dev/null bash
    fi
    source "$NVM_DIR/nvm.sh"
fi

nvm install stable
nvm alias default stable
