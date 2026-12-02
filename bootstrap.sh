#!/usr/bin/env bash
# Installs the tools the configs expect on a fresh macOS or Linux machine.
# Safe to re-run: each step is skipped when the tool is already there.
#
# No Homebrew: the system package manager installs only a compiler and a few
# base packages, and mise (mise/config.toml) installs every CLI tool from
# prebuilt binaries, the same versions on both systems.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
os="$(uname -s)"
have() { command -v "$1" >/dev/null 2>&1; }

# 1. Base packages: a C compiler (cargo and nvim-treesitter build with it), zsh,
#    archive tools for mise, a clipboard tool for nvim and tmux, and the few
#    libraries and services that have no prebuilt binary.
case "$os" in
  Linux)
    if have apt-get; then
      sudo apt-get update
      sudo apt-get install -y build-essential pkg-config libssl-dev curl file git zsh unzip xz-utils \
        wl-clipboard xclip imagemagick redis-server libsdl2-2.0-0
    elif have dnf; then
      sudo dnf install -y @development-tools pkgconf openssl-devel curl file git zsh unzip xz \
        wl-clipboard xclip ImageMagick redis SDL2
    elif have pacman; then
      sudo pacman -S --needed --noconfirm base-devel pkgconf openssl curl file git zsh unzip xz \
        wl-clipboard xclip imagemagick redis sdl2
    else
      echo "unknown package manager: install a C compiler, curl, git, zsh, unzip, xz and wl-clipboard or xclip by hand" >&2
    fi
    ;;
  Darwin)
    # Apple's command line tools: compiler, git, make. zsh and curl ship with macOS.
    xcode-select -p >/dev/null 2>&1 || {
      xcode-select --install
      echo "Finish the Command Line Tools install in the dialog, then run ./bootstrap.sh again." >&2
      exit 1
    }
    ;;
  *)
    echo "unsupported system: $os" >&2
    exit 1
    ;;
esac

# 2. Toolchains with their own installers.
have rustup || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

have mise || curl -fsSL https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"

# 3. Every CLI tool, runtime and global package. mise reads ~/.config/mise/config.toml,
#    so link it now if install.sh has not run yet.
mkdir -p "$HOME/.config/mise"
[[ -e "$HOME/.config/mise/config.toml" ]] || ln -s "$repo/mise/config.toml" "$HOME/.config/mise/config.toml"
mise install --yes
eval "$(mise activate bash --shims)"

# 4. Tools that ship their own installer and update themselves.
have herdr    || curl -fsSL https://herdr.dev/install.sh | sh
have claude   || curl -fsSL https://claude.ai/install.sh | bash
have opencode || curl -fsSL https://opencode.ai/install | bash

# tmux plugin manager; plugins themselves install with prefix + I inside tmux.
[[ -d "$HOME/.tmux/plugins/tpm" ]] || git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"

have herdr && herdr integration install claude || true

# 5. VS Code extensions, only where the `code` CLI exists (on WSL, the Windows one).
if have code; then
  installed="$(code --list-extensions 2>/dev/null | tr '[:upper:]' '[:lower:]')"
  grep -v -e '^#' -e '^$' "$repo/vscode/extensions.txt" | while read -r ext; do
    grep -qx "$(tr '[:upper:]' '[:lower:]' <<<"$ext")" <<<"$installed" || code --install-extension "$ext" || true
  done
fi

# 6. zsh as the login shell (macOS already uses it).
if [[ "$os" == "Linux" && "$(basename "${SHELL:-}")" != "zsh" ]]; then
  chsh -s "$(command -v zsh)" || echo "could not change the login shell: run chsh -s \$(command -v zsh)" >&2
fi

echo
echo "Done. Next: ./install.sh, create ~/.zshrc.local and ~/.gitconfig.local, then open nvim (plugins install themselves)."
if [[ "$os" == "Darwin" ]]; then
  # Apps and system libraries with no prebuilt CLI binary. Homebrew is optional:
  # used when it is already installed, otherwise install these by hand.
  if have brew; then
    brew install imagemagick redis sdl2-compat terminal-notifier
    brew install --cask ghostty font-jetbrains-mono
  else
    echo "Without Homebrew, install these by hand (all optional):"
    echo "  Ghostty: https://ghostty.org/download"
    echo "  JetBrains Mono font (mdfried headers): https://www.jetbrains.com/lp/mono/"
    echo "  imagemagick (snacks.nvim image previews), redis, sdl2: see the README"
  fi
elif ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "Ghostty on Linux: install the distro package, https://ghostty.org/docs/install/binary"
fi
exit 0
