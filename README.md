# dotfiles

My development environment: zsh, Neovim, tmux, Herdr, Rex, Ghostty and supporting tools. Works on macOS (Apple Silicon) and Linux, with the same files on both.

## New machine

```bash
git clone <this repository> ~/git/dotfiles && cd ~/git/dotfiles
./bootstrap.sh            # base packages, Homebrew, the Brewfile and tools installed outside brew
./install.sh --dry-run    # shows the symlinks that will be created
./install.sh              # creates the symlinks, backing up anything already there
cp zsh/zshrc.local.example ~/.zshrc.local   # then fill in the tokens
cp git/gitconfig.local.example ~/.gitconfig.local   # then fill in the email
```

`install.sh` moves any existing file to `~/.dotfiles-backup/<date>/` before replacing it with the symlink. Running it again leaves already linked files alone.

## macOS and Linux

Both systems use the same `Brewfile`, with Homebrew on Linux too. Tool versions stay the same and nothing depends on each distro's package names.

What changes per system:

| | macOS | Linux |
|---|---|---|
| Base packages | ship with the system | `bootstrap.sh` installs a compiler, git, zsh and a clipboard tool with `apt`, `dnf` or `pacman` |
| Ghostty | cask in the `Brewfile` | distro package: <https://ghostty.org/docs/install/binary> |
| Ghostty config | `~/Library/Application Support/com.mitchellh.ghostty/config` | `~/.config/ghostty/config` |
| VS Code config | `~/Library/Application Support/Code/User/` | `~/.config/Code/User/` |
| tmux clipboard | `pbcopy` | `wl-copy` (Wayland) or `xclip` (X11), picked automatically |
| Login shell | zsh by default | `bootstrap.sh` switches to zsh with `chsh` |
| `terminal-notifier` | installed | not available |

Ghostty is the only terminal whose config `install.sh` links (`alacritty/` is an older config, kept but not linked). With another GPU terminal (kitty, WezTerm, Alacritty) the rest of the setup works the same; only the black `#000000` background and 0.95 opacity need to be replicated.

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
| `vscode/settings.json` | depends on the system | Extensions are in the `Brewfile`, installed only if the `code` command exists |
| `yazi/yazi.toml` | `~/.config/yazi/yazi.toml` | Enter on a `.md` file opens it in `mdfried`, with images |
| `opencode/opencode.json` | `~/.config/opencode/opencode.json` | |
| `ssh/config` | `~/.ssh/config` | Only the `config`. Keys never go here |
| `claude/` | not linked | See below |
| `Brewfile` | — | Formulae, VS Code extensions and global cargo, uv and npm packages |

## Claude Code

Only `claude/mcp.json` is versioned, as a reference copy of `~/.claude/mcp.json`. `settings.json` stays out: Claude Code and plugin installers rewrite it, and it holds absolute paths from the machine and work plugins.

On a new machine: install the plugins, let them recreate their hooks, and set `env`, `permissions` and `enabledPlugins` by hand. The hooks, agents and skills in `~/.claude/` come from those installers and are not versioned here.

The GitHub MCP server reads its token from `HOMEBREW_GITHUB_API_TOKEN`, set in `~/.zshrc.local`.

## Updating

Symlinked files are edited in place, and changes show up in `git status` right away. For the rest:

```bash
cp ~/.claude/mcp.json claude/
```

The `Brewfile` is edited by hand. `brew bundle dump --force` would drop the macOS and VS Code conditional blocks; to see what changed, dump to another file and compare:

```bash
brew bundle dump --file=/tmp/Brewfile.current --force && diff Brewfile /tmp/Brewfile.current
```

## Local configuration

This repository is public. Anything that applies to one machine only, such as email, work tools and taps and their aliases, lives in `.local` files in the home directory and is never versioned:

| File | Loaded by | Template |
|---|---|---|
| `~/.zshrc.local` | `zsh/zshrc` | `zsh/zshrc.local.example` |
| `~/.gitconfig.local` | the `[include]` in `git/gitconfig` | `git/gitconfig.local.example` |
| `~/.Brewfile.local` | `bootstrap.sh`, after the `Brewfile` | `Brewfile.local.example` |

## Left out on purpose

- Credentials: `~/.npmrc`, `~/.config/gh/hosts.yml`, keys in `~/.ssh/`, `~/.kube/config`, `~/.docker/config.json`, `~/.claude.json`.
- `~/.aws/config` and `~/.granted/config`: they only hold profiles and account IDs, but don't belong in a repository that may be public.
- History, caches and runtimes (`.zsh_history`, `.cache`, `.nvm`, `.cargo`, `.rustup`).
- starship, lazygit, lazydocker and k9s: they use their default config.
- `sensei`: a binary in `~/.local/bin` with no known public installer; install it separately.

## Known gaps

- `bootstrap.sh` has not been run end to end on a clean machine. On Linux, `install.sh` and loading zsh, tmux and git were tested in an Ubuntu 24.04 container.
- `ivoryheart/tap/herdr-world` is a third-party tap: Linux builds are unconfirmed. If `brew bundle` fails on it, move the line into the `if OS.mac?` block.
- The global npm packages in the `Brewfile` (`pnpm`, `yarn`) need an active Node: run `nvm install --lts` first if `brew bundle` complains.
