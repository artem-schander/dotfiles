#!/bin/bash

QUIET=true source $HOME/.dotfiles/install/recognize-os.sh

echo -e "\n\n${GREEN}Setting up Git"
echo -e "==============================${NORMAL}"

defaultName=$( git config --global user.name )
defaultEmail=$( git config --global user.email )
defaultGithub=$( git config --global github.user )

# In CI or without a terminal nothing can be asked: keep the values from the gitconfig
if [ "${CI:-}" = "true" ] || [ ! -t 0 ]; then
    echo "Not interactive, keeping the existing git identity."
    name="" email="" github=""
    save="n"
else
    read -p "Name [$defaultName] " name
    read -p "Email [$defaultEmail] " email
    read -p "Github username [$defaultGithub] " github
fi

git config --global user.name "${name:-$defaultName}"
git config --global user.email "${email:-$defaultEmail}"
git config --global github.user "${github:-$defaultGithub}"

if [ "$OS" == "Darwin" ]; then
    git config --global credential.helper "osxkeychain"
else
    [ -n "$save" ] || read -n 1 -p "Save user and password to an unencrypted file to avoid writing? [y/N] " save
    if [[ $save =~ ^([Yy])$ ]]; then
        git config --global credential.helper "store"
    else
        git config --global credential.helper "cache --timeout 3600"
    fi
fi
