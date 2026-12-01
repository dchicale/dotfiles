# dotfiles

Configuração do meu ambiente de desenvolvimento: zsh, Neovim, tmux, Herdr, Ghostty e ferramentas de apoio. Funciona em macOS (Apple Silicon) e Linux, com os mesmos arquivos nos dois.

## Máquina nova

```bash
git clone <este repositório> ~/git/dotfiles && cd ~/git/dotfiles
./bootstrap.sh            # pacotes de base, Homebrew, Brewfile e o que é instalado fora do brew
./install.sh --dry-run    # mostra os symlinks que serão criados
./install.sh              # cria os symlinks, com backup do que já existir
cp zsh/zshrc.local.example ~/.zshrc.local   # e preencha os tokens
cp git/gitconfig.local.example ~/.gitconfig.local   # e preencha o e-mail
```

O `install.sh` move qualquer arquivo existente para `~/.dotfiles-backup/<data>/` antes de trocar pelo symlink. Rodar de novo não faz nada no que já está ligado.

## macOS e Linux

Os dois sistemas usam o mesmo `Brewfile`, com Homebrew também no Linux. Assim as versões das ferramentas ficam iguais e nada depende do nome de pacote de cada distro.

O que muda por sistema:

| | macOS | Linux |
|---|---|---|
| Pacotes de base | já vêm com o sistema | `bootstrap.sh` instala compilador, git, zsh e clipboard por `apt`, `dnf` ou `pacman` |
| Ghostty | cask no `Brewfile` | pacote da distro: <https://ghostty.org/docs/install/binary> |
| Config do Ghostty | `~/Library/Application Support/com.mitchellh.ghostty/config` | `~/.config/ghostty/config` |
| Config do VS Code | `~/Library/Application Support/Code/User/` | `~/.config/Code/User/` |
| Clipboard do tmux | `pbcopy` | `wl-copy` (Wayland) ou `xclip` (X11), escolhido sozinho |
| Shell de login | zsh por padrão | `bootstrap.sh` troca para zsh com `chsh` |
| `terminal-notifier` | instalado | não existe |

Só o Ghostty tem configuração versionada. Para outro terminal com GPU (kitty, WezTerm, Alacritty), o resto do setup funciona igual; falta só replicar fundo preto `#000000` e opacidade 0.95.

## O que tem aqui

| Pasta | Destino | Notas |
|---|---|---|
| `zsh/zshrc`, `zsh/zshenv` | `~/.zshrc`, `~/.zshenv` | Aliases e PATH. Sem segredo: tokens ficam em `~/.zshrc.local` |
| `nvim/` | `~/.config/nvim/` | A pasta inteira é o symlink, então o `nvim-pack-lock.json` atualizado pelo Neovim já cai no repositório |
| `tmux/tmux.conf` | `~/.tmux.conf` | Plugins via tpm: `prefixo + I` na primeira vez |
| `herdr/` | `~/.config/herdr/` | Só `config.toml` e `vim-nav.sh`; o resto da pasta é estado do servidor |
| `ghostty/config` | varia por sistema | Ver tabela acima |
| `git/` | `~/.gitconfig`, `~/.config/git/ignore` | Credencial vem do `gh auth login`. E-mail fica em `~/.gitconfig.local` |
| `btop/btop.conf` | `~/.config/btop/btop.conf` | |
| `vscode/settings.json` | varia por sistema | Extensões estão no `Brewfile`, instaladas só se o comando `code` existir |
| `yazi/yazi.toml` | `~/.config/yazi/yazi.toml` | Enter em `.md` abre no `mdfried`, com imagens |
| `opencode/opencode.json` | `~/.config/opencode/opencode.json` | |
| `ssh/config` | `~/.ssh/config` | Só o `config`. Chave nunca entra aqui |
| `claude/` | não é ligado | Ver abaixo |
| `Brewfile` | — | Fórmulas, extensões do VS Code e pacotes globais de cargo, uv e npm |

## Claude Code

Só `claude/mcp.json` é versionado, como cópia de referência de `~/.claude/mcp.json`. O `settings.json` fica fora: o Claude Code e os instaladores de plugin reescrevem o arquivo, e ele traz caminhos absolutos da máquina e plugins do trabalho.

Em uma máquina nova: instale os plugins, deixe que eles recriem os hooks e configure `env`, `permissions` e `enabledPlugins` à mão. Os hooks, agentes e skills de `~/.claude/` vêm desses instaladores e não são versionados aqui.

O servidor MCP do GitHub lê o token de `HOMEBREW_GITHUB_API_TOKEN`, definido no `~/.zshrc.local`.

## Atualizar

Os arquivos ligados por symlink são editados no lugar e a mudança já aparece em `git status`. Para o resto:

```bash
cp ~/.claude/mcp.json claude/
```

O `Brewfile` é editado à mão. `brew bundle dump --force` apagaria os blocos condicionais de macOS e de VS Code; para ver o que mudou, gere em outro arquivo e compare:

```bash
brew bundle dump --file=/tmp/Brewfile.atual --force && diff Brewfile /tmp/Brewfile.atual
```

## Configuração local

O repositório é público. O que vale só para uma máquina, como e-mail, ferramentas e taps do trabalho e aliases delas, fica em arquivos `.local` na home, nunca versionados:

| Arquivo | Carregado por | Modelo |
|---|---|---|
| `~/.zshrc.local` | `zsh/zshrc` | `zsh/zshrc.local.example` |
| `~/.gitconfig.local` | `[include]` do `git/gitconfig` | `git/gitconfig.local.example` |
| `~/.Brewfile.local` | `bootstrap.sh`, depois do `Brewfile` | `Brewfile.local.example` |

## O que fica de fora, de propósito

- Credenciais: `~/.npmrc`, `~/.config/gh/hosts.yml`, chaves de `~/.ssh/`, `~/.kube/config`, `~/.docker/config.json`, `~/.claude.json`.
- `~/.aws/config` e `~/.granted/config`: só têm perfis e IDs de conta, mas não devem ir para repositório que possa ficar público.
- Históricos, caches e runtimes (`.zsh_history`, `.cache`, `.nvm`, `.cargo`, `.rustup`).
- starship, lazygit, lazydocker e k9s: usam a configuração padrão.
- `sensei`: binário em `~/.local/bin` sem instalador público conhecido; instalar à parte.

## Pendências conhecidas

- O `bootstrap.sh` não foi executado de ponta a ponta em máquina limpa. No Linux, o `install.sh` e o carregamento de zsh, tmux e git foram testados em contêiner Ubuntu 24.04.
- `ivoryheart/tap/herdr-world` é tap de terceiro: não confirmei se tem build para Linux. Se o `brew bundle` falhar nele, mova a linha para o bloco `if OS.mac?`.
- Os pacotes globais de npm do `Brewfile` (`pnpm`, `yarn`) precisam de um Node ativo: rode `nvm install --lts` antes, se o `brew bundle` reclamar.
