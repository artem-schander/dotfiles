#!/usr/bin/env bash

DOTFILES=$HOME/.dotfiles
PRIVATE_DOTFILES=$HOME/.dotfiles-private

GREEN="$(tput setaf 2)"
NORMAL="$(tput sgr0)"

createSymlink () {
    echo "Creating symlink for $1"
    ln -s "$1" "$2"
}

# Move an existing file out of the way without overwriting an older backup
backupPath () {
    local target="$1" backup="$1.bak"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
        backup="$1.bak.$(date +%Y%m%d%H%M%S)"
    fi
    echo "~${target#$HOME} file already exists... creating backup to ~${backup#$HOME}"
    mv -f "$target" "$backup"
}

linkInto () {
    local source_path="$1" target="$2"
    if [ -L "$target" ]; then
        echo "~${target#$HOME} symlink already exists... Skipping."
        return 0
    fi
    if [ -e "$target" ]; then
        backupPath "$target"
    fi
    createSymlink "$source_path" "$target"
}

echo -e "\n${GREEN}Creating symlinks"
echo "==============================${NORMAL}"

while IFS= read -r -d '' file; do
    linkInto "$file" "$HOME/.$(basename "$file" .symlink)"
done < <(find -H "$DOTFILES" -maxdepth 3 \( -path "$DOTFILES/zsh/.oh-my-zsh" -o -path "$DOTFILES/resources" \) -prune -o -name '*.symlink' -print0)


echo -e "\n\n${GREEN}installing${NORMAL} to ~/.config${GREEN}"
echo "==============================${NORMAL}"

if [ ! -d "$HOME/.config" ]; then
    echo "Creating ~/.config"
    mkdir -p "$HOME/.config"
fi

# The private companion directory (may not exist) is linked the same way
for config in "$DOTFILES"/config/* "$PRIVATE_DOTFILES"/config/*; do
    [ -e "$config" ] || continue
    name=$(basename "$config")
    # fontconfig is a shared dir (system / Font Manager write here too), so we
    # symlink individual files instead of the whole dir. See install/fontconfig.sh
    if [ "$name" = "fontconfig" ]; then
        echo "Skipping fontconfig dir (handled per-file by install/fontconfig.sh)"
        continue
    fi
    linkInto "$config" "$HOME/.config/$name"
done
