# git aliases
alias gdc='git diff --cached'
alias gs='git s'
alias gsp='git stash pop'
alias gmv='git mv'
alias grn='git-rename'

alias git-undo='git reset --soft HEAD~1'
alias git-count='git shortlog -sn'
alias git-undopush="git push -f origin HEAD^:master"
alias cpbr="git rev-parse --abbrev-ref HEAD | pbcopy"

alias sub-pull='git submodule foreach git pull origin master'

function give-credit() {
    git commit --amend --author "$1 <$2>" -C HEAD
}

# a simple git rename file function
# git does not track case-sensitive changes to a filename.
function git-rename() {
    git mv $1 "${2}-"
    git mv "${2}-" $2
}

function g() {
    if [[ $# > 0 ]]; then
        # if there are arguments, send them to git
        git $@
    else
        # otherwise, run git status
        git s
    fi
}
