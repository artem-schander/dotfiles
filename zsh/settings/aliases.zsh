#!/bin/sh

# reload zsh config
alias reload!='RELOAD=1 source ~/.zshrc'

# Detect which `ls` flavor is in use
if ls --color > /dev/null 2>&1; then # GNU `ls`
    colorflag="--color"
else # OS X `ls`
    colorflag="-G"
fi

unalias nvim >/dev/null 2>&1
alias vim="nvim"

alias top="htop"
alias neo="neo --defaultbg"

# Filesystem aliases
alias ..='cd ..'
alias ...='cd ../..'
alias ....="cd ../../.."
alias .....="cd ../../../.."

alias lld="ls -l | grep ^d"
alias rmf="rm -rf"

# Helpers
alias grep='grep --color=auto'
alias df='df -h' # disk free, in Gigabytes, not bytes
alias du='du -h -c' # calculate disk usage for a folder

# ROT13-encode text. Works for decoding, too! ;)
alias rot13='tr a-zA-Z n-za-mN-ZA-M'

# One of @janmoesen’s ProTip™s
for method in GET HEAD POST PUT DELETE TRACE OPTIONS; do
    alias "$method"="lwp-request -m '$method'"
done

# macOS only
if [[ $OSTYPE == darwin* ]]; then
    # IP addresses
    alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
    alias localip="ipconfig getifaddr en1"
    alias ips="ifconfig -a | perl -nle'/(\d+\.\d+\.\d+\.\d+)/ && print $1'"

    # Flush Directory Service cache
    alias flush="dscacheutil -flushcache"

    # View HTTP traffic
    alias sniff="sudo ngrep -d 'en1' -t '^(GET|POST) ' 'tcp and port 80'"
    alias httpdump="sudo tcpdump -i en1 -n -s 0 -w - | grep -a -o -E \"Host\: .*|GET \/.*\""

    # Trim new lines and copy to clipboard
    alias trimcopy="tr -d '\n' | pbcopy"

    # Recursively delete `.DS_Store` files
    alias cleanup="find . -name '*.DS_Store' -type f -ls -delete"

    # File size
    alias fs="stat -f \"%z bytes\""

    # Stuff I never really use but cannot delete either because of http://xkcd.com/530/
    alias stfu="osascript -e 'set volume output muted true'"
    alias pumpitup="osascript -e 'set volume 10'"

    # Applications
    alias ios='open -a /Applications/Xcode.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/Applications/iPhone\ Simulator.app'

    # Kill all the tabs in Chrome to free up memory
    alias chromekill="killchrome"

    alias chrome="/Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome"
    alias canary="/Applications/Google\\ Chrome\\ Canary.app/Contents/MacOS/Google\\ Chrome\\ Canary"

    # Empty the Trash on all mounted volumes and the main HDD
    alias emptytrash="sudo rm -rfv /Volumes/*/.Trashes; rm -rfv ~/.Trash"

    # Hide/show all desktop icons (useful when presenting)
    alias hidedesktop="defaults write com.apple.finder CreateDesktop -bool false && killall Finder"
    alias showdesktop="defaults write com.apple.finder CreateDesktop -bool true && killall Finder"

    # dont use the ctags from xcode
    [[ -x /opt/homebrew/bin/ctags ]] && alias ctags="/opt/homebrew/bin/ctags"
elif [[ $OSTYPE == linux* ]]; then
    alias fs="stat -c '%s bytes'"
    alias chromekill="killchrome"

    alias pbcopy='xclip -selection clipboard'
    alias pbpaste='xclip -selection clipboard -o'
fi

alias artisan='php artisan'
alias sail='[ -f sail ] && sh sail || sh vendor/bin/sail'

# codeception
alias codecept='vendor/bin/codecept'
alias codeception='vendor/bin/codecept'

# docker
alias dsall='docker stop $(docker ps -q)'
alias dsa='dsall'

# ssh with TERM=xterm
alias ssh='TERM=xterm ssh'

# claude code
export Z_AI_BASE_URL="https://api.z.ai/api/anthropic"
export DEEPSEEK_BASE_URL="https://api.deepseek.com/anthropic"
export DEEPSEEK_API_TIMEOUT_MS=600000
export DEEPSEEK_MODEL=deepseek-reasoner
export DEEPSEEK_SMALL_FAST_MODEL=deepseek-chat
export DEEPSEEK_CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1

# In kitty inside tmux through a filter, so that background sessions show their image thumbnails too
claude() {
  if [[ -n $TMUX && -n $KITTY_WINDOW_ID && -t 0 && -t 1 ]]; then
    claude-tmux-images "$(whence -p claude)" "$@"
  else
    command claude "$@"
  fi
}

alias zc='ANTHROPIC_BASE_URL=${Z_AI_BASE_URL} ANTHROPIC_AUTH_TOKEN=${Z_AI_AUTH_TOKEN} claude'
alias dc='ANTHROPIC_BASE_URL=${DEEPSEEK_BASE_URL} ANTHROPIC_AUTH_TOKEN=${DEEPSEEK_AUTH_TOKEN} API_TIMEOUT_MS=${DEEPSEEK_API_TIMEOUT_MS} ANTHROPIC_MODEL=${DEEPSEEK_MODEL} ANTHROPIC_SMALL_FAST_MODEL=${DEEPSEEK_SMALL_FAST_MODEL} CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=${DEEPSEEK_CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC} claude'
