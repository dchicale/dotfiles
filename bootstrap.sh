#!/usr/bin/env bash
# Installs the tools the configs expect on a fresh macOS or Linux machine.
# Safe to re-run: each step is skipped when the tool is already there.
#
# The same Brewfile is used on both systems (Homebrew on Linux), so tool
# versions match and nothing depends on the distro's package names.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
os="$(uname -s)"
have() { command -v "$1" >/dev/null 2>&1; }

# Linux: what Homebrew needs to run, zsh, and a clipboard tool for nvim and tmux.
if [[ "$os" == "Linux" ]]; then
  if have apt-get; then
    sudo apt-get update
    sudo apt-get install -y build-essential procps curl file git zsh wl-clipboard xclip
  elif have dnf; then
    sudo dnf install -y @development-tools procps-ng curl file git zsh wl-clipboard xclip
  elif have pacman; then
    sudo pacman -S --needed --noconfirm base-devel procps-ng curl file git zsh wl-clipboard xclip
  else
    echo "gerenciador de pacotes não reconhecido: instale à mão compilador C, curl, git, zsh e wl-clipboard ou xclip" >&2
  fi
fi

if ! have brew; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
for brew_bin in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$brew_bin" ]]; then eval "$("$brew_bin" shellenv)"; break; fi
done

brew bundle --file="$repo/Brewfile"
# Machine-only packages. Private taps clone over SSH: the GitHub SSH key must be set up first.
[[ -f "$HOME/.Brewfile.local" ]] && brew bundle --file="$HOME/.Brewfile.local"

# Installed outside Homebrew on the original machine.
have rustup   || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
have mise     || curl -fsSL https://mise.run | sh
have herdr    || curl -fsSL https://herdr.dev/install.sh | sh
have claude   || curl -fsSL https://claude.ai/install.sh | bash
have opencode || curl -fsSL https://opencode.ai/install | bash

# tmux plugin manager; plugins themselves install with prefix + I inside tmux.
[[ -d "$HOME/.tmux/plugins/tpm" ]] || git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

have herdr && herdr integration install claude || true

# zsh as the login shell (macOS already uses it).
if [[ "$os" == "Linux" && "$(basename "${SHELL:-}")" != "zsh" ]]; then
  chsh -s "$(command -v zsh)" || echo "não consegui trocar o shell: rode chsh -s \$(command -v zsh)" >&2
fi

echo
echo "Pronto. Agora: ./install.sh, criar ~/.zshrc.local e ~/.gitconfig.local e abrir o nvim (os plugins instalam sozinhos)."
[[ "$os" == "Linux" ]] && echo "Ghostty no Linux: instale pelo pacote da distro, https://ghostty.org/docs/install/binary"
exit 0
