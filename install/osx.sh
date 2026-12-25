#!/bin/bash

echo -e "\n\n${GREEN}Setting OS X settings"
echo "==============================${NORMAL}"

# macOS lazygit reads from ~/Library/Application Support/lazygit/, not ~/.config/lazygit/.
# Symlink the config so it stays in sync with the dotfiles-managed ~/.config/lazygit/config.yml.
LAZYGIT_SUPPORT_DIR="$HOME/Library/Application Support/lazygit"
mkdir -p "$LAZYGIT_SUPPORT_DIR"
LAZYGIT_SUPPORT_CONFIG="$LAZYGIT_SUPPORT_DIR/config.yml"
LAZYGIT_CONFIG_TARGET="$HOME/.config/lazygit/config.yml"
if [ -L "$LAZYGIT_SUPPORT_CONFIG" ]; then
    echo "lazygit Library symlink already exists... Skipping."
elif [ -e "$LAZYGIT_SUPPORT_CONFIG" ]; then
    echo "lazygit Library config exists (not a symlink)... backing up and replacing with symlink."
    lazygit_backup="${LAZYGIT_SUPPORT_CONFIG}.bak"
    [ -e "$lazygit_backup" ] && lazygit_backup="${lazygit_backup}.$(date +%Y%m%d%H%M%S)"
    mv -f "$LAZYGIT_SUPPORT_CONFIG" "$lazygit_backup"
    ln -s "$LAZYGIT_CONFIG_TARGET" "$LAZYGIT_SUPPORT_CONFIG"
else
    echo "Creating lazygit Library symlink."
    ln -s "$LAZYGIT_CONFIG_TARGET" "$LAZYGIT_SUPPORT_CONFIG"
fi

# The defaults below change system-wide preferences: ask once, default no,
# and skip when there is no terminal to ask on.
if [ ! -t 0 ]; then
    echo "Not interactive, skipping macOS defaults."
    return 0 2>/dev/null || exit 0
fi
read -r -p "Apply macOS defaults? [y/N] " apply_defaults
case "$apply_defaults" in
    [yY]|[yY][eE][sS]) ;;
    *)
        echo "Skipping macOS defaults."
        return 0 2>/dev/null || exit 0
        ;;
esac

# echo "Finder: show all filename extensions"
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# echo "show hidden files by default"
defaults write com.apple.Finder AppleShowAllFiles -bool true

# echo "only use UTF-8 in Terminal.app"
defaults write com.apple.terminal StringEncodings -array 4

# echo "expand save dialog by default"
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true

# echo "show the ~/Library folder in Finder"
chflags nohidden ~/Library

echo "Enable full keyboard access for all controls (e.g. enable Tab in modal dialogs)"
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3

echo "Enable subpixel font rendering on non-Apple LCDs"
defaults write NSGlobalDomain AppleFontSmoothing -int 2

echo "Use current directory as default search scope in Finder"
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

echo "Show Path bar in Finder"
defaults write com.apple.finder ShowPathbar -bool true

echo "Show Status bar in Finder"
defaults write com.apple.finder ShowStatusBar -bool true

echo "Disable press-and-hold for keys in favor of key repeat"
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

echo "Set a blazingly fast keyboard repeat rate"
defaults write NSGlobalDomain KeyRepeat -int 2

echo "Set a shorter Delay until key repeat"
defaults write NSGlobalDomain InitialKeyRepeat -int 15

echo "Enable tap to click (Trackpad)"
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true

echo "Log out and back in for all changes to apply."
