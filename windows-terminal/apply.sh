#!/usr/bin/env bash
# WSL only: gives every Windows Terminal profile (PowerShell, Ubuntu, cmd...) the
# same look as Ghostty and Rex. Windows Terminal cannot follow a symlink into WSL,
# so instead of linking, this merges the versioned settings into its settings.json:
#   - the color scheme, built from rex/themes/Catppuccin Mocha Black
#   - windows-terminal/appearance.json, set on profiles.defaults and on every
#     existing profile (the Ubuntu profile ships its own scheme and font, which
#     beat the defaults)
# It also installs JetBrainsMono Nerd Font for the Windows user if it is missing,
# the font Ghostty uses by default.
#
# Usage: windows-terminal/apply.sh [--dry-run]
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
dry=false
[[ "${1:-}" == "--dry-run" ]] && dry=true

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "not WSL: skipping Windows Terminal" >&2
  exit 0
fi
command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

theme="$repo/rex/themes/Catppuccin Mocha Black"
appearance="$repo/windows-terminal/appearance.json"
scheme_name="$(jq -r .colorScheme "$appearance")"

win_home="$(wslpath "$(powershell.exe -NoProfile -Command '$env:USERPROFILE' | tr -d '\r')")"
settings=""
for candidate in \
  "$win_home/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json" \
  "$win_home/AppData/Local/Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json" \
  "$win_home/AppData/Local/Microsoft/Windows Terminal/settings.json"; do
  if [[ -f "$candidate" ]]; then settings="$candidate"; break; fi
done
if [[ -z "$settings" ]]; then
  echo "Windows Terminal settings.json not found: open Windows Terminal once and run this again" >&2
  exit 1
fi

# Ghostty theme file (key = value, palette = N=#rrggbb) -> Windows Terminal scheme.
scheme="$(awk -F' *= *' -v name="$scheme_name" '
  BEGIN {
    split("black red green yellow blue purple cyan white", base, " ")
    for (i = 0; i < 8; i++) { key[i] = base[i + 1]; key[i + 8] = "bright" toupper(substr(base[i + 1], 1, 1)) substr(base[i + 1], 2) }
    printf "{\"name\":\"%s\"", name
  }
  $1 == "palette"              { printf ",\"%s\":\"%s\"", key[$2], $3 }
  $1 == "background"           { printf ",\"background\":\"%s\"", $2 }
  $1 == "foreground"           { printf ",\"foreground\":\"%s\"", $2 }
  $1 == "cursor-color"         { printf ",\"cursorColor\":\"%s\"", $2 }
  $1 == "selection-background" { printf ",\"selectionBackground\":\"%s\"", $2 }
  END { print "}" }
' "$theme")"

# settings.json may contain comments (JSONC); strip whole-line // comments before jq.
merged="$(sed -E 's#^[[:space:]]*//.*$##' "$settings" | jq --argjson scheme "$scheme" --slurpfile look "$appearance" '
  .theme = "dark"
  | .schemes = ([(.schemes // [])[] | select(.name != $scheme.name)] + [$scheme])
  | .profiles.defaults = ((.profiles.defaults // {}) + $look[0])
  | .profiles.list = [(.profiles.list // [])[] | . + $look[0]]
')"

if $dry; then
  echo "[dry-run] would write $settings:"
  echo "$merged" | jq '{theme, schemes: [.schemes[] | select(.name == "'"$scheme_name"'")], defaults: .profiles.defaults, profiles: [.profiles.list[] | .name]}'
else
  cp "$settings" "$settings.bak-$(date +%Y%m%d-%H%M%S)"
  printf '%s\n' "$merged" > "$settings"
  echo "Windows Terminal: $settings updated (backup next to it)"
fi

# Font: per-user install, no admin rights needed.
font_face="$(jq -r .font.face "$appearance")"
if powershell.exe -NoProfile -Command "Add-Type -AssemblyName System.Drawing; if ((New-Object System.Drawing.Text.InstalledFontCollection).Families.Name -match '^JetBrainsMono (NF|Nerd Font)$') { exit 0 } else { exit 1 }" >/dev/null 2>&1; then
  echo "font    $font_face already installed"
elif $dry; then
  echo "[dry-run] would install $font_face for the Windows user"
else
  echo "font    installing $font_face for the Windows user"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -Command '
    $ErrorActionPreference = "Stop"
    $zip = Join-Path $env:TEMP "JetBrainsMono.zip"
    $dir = Join-Path $env:TEMP "JetBrainsMono"
    Invoke-WebRequest "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" -OutFile $zip
    Expand-Archive $zip $dir -Force
    $fonts = Join-Path $env:LOCALAPPDATA "Microsoft\Windows\Fonts"
    New-Item -ItemType Directory -Force $fonts | Out-Null
    $key = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
    Get-ChildItem $dir -Filter "JetBrainsMonoNerdFont-*.ttf" | ForEach-Object {
      $dest = Join-Path $fonts $_.Name
      Copy-Item $_.FullName $dest -Force
      New-ItemProperty -Path $key -Name ($_.BaseName + " (TrueType)") -Value $dest -PropertyType String -Force | Out-Null
    }
    Remove-Item $zip, $dir -Recurse -Force
  '
  echo "        restart Windows Terminal to pick up the font"
fi
