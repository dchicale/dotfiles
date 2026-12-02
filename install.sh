#!/usr/bin/env bash
# Symlinks the versioned configs into place, on macOS and Linux.
# An existing file is moved to ~/.dotfiles-backup/<timestamp>/ before it is replaced.
#
# Usage: ./install.sh [--dry-run]
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
dry=false
[[ "${1:-}" == "--dry-run" ]] && dry=true

# The only destinations that differ between systems.
case "$(uname -s)" in
  Darwin)
    ghostty_dir="$HOME/Library/Application Support/com.mitchellh.ghostty"
    vscode_dir="$HOME/Library/Application Support/Code/User"
    ;;
  Linux)
    ghostty_dir="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty"
    vscode_dir="${XDG_CONFIG_HOME:-$HOME/.config}/Code/User"
    ;;
  *)
    echo "unsupported system: $(uname -s)" >&2
    exit 1
    ;;
esac

# source (relative to the repo) | destination
links=(
  "zsh/zshrc|$HOME/.zshrc"
  "zsh/zshenv|$HOME/.zshenv"
  "nvim|$HOME/.config/nvim"
  "tmux/tmux.conf|$HOME/.tmux.conf"
  "herdr/config.toml|$HOME/.config/herdr/config.toml"
  "herdr/vim-nav.sh|$HOME/.config/herdr/vim-nav.sh"
  "ghostty/config|$ghostty_dir/config"
  "git/gitconfig|$HOME/.gitconfig"
  "git/ignore|$HOME/.config/git/ignore"
  "btop/btop.conf|$HOME/.config/btop/btop.conf"
  "yazi/yazi.toml|$HOME/.config/yazi/yazi.toml"
  "rex|$HOME/.config/rex"
  "vscode/settings.json|$vscode_dir/settings.json"
  "mise/config.toml|$HOME/.config/mise/config.toml"
  "opencode/opencode.json|$HOME/.config/opencode/opencode.json"
  "ssh/config|$HOME/.ssh/config"
)

run() { if $dry; then echo "  [dry-run] $*"; else "$@"; fi; }

for entry in "${links[@]}"; do
  src="$repo/${entry%%|*}"
  dst="${entry#*|}"

  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "ok      $dst"
    continue
  fi

  echo "link    $dst -> $src"
  run mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" || -L "$dst" ]]; then
    rel="${dst#"$HOME"/}"
    run mkdir -p "$backup/$(dirname "$rel")"
    run mv "$dst" "$backup/$rel"
    echo "        backed up to $backup/$rel"
  fi
  run ln -s "$src" "$dst"
done

run chmod 700 "$HOME/.ssh"

# WSL: Windows Terminal can't read a symlink into WSL, so its settings are merged instead.
if grep -qi microsoft /proc/version 2>/dev/null; then
  echo
  if $dry; then "$repo/windows-terminal/apply.sh" --dry-run; else "$repo/windows-terminal/apply.sh"; fi
fi

if [[ ! -f "$HOME/.zshrc.local" ]]; then
  echo
  echo "Missing ~/.zshrc.local (tokens). Template: $repo/zsh/zshrc.local.example"
fi
echo
echo "claude/ is not symlinked: see the Claude Code section of the README."
