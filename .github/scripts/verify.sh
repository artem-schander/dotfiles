#!/usr/bin/env bash
# Checks what install.sh leaves behind. Run as the user that ran the installer.

export PATH="$HOME/.local/bin:$PATH"

failed=0
check() {
    local description="$1"
    shift
    if "$@"; then
        echo "ok    $description"
    else
        echo "FAIL  $description"
        failed=1
    fi
}

# macOS has no timeout; coreutils may provide gtimeout
limit=$(command -v timeout || command -v gtimeout)

# chezmoi manages every link: all of them are in place, and ~/.claude/settings.json is a real file
if ! check "chezmoi verify" chezmoi verify; then :; fi
# on a mismatch, show which targets differ (A added, M modified, R script to run) and how
if ! chezmoi verify >/dev/null 2>&1; then
    chezmoi status
    chezmoi diff --no-pager | head -60
fi
for link in ~/.zshrc ~/.tmux.conf ~/.config/nvim ~/.config/kitty ~/.claude/hooks/lsp-diagnostics.py; do
    check "symlink $link" test -L "$link"
    check "link target of $link exists" test -e "$link"
done
check "settings.json is a real file" test -f ~/.claude/settings.json -a ! -L ~/.claude/settings.json
check "private repo is skipped without access" test ! -e ~/.dotfiles-private

check "zsh starts interactively" zsh -i -c exit
# the first start bootstraps the plugin manager, so give it time
check "nvim starts" ${limit:+"$limit" 300} nvim --headless +qa
check "tmux loads its config" tmux -L ci -f ~/.tmux.conf start-server \; kill-server

# i3 needs an X connection even to only check a config
if command -v i3 >/dev/null 2>&1; then
    check "i3 config is valid" xvfb-run -a i3 -C -c ~/.dotfiles/config/i3/config
fi

exit $failed
