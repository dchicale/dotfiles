# One Brewfile for macOS and Linux (Homebrew on Linux).
# Hand-edited: `brew bundle dump --force` would drop the OS conditionals below.
# Packages for one machine only (work tools, private taps) go in ~/.Brewfile.local.
tap "common-fate/granted"
tap "github/gh"
tap "ivoryheart/tap", "https://github.com/IvoryHeart/homebrew-tap"
tap "peonping/tap", "https://github.com/PeonPing/homebrew-tap"
# Static checker for GitHub Actions workflow files
brew "actionlint"
# Resource monitor. C++ version and continuation of bashtop and bpytop
brew "btop"
# Cross-platform make
brew "cmake"
# Docker Credential Helper for Amazon ECR
brew "docker-credential-helper-ecr"
# Image conversion, used by snacks.nvim image previews
brew "imagemagick"
# Modern, maintained replacement for ls
brew "eza"
# Like neofetch, but much faster because written mostly in C
brew "fastfetch"
# Simple, fast and user-friendly alternative to find
brew "fd"
# Command-line fuzzy finder written in Go
brew "fzf"
# GitHub command-line tool
brew "gh"
# GitHub Model Context Protocol server for AI tools
brew "github-mcp-server"
# Easiest way to access your cloud
brew "granted"
# Kubernetes CLI To Manage Your Clusters In Style!
brew "k9s"
# Lazier way to manage everything docker
brew "lazydocker"
# Simple terminal UI for git commands
brew "lazygit"
# Ambitious Vim-fork focused on extensibility and agility
brew "neovim"
# Manage multiple Node.js versions
brew "nvm"
# Markdown viewer for the terminal that renders images (used by yazi)
brew "mdfried"
# Smart, Fast and Extensible Build System
brew "nx"
# Persistent key-value database, with built-in net interface
brew "redis"
# Search tool like grep and The Silver Searcher
brew "ripgrep"
# SDL2 compatibility layer that uses SDL3 behind the scenes
brew "sdl2-compat"
# Cross-shell prompt (used by zshrc)
brew "starship"
# Terminal multiplexer
brew "tmux"
# Extremely fast Python package installer and resolver, written in Rust
brew "uv"
# Terminal file manager with image previews (kitty graphics)
brew "yazi"
# Process YAML, JSON, XML, CSV and properties documents from the CLI
brew "yq"
# Visual IDE for AI agents with office, mindmaps and boards
brew "ivoryheart/tap/herdr-world", trusted: true
cargo "aifredo"
uv "specify-cli", source: "git+https://github.com/github/spec-kit.git"
npm "pnpm"
npm "yarn"

# macOS only. On Linux, Ghostty comes from the distro (see README).
if OS.mac?
  # Send macOS User Notifications from the command-line
  brew "terminal-notifier"
  cask "ghostty"
  # System copy of Ghostty's built-in font, so other apps can use it (mdfried headers)
  cask "font-jetbrains-mono"
end

# VS Code extensions, only where the `code` CLI is installed
if system("command -v code >/dev/null 2>&1")
  vscode "arichika.previewseqdiag-vscode"
  vscode "catppuccin.catppuccin-vsc"
  vscode "catppuccin.catppuccin-vsc-icons"
  vscode "d8aware.vscode-mermaid-extension"
  vscode "github.github-vscode-theme"
  vscode "johnpapa.vscode-peacock"
  vscode "mermaidchart.vscode-mermaid-chart"
  vscode "mkxml.vscode-filesize"
  vscode "ms-azuretools.vscode-containers"
  vscode "ms-python.debugpy"
  vscode "ms-python.python"
  vscode "ms-python.vscode-pylance"
  vscode "ms-python.vscode-python-envs"
  vscode "ms-vscode.cpptools-themes"
  vscode "ms-vscode.makefile-tools"
  vscode "mscgenjs.vscode-mscgen"
  vscode "nrwl.angular-console"
  vscode "repreng.csv"
  vscode "vintharas.learn-vim"
  vscode "vscode-icons-team.vscode-icons"
  vscode "vscodevim.vim"
end
