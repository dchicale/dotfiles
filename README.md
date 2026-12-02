# dotfiles

My development environment for macOS and Linux: zsh, Neovim, tmux, Herdr, Rex, Ghostty, and the CLI tools installed through [mise](https://mise.jdx.dev).

## Setup

```bash
git clone <this repository> ~/git/dotfiles && cd ~/git/dotfiles
./bootstrap.sh            # base packages, then every CLI tool through mise
./install.sh              # symlinks; existing files go to ~/.dotfiles-backup/<date>/
cp zsh/zshrc.local.example ~/.zshrc.local           # then fill in the tokens
cp git/gitconfig.local.example ~/.gitconfig.local   # then fill in the email
```

Machine-specific settings live in `.local` files in the home directory and are never versioned (`~/.zshrc.local`, `~/.gitconfig.local`, `~/.config/mise/conf.d/local.toml`).

## What's here

| Folder | Destination | Notes |
|---|---|---|
| `zsh/zshrc`, `zsh/zshenv` | `~/.zshrc`, `~/.zshenv` | Aliases and PATH. No secrets: tokens live in `~/.zshrc.local` |
| `nvim/` | `~/.config/nvim/` | The whole folder is the symlink, so the `nvim-pack-lock.json` that Neovim updates lands in the repository |
| `tmux/tmux.conf` | `~/.tmux.conf` | Plugins through tpm: `prefix + I` the first time |
| `herdr/` | `~/.config/herdr/` | Only `config.toml` and `vim-nav.sh`; the rest of the folder is server state |
| `rex/` | `~/.config/rex/` | Rex terminal: `init.lua` (keybindings, `ctrl+a` prefix like tmux and Herdr) and the Catppuccin Mocha Black theme |
| `ghostty/config` | `~/.config/ghostty/config` (Linux), `~/Library/Application Support/com.mitchellh.ghostty/config` (macOS) | Not used on WSL: Windows Terminal gets the same look |
| `git/` | `~/.gitconfig`, `~/.config/git/ignore` | Credentials come from `gh auth login`. Email lives in `~/.gitconfig.local` |
| `btop/btop.conf` | `~/.config/btop/btop.conf` | |
| `vscode/settings.json` | depends on the system | Extensions are listed in `vscode/extensions.txt`, installed by `bootstrap.sh` only if the `code` command exists |
| `mise/config.toml` | `~/.config/mise/config.toml` | Every CLI tool, runtime and global package. `mise install` installs, `mise upgrade` updates |
| `yazi/yazi.toml` | `~/.config/yazi/yazi.toml` | Enter on a `.md` file opens it in `mdfried`, with images |
| `opencode/opencode.json` | `~/.config/opencode/opencode.json` | |
| `ssh/config` | `~/.ssh/config` | Only the `config`. Keys never go here |
| `windows-terminal/` | merged into Windows Terminal's `settings.json` (WSL only) | `appearance.json` plus the Rex theme, applied by `apply.sh` |
| `claude/mcp.json` | not linked | Reference copy of `~/.claude/mcp.json` |
