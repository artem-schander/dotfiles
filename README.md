# dotfiles

![install](https://github.com/artem-schander/dotfiles/actions/workflows/install.yml/badge.svg)

My development environment for macOS, Ubuntu and Arch Linux: kitty, tmux, zsh with Oh My Zsh and Spaceship, AstroNvim, i3 on Linux, and an installer that sets all of it up on a fresh machine.

## Contents

- [Screenshots](#screenshots)
- [Install](#install)
- [What gets installed](#what-gets-installed)
- [Repository layout](#repository-layout)
- [How the configuration is linked](#how-the-configuration-is-linked)
- [Tools and where their config lives](#tools-and-where-their-config-lives)
- [Daily use](#daily-use)
- [Customising](#customising)
- [Troubleshooting](#troubleshooting)
- [Acknowledgements](#acknowledgements)

## Screenshots

AstroNvim with Neo-tree and a git log pane, inside tmux, in kitty with Tokyo Night Storm and Monaspace Krypton:

![AstroNvim with Neo-tree and a git log pane inside tmux](resources/screenshots/editor.png)

fzf-lua finding files across the repository:

![fzf-lua file finder in AstroNvim](resources/screenshots/finder.png)

## Install

```bash
git clone https://github.com/Artem-Schander/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

The same installer runs on every supported system. It detects which one it is on and uses its package manager:

| Platform | Package manager |
|---|---|
| macOS | Homebrew |
| Ubuntu and Debian | APT |
| Arch Linux and Manjaro | pacman, yay for AUR packages |

Then it runs these steps in order and stops with a message if one fails:

1. **System packages** through that package manager (`install/brew.sh` plus the macOS defaults in `install/osx.sh`, `install/apt.sh` or `install/pacman.sh`). The package names are data: `install/Brewfile` on macOS (`brew bundle`, nothing is removed) and `install/packages/{apt,pacman,aur}.txt` on Linux, one package per line. Linux also gets zram memory compression (`install/zram.sh`).
2. **Git** configuration.
3. **Oh My Zsh** with the Spaceship prompt.
4. **chezmoi** puts every config file in place (see [How the configuration is linked](#how-the-configuration-is-linked)): links into `~/.config` and `~/`, the Claude Code config in `~/.claude` and the font configuration.
5. **Neovim**, **tmux** with its plugin manager, **development tools**, **Composer** and **nvm**.
6. **Fonts**. Linux also gets a dark GTK theme, Matcha-dark-azul (`install/theme.sh`).
7. zsh becomes the login shell if it is not already.

Each step is its own script in `install/` and can be run alone. The files are put in place by `chezmoi init --source ~/.dotfiles --apply`; run `chezmoi apply` to recreate the links.

Without a terminal, or with `CI=true`, the installer asks nothing: the git identity stays as it is and the login shell is not changed. GitHub Actions runs it on Ubuntu, Arch and macOS for every push (`.github/workflows/install.yml`) and then checks the chezmoi-managed links (`chezmoi verify`), a zsh start, a headless Neovim start, the tmux config and, on Arch, the i3 config.

## What gets installed

### Shell and terminal

- **zsh** with **Oh My Zsh** (kept in the repository under `zsh/.oh-my-zsh`) and the **Spaceship** prompt.
- Oh My Zsh plugins: git, git-flow, macos, common-aliases, zoxide, httpie, history, tmux, fzf, zsh-fzf-history-search.
- **tmux** with **tpm** as plugin manager.
- **kitty** is configured here (`config/kitty/`) but installed separately; on Linux `install/kitty.sh` does it.

### Editor

- **Neovim** with **AstroNvim 6**.
- Community packs for Blade, Vue, Python (basedpyright and ruff) and Markdown preview, with the Tokyo Night colour scheme.
- Testing and debugging with Neotest (PHPUnit, Pest, Jest) and nvim-dap; AI completion with minuet and Claude Code integration with claudecode.nvim.

### Command line tools (macOS list, the Linux installers install their equivalents)

git, curl, wget, tree, htop, jq, ripgrep, ack, fzf, fd, bat, universal-ctags, git-flow, lazygit, lazydocker, gh, diff-so-fancy, zoxide, highlight, unzip, brotli, Sublime Merge.

### Languages and services

- PHP with Composer, Node.js with nvm and yarn, Python 3, cmake and ninja.
- Docker and docker-compose.
- PostgreSQL, MySQL, Redis (and SQLite on Ubuntu), installed from `install/Brewfile` and the Linux package lists.

### Fonts

| Font | Used for | Source |
|---|---|---|
| Monaspace (Krypton, Radon) | kitty: regular text Krypton, italics Radon | Homebrew or the system package manager, else the GitHub release, else a clone of the repository |
| JetBrains Mono Nerd Font | general | Nerd Fonts release |
| Fira Code Nerd Font | general | Nerd Fonts release |
| Hasklig Nerd Font | general | Nerd Fonts release |
| Victor Mono | cursive italics | direct download |
| Nerd Font symbols | icons in Neovim and the prompt | Homebrew on macOS, Nerd Fonts release on Linux |

Fonts go to `~/Library/Fonts` on macOS and `~/.local/share/fonts` on Linux. They are downloaded, none are stored in the repository.

### Git hooks

`git/gitconfig.symlink` sets a global `core.hooksPath` to `git/templates/hooks`, so the hooks apply to every repository, not only to new clones. There, every hook type is a symlink to one `dispatcher`. It runs `git/hooks/*.<hook type>` (secrets check, AI attribution, recent commits) and then the repository's own `.git/hooks/<hook type>` (and `<hook type>.project`), which git would otherwise skip. Arguments and stdin are passed on, and the first failing hook stops the chain. A repository that sets its own local `core.hooksPath` (husky, lefthook) bypasses the dispatcher.

### Linux desktop

**i3** as window manager with **polybar** as status bar and **rofi** as launcher, plus configs for compton, conky, dmenu, redshift and ranger.

## Repository layout

```
~/.dotfiles/
├── install.sh          the installer
├── install/            one script per installation step, Brewfile and packages/ (apt, pacman, aur lists)
├── home/               chezmoi source: describes which target links to which file below (`.chezmoiroot` points here)
├── .github/            CI: installs everything on Ubuntu, Arch and macOS and checks the result
├── config/             linked into ~/.config (kitty, nvim, i3, polybar, rofi, lazygit, bat …)
├── zsh/                zshrc, Oh My Zsh, settings, aliases, functions
├── tmux/               tmux.conf and tmux.conf.local
├── git/                gitconfig, global gitignore, hook dispatcher (templates/hooks) and hooks (hooks)
├── claude/             Claude Code: hooks, statusline, skills, shared settings
├── bin/                small scripts, on the PATH (secrets-refresh renders ~/.localrc from the system keychain)
└── resources/          themes, i3 helper scripts, screenshots
```

## How the configuration is linked

[chezmoi](https://www.chezmoi.io) is the one mechanism that puts files in place. The repository keeps its layout (`zsh/`, `tmux/`, `config/`, `claude/` …); `.chezmoiroot` makes `home/` the chezmoi source, and `home/` only describes targets. Almost every entry is a `symlink_` file whose content is the repo path to link to, so `~/.zshrc` is a link to `zsh/zshrc.symlink` and editing it edits the repository:

```
home/symlink_dot_zshrc.tmpl             → ~/.zshrc           → zsh/zshrc.symlink
home/dot_config/symlink_nvim.tmpl       → ~/.config/nvim     → config/nvim
home/dot_claude/hooks/symlink_<hook>.tmpl → ~/.claude/hooks/<hook> → claude/hooks/<hook>
```

- `chezmoi diff` shows what an apply would change, `chezmoi apply` does it, `chezmoi verify` exits 0 when everything is in place. `chezmoi init --source ~/.dotfiles` once per machine (the installer does it) makes `~/.dotfiles` the source for all commands.
- **Add a config file or folder:** put it in the repository, then add a file in `home/` that names the target and holds the link target, for example `home/dot_config/symlink_foo.tmpl` with the content `{{ dir .chezmoi.sourceDir }}/config/foo`. A name prefix `dot_` stands for a leading dot. Run `chezmoi diff`, then `chezmoi apply`. A new Claude hook or skill needs its own entry under `home/dot_claude/`.
- **Linux only** (i3, polybar, rofi, compton, conky, dmenu, Xresources, redshift) and **private files** (when `~/.dotfiles-private` is missing) are excluded in `home/.chezmoiignore`.
- **fontconfig:** only `config/fontconfig/conf.d/50-nerd-font-symbols.conf` is linked, because the system writes into that folder too; `home/run_onchange_after_fc-cache.sh.tmpl` refreshes the font cache when the file changes.
- **`~/.claude/settings.json`** stays a real file: Claude Code rewrites it and keeps machine-specific keys (permissions, plugins, MCP servers) in it. `home/dot_claude/modify_settings.json.tmpl` merges into it on every apply: each top-level key of `claude/settings.json` replaces the local one, all other keys stay, and the `hooks` of the private file are appended per event without duplicates.
- A real file already sitting where a link should go makes `chezmoi apply` show a diff and ask; run `chezmoi diff` first and move the file away yourself if you want to keep it.

The hook `lsp-diagnostics.py` works with Claude Code's official LSP plugins (for example `php-lsp`, `typescript-lsp`): the plugin keeps the language server running and reports new errors after each edit, and the hook refuses to end a turn while an error sits on a line the turn changed.

### Private companion repository

Personal instructions (`claude/CLAUDE.md`), work-specific hooks, the redshift location and the secrets template live in the private repository `artem-schander/dotfiles-private`. `home/.chezmoiexternal.toml.tmpl` clones it to `~/.dotfiles-private` when the directory is missing, unless `CI` or `DOTFILES_SKIP_PRIVATE` is set (no access). An existing clone is never touched. Links into it (`~/.claude/CLAUDE.md`, the private hooks, `~/.config/redshift.conf`) exist only while the directory exists, so the first `chezmoi apply` after a clone creates the clone and the next one the links; the installer runs both.

### Secrets

Secrets are not in this repository and not in a file under version control. `~/.dotfiles-private/localrc.tpl` is a template of `~/.localrc` in which each secret is a placeholder such as `{{ keychain:codestral }}`. `secrets-refresh` (in `bin/`, on the PATH) fills them from the system keychain, which is free and part of the system: the macOS Keychain, or on Linux the Secret Service (`secret-tool`, GNOME Keyring or KWallet). It writes `~/.localrc` (mode 600) only when every secret was found, and otherwise prints the command that stores the missing one. Store a secret once with `security add-generic-password -a "$USER" -s NAME -w` on macOS or `secret-tool store --label=NAME service NAME` on Linux; both ask for the value without showing it. The shell never reads the keychain: it only sources the rendered `~/.localrc`, so startup stays fast. Run `secrets-refresh` on a new machine and after changing a secret.

## Tools and where their config lives

### Terminal and shell

| Tool | Config | Notes |
|---|---|---|
| kitty | `config/kitty/kitty.conf` | Monaspace Krypton 10, Tokyo Night Storm, 80 % background opacity with blur |
| zsh | `zsh/zshrc.symlink`, `zsh/settings/` | aliases, functions and per-tool settings in `zsh/settings/` |
| Spaceship | `zsh/zshrc.symlink` | the prompt, with git status |
| tmux | `tmux/tmux.conf.symlink`, `tmux/tmux.conf.local.symlink` | based on gpakosz/.tmux; customise the `.local` file |

### Editor

| Part | Config |
|---|---|
| AstroNvim setup and version | `config/nvim/lua/lazy_setup.lua` |
| Community packs | `config/nvim/lua/community.lua` |
| Plugin settings | `config/nvim/lua/plugins/` (completion, Neo-tree, fzf-lua, Treesitter, Mason, Neotest, AI …) |
| Pinned plugin versions | `config/nvim/lazy-lock.json` |

### Linux window management

| Tool | Config |
|---|---|
| i3 | `config/i3/` |
| polybar | `config/polybar/` |
| rofi | `config/rofi/` |

### Scripts in `bin/`

| Script | Does |
|---|---|
| `tm` | choose a tmux session to attach to, or start a new one |
| `git-modified` | list tracked files with the date of their last commit |
| `git-clc` | copy a branch's commit hash to the clipboard |
| `git-kill` | delete branches locally and on every remote |
| `dphpunit` | run PHPUnit inside a Docker container |
| `battery`, `battery_indicator` | battery level for the shell and the tmux status bar |
| `colortest`, `24-bit-color`, `fromhex` | check the terminal's colours, convert hex to the 256-colour index |
| `login-shell` | start a login shell that can use the macOS clipboard inside tmux |
| `killchrome` | end Chrome's renderer processes |

## Daily use

After installing, open a new terminal or run `source ~/.zshrc`.

### tmux

The prefix is `ctrl+b`; `ctrl+a` works as a second prefix.

| Keys | Does |
|---|---|
| prefix `-` | split, new pane below |
| prefix `_` | split, new pane beside |
| prefix `h` `j` `k` `l` | move between panes (repeatable) |
| prefix `H` `J` `K` `L` | resize the pane |
| prefix `+` | maximise the pane, press again to restore |
| prefix `<` / `>` | swap the pane with its neighbour |
| `alt` + arrow keys | move between panes without the prefix |
| `shift` + left / right | previous / next window |
| prefix `ctrl+c` | new session |
| prefix `r` | reload the config |
| prefix `e` | edit `~/.tmux.conf.local` |

The mouse is on: click to focus a pane, drag to resize, scroll to scroll back.

### Neovim

Leader is `space`, local leader is `,`. Every search goes through fzf-lua instead of AstroNvim's default pickers (`config/nvim/lua/plugins/fzf.lua`); only notifications, projects and undo history keep AstroNvim's own picker.

| Keys | Does |
|---|---|
| `space e` | toggle Neo-tree |
| `space f f` | find files |
| `space s` / `space h` | find files / open buffers, short forms of `space f f` and `space f b` |
| `space a` / `space y` | find all files with hidden and ignored ones / uncommitted files |
| `space f w` | search text in all files |
| `space f c` | search the word under the cursor |
| `space f b` | open buffers |
| `space g t` | git status |
| `space g c` | git commits |
| `space l h` | show the function signature, `ctrl+k` in insert mode |
| `space g g` | lazygit |
| `space t` | terminals |

`space` alone shows all mappings with which-key.

### zsh

| Command | Does |
|---|---|
| `c <project>` | change to `~/Code/<project>` |
| `..`, `...` | go up one or two folders |
| `gst`, `gco`, `gp` … | git shortcuts from the Oh My Zsh git plugin |
| `extract <file>` | unpack an archive of any common type |
| `ctrl+r` | search the shell history with fzf (zsh-fzf-history-search) |

### Node

The default Node version from nvm is on the `PATH` in every new shell, but nvm itself only loads on the first `nvm`, `node`, `npm`, `npx` or `yarn`, which keeps the shell start fast. A shell started in a folder with an `.nvmrc` uses that version; after a `cd`, run `nvm use`.

### kitty

- Clicking a link to an image, from any program and inside tmux too, shows the image full size over the window. Any key closes it (`config/kitty/open-actions.conf`).
- Claude Code shows images as thumbnails in the chat, in background sessions and inside tmux too. A click enlarges them, `Ctrl+L` fills an empty box. In tmux, `claude` runs through [`bin/claude-tmux-images`](bin/claude-tmux-images), which explains why at the top.

  ![Claude Code background session in tmux showing a picture of two foxes as a thumbnail above the answer](resources/screenshots/claude-thumbnails.png)

- Remote control is on for local programs only (`allow_remote_control socket-only`), so `kitten @` can open windows and overlays.
- On i3, `config/kitty/solo_opacity.py` makes a window opaque when it is the only one on its workspace.

## Customising

### Personal settings and secrets

Put machine-specific settings and private aliases into `~/.localrc`, a plain file outside the repository; `.zshrc` sources it. API keys come from the system keychain, see [Secrets](#secrets); `secrets-refresh` overwrites `~/.localrc` from the template in the private repository, so settings that should survive go there too:

```bash
export GITHUB_TOKEN="…"
alias work="cd ~/Code/company"
```

`~/.private.zsh` is sourced as well.

### zsh

Add a `.zsh` file to `zsh/settings/`; every file there is sourced. Functions go into `zsh/settings/functions/`, one file per function, and are autoloaded.

### Neovim

Change plugin settings in `config/nvim/lua/plugins/`, add community packs in `config/nvim/lua/community.lua`.

### tmux

Make changes in `tmux/tmux.conf.local.symlink` (prefix `e` opens it), not in `tmux.conf.symlink`.

## Troubleshooting

### The installer stops

It prints which step failed. Fix the cause and run `./install.sh` again; the steps skip what is already installed. Or run only the failed step, for example `source install/fonts.sh`.

### Icons or ligatures look wrong

```bash
# Linux: refresh the font cache
fc-cache -fv

# check that the fonts are there
fc-list | grep -iE "jetbrains|fira|hasklig|monaspace"
```

Then restart the terminal. kitty expects Monaspace Krypton and Radon.

### zsh is not the default shell

```bash
chsh -s "$(which zsh)"
```

### Get back a file that was replaced

chezmoi does not make backups; a file you moved away yourself before `chezmoi apply` is still where you put it.

### Recreate the symlinks

```bash
chezmoi diff    # what is missing or different
chezmoi apply
```

### Reset Neovim

```bash
rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
nvim   # installs the plugins again
```

### Notes

- `install/kitty.sh` is not called by `install.sh`; run it by hand on Linux if kitty is not installed through the package manager.

## Acknowledgements

- [AstroNvim](https://github.com/AstroNvim/AstroNvim), the Neovim distribution
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh), the zsh framework
- [Spaceship](https://github.com/spaceship-prompt/spaceship-prompt), the prompt
- [gpakosz/.tmux](https://github.com/gpakosz/.tmux), the base of the tmux config
- [Monaspace](https://github.com/githubnext/monaspace) and [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts)
