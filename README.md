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

## Left out on purpose

- Credentials: `~/.npmrc`, `~/.config/gh/hosts.yml`, keys in `~/.ssh/`, `~/.kube/config`, `~/.docker/config.json`, `~/.claude.json`.
- `~/.aws/config` and `~/.granted/config`: they only hold profiles and account IDs, but don't belong in a repository that may be public.
- `~/.claude/settings.json`: Claude Code and plugin installers rewrite it, and it holds machine-specific paths. Only `claude/mcp.json` is kept, as a reference copy.
- History, caches and runtimes (`.zsh_history`, `.cache`, `.local/share/mise`, `.cargo`, `.rustup`).
- starship, lazygit, lazydocker and k9s: they use their default config.
- `sensei`: a binary in `~/.local/bin` with no known public installer; install it separately.

## Known gaps

- `bootstrap.sh` has not been run end to end on a clean machine. `mise install` was tested on Ubuntu 24.04 under WSL 2; the macOS path has not been run yet.
- Homebrew's own Ruby crashes at random under WSL 2 with kernel 6.18 (segfaults inside its garbage collector), which is why this setup no longer uses it on Linux.
