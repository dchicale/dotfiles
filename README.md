# dotfiles

My development environment: zsh, Neovim, tmux, Herdr, Rex, Ghostty and supporting tools. Works on macOS (Apple Silicon) and Linux, with the same files on both.

## New machine

```bash
git clone <this repository> ~/git/dotfiles && cd ~/git/dotfiles
./bootstrap.sh            # base packages, then every CLI tool through mise
./install.sh --dry-run    # shows the symlinks that will be created
./install.sh              # creates the symlinks, backing up anything already there
cp zsh/zshrc.local.example ~/.zshrc.local   # then fill in the tokens
cp git/gitconfig.local.example ~/.gitconfig.local   # then fill in the email
```

`install.sh` moves any existing file to `~/.dotfiles-backup/<date>/` before replacing it with the symlink. Running it again leaves already linked files alone.

## macOS and Linux

Both systems use the same `mise/config.toml`: [mise](https://mise.jdx.dev) installs every CLI tool, Node, Go, uv and the global npm, cargo and Python packages from prebuilt binaries, the same versions on both. Homebrew is not needed anywhere. The system package manager only installs a compiler and a few libraries.

What changes per system:

| | macOS | Linux |
|---|---|---|
| Base packages | Command Line Tools (`xcode-select --install`) | `bootstrap.sh` installs a compiler, git, zsh, a clipboard tool, imagemagick, redis and sdl2 with `apt`, `dnf` or `pacman` |
| imagemagick, redis, sdl2 | through Homebrew if it is installed, otherwise by hand (optional) | system packages |
| Ghostty | through Homebrew if it is installed, otherwise <https://ghostty.org/download> | distro package: <https://ghostty.org/docs/install/binary>. Not used on WSL: Windows Terminal gets the same look (see below) |
| Ghostty config | `~/Library/Application Support/com.mitchellh.ghostty/config` | `~/.config/ghostty/config` |
| VS Code config | `~/Library/Application Support/Code/User/` | `~/.config/Code/User/` |
| tmux clipboard | `pbcopy` | `wl-copy` (Wayland, including WSLg on WSL) or `xclip` (X11), picked automatically |
| Login shell | zsh by default | `bootstrap.sh` switches to zsh with `chsh` |
| `terminal-notifier` | through Homebrew if it is installed | not available |

Ghostty is the only terminal whose config `install.sh` links (`alacritty/` is an older config, kept but not linked). On WSL, `install.sh` also runs `windows-terminal/apply.sh`, which merges the Rex theme (Catppuccin Mocha Black on `#000000`), 95% opacity and JetBrainsMono Nerd Font (Ghostty's default font) into Windows Terminal's `settings.json`, on the defaults and on every existing profile, so Windows PowerShell running `wsl` and the Ubuntu profile look the same. It backs up `settings.json` next to itself first and installs the font for the Windows user if it is missing. The look itself lives in `windows-terminal/appearance.json`; the colors are always read from `rex/themes/`.

With another GPU terminal (kitty, WezTerm, Alacritty) the rest of the setup works the same; only the black `#000000` background and 0.95 opacity need to be replicated.

## What's here

| Folder | Destination | Notes |
|---|---|---|
| `zsh/zshrc`, `zsh/zshenv` | `~/.zshrc`, `~/.zshenv` | Aliases and PATH. No secrets: tokens live in `~/.zshrc.local` |
| `nvim/` | `~/.config/nvim/` | The whole folder is the symlink, so the `nvim-pack-lock.json` that Neovim updates lands in the repository |
| `tmux/tmux.conf` | `~/.tmux.conf` | Plugins through tpm: `prefix + I` the first time |
| `herdr/` | `~/.config/herdr/` | Only `config.toml` and `vim-nav.sh`; the rest of the folder is server state |
| `rex/` | `~/.config/rex/` | Rex terminal: `init.lua` (keybindings, `ctrl+a` prefix like tmux and Herdr) and the Catppuccin Mocha Black theme |
| `ghostty/config` | depends on the system | See the table above |
| `git/` | `~/.gitconfig`, `~/.config/git/ignore` | Credentials come from `gh auth login`. Email lives in `~/.gitconfig.local` |
| `btop/btop.conf` | `~/.config/btop/btop.conf` | |
| `vscode/settings.json` | depends on the system | Extensions are listed in `vscode/extensions.txt`, installed by `bootstrap.sh` only if the `code` command exists |
| `mise/config.toml` | `~/.config/mise/config.toml` | Every CLI tool, runtime and global package. `mise install` installs, `mise upgrade` updates |
| `yazi/yazi.toml` | `~/.config/yazi/yazi.toml` | Enter on a `.md` file opens it in `mdfried`, with images |
| `opencode/opencode.json` | `~/.config/opencode/opencode.json` | |
| `ssh/config` | `~/.ssh/config` | Only the `config`. Keys never go here |
| `windows-terminal/` | merged into Windows Terminal's `settings.json` (WSL only) | `appearance.json` plus the Rex theme, applied by `apply.sh` |
| `claude/` | not linked | See below |

## Claude Code

Only `claude/mcp.json` is versioned, as a reference copy of `~/.claude/mcp.json`. `settings.json` stays out: Claude Code and plugin installers rewrite it, and it holds absolute paths from the machine and work plugins.

On a new machine: install the plugins, let them recreate their hooks, and set `env`, `permissions` and `enabledPlugins` by hand. The hooks, agents and skills in `~/.claude/` come from those installers and are not versioned here.

The GitHub MCP server reads its token from `HOMEBREW_GITHUB_API_TOKEN`, set in `~/.zshrc.local`.

## Updating

Symlinked files are edited in place, and changes show up in `git status` right away. For the rest:

```bash
cp ~/.claude/mcp.json claude/
```

To add a tool, `mise use -g <tool>` writes it straight into `mise/config.toml` through the symlink. `mise registry` lists the short names; anything with GitHub releases also works as `github:owner/repo`.

## Local configuration

This repository is public. Anything that applies to one machine only, such as email, work tools and taps and their aliases, lives in `.local` files in the home directory and is never versioned:

| File | Loaded by | Template |
|---|---|---|
| `~/.zshrc.local` | `zsh/zshrc` | `zsh/zshrc.local.example` |
| `~/.gitconfig.local` | the `[include]` in `git/gitconfig` | `git/gitconfig.local.example` |
| `~/.config/mise/conf.d/local.toml` | mise, after `config.toml` | `mise/local.toml.example` |

## Left out on purpose

- Credentials: `~/.npmrc`, `~/.config/gh/hosts.yml`, keys in `~/.ssh/`, `~/.kube/config`, `~/.docker/config.json`, `~/.claude.json`.
- `~/.aws/config` and `~/.granted/config`: they only hold profiles and account IDs, but don't belong in a repository that may be public.
- History, caches and runtimes (`.zsh_history`, `.cache`, `.local/share/mise`, `.cargo`, `.rustup`).
- starship, lazygit, lazydocker and k9s: they use their default config.
- `sensei`: a binary in `~/.local/bin` with no known public installer; install it separately.

## Known gaps

- `bootstrap.sh` has not been run end to end on a clean machine. `mise install` was tested on Ubuntu 24.04 under WSL 2; the macOS path has not been run yet.
- Homebrew's own Ruby crashes at random under WSL 2 with kernel 6.18 (segfaults inside its garbage collector), which is why this setup no longer uses it on Linux.
