# dotfiles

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

1. **System packages** through that package manager (`install/brew.sh` plus the macOS defaults in `install/osx.sh`, `install/apt.sh` or `install/pacman.sh`). Linux also gets zram memory compression (`install/zram.sh`).
2. **Git** configuration and the repository's submodules.
3. **Oh My Zsh** with the Spaceship prompt.
4. **Symlinks** for every config file (see [How the configuration is linked](#how-the-configuration-is-linked)).
5. **Neovim**, **tmux** with its plugin manager, **development tools**, **Composer**, **nvm** and the **Claude Code** config.
6. **Fonts** and the font configuration. Linux also gets a dark GTK theme, Matcha-dark-azul (`install/theme.sh`).
7. zsh becomes the login shell if it is not already.

Each step is its own script in `install/` and can be run alone, for example `source install/link.sh` to recreate the symlinks.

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
- PostgreSQL, MySQL, Redis (and SQLite on Ubuntu), installed by `install/dev.sh`.

### Fonts

| Font | Used for | Source |
|---|---|---|
| Monaspace (Krypton, Radon) | kitty: regular text Krypton, italics Radon | Homebrew or the system package manager, else the GitHub release, else a clone of the repository |
| JetBrains Mono Nerd Font | general | Nerd Fonts release |
| Fira Code Nerd Font | general | Nerd Fonts release |
| Hasklig Nerd Font | general | Nerd Fonts release |
| Victor Mono | cursive italics | direct download |
| Nerd Font symbols | icons in Neovim and the prompt | Homebrew |

Fonts go to `~/Library/Fonts` on macOS and `~/.local/share/fonts` on Linux. Fonts kept in `resources/fonts/` are copied as well.

### Linux desktop

**i3** as window manager with **polybar** as status bar and **rofi** as launcher, plus configs for compton, conky, dmenu, redshift and ranger.

## Repository layout

```
~/.dotfiles/
├── install.sh          the installer
├── install/            one script per installation step
├── config/             linked into ~/.config (kitty, nvim, i3, polybar, rofi, lazygit, bat …)
├── zsh/                zshrc, Oh My Zsh, settings, aliases, functions
├── tmux/               tmux.conf and tmux.conf.local
├── git/                gitconfig, global gitignore, hook templates
├── claude/             Claude Code: hooks, statusline, skills, shared settings
├── bin/                small scripts, on the PATH
└── resources/          fonts, themes, screenshots
```

## How the configuration is linked

`install/link.sh` creates two kinds of links:

1. Every file named `*.symlink` (up to three folders deep) is linked into your home folder without the suffix, with a leading dot:
   ```
   zsh/zshrc.symlink          → ~/.zshrc
   tmux/tmux.conf.symlink     → ~/.tmux.conf
   git/gitconfig.symlink      → ~/.gitconfig
   ```
2. Every folder in `config/` is linked into `~/.config`:
   ```
   config/nvim/   → ~/.config/nvim
   config/kitty/  → ~/.config/kitty
   ```
   `config/fontconfig` is the exception; `install/fontconfig.sh` links its files one by one, because the system writes into that folder too.

If a real file or folder is already where a link should go, it is moved to `<name>.bak` next to it. An existing `.bak` is overwritten. Existing links are left alone.

`install/claude.sh` links the hooks, the statusline script and the skills into `~/.claude`. Personal instructions (`CLAUDE.md`) and work-specific hooks live in a private companion folder `~/.dotfiles-private` with the same layout; when it exists, `install/claude.sh` and `install/link.sh` link its files too and merge its `claude/settings.json` hooks into the shared ones. The hook `lsp-diagnostics.py` works with Claude Code's official LSP plugins (for example `php-lsp`, `typescript-lsp`): the plugin keeps the language server running and reports new errors after each edit, and the hook refuses to end a turn while an error sits on a line the turn changed. `settings.json` is merged instead of linked: Claude Code rewrites that file and keeps machine-specific keys in it, which are preserved.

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

The default Node version from nvm is on the `PATH` in every new shell, but nvm itself only loads on the first `nvm`, `node`, `npm`, `npx` or `yarn`, which keeps the shell start fast. A folder with an `.nvmrc` switches to its version when you `cd` into it.

### kitty

- Clicking a link to an image, from any program and inside tmux too, shows the image full size over the window. Any key closes it (`config/kitty/open-actions.conf`).
- Remote control is on for local programs only (`allow_remote_control socket-only`), so `kitten @` can open windows and overlays.
- On i3, `config/kitty/solo_opacity.py` makes a window opaque when it is the only one on its workspace.

## Customising

### Personal settings and secrets

Put machine-specific settings, API keys and private aliases into `~/.localrc`, a plain file outside the repository; `.zshrc` sources it:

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

The installer moved it to `<name>.bak` next to the link, for example:

```bash
rm ~/.zshrc
mv ~/.zshrc.bak ~/.zshrc
```

### Recreate the symlinks

```bash
cd ~/.dotfiles
source install/link.sh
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
