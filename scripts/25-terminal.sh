#!/usr/bin/env bash
# DESC: tmux, zellij, alacritty, mise e fonte Hack Nerd + links das configs
# Requer sudo.
set -euo pipefail
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

sudo pacman -S --needed --noconfirm tmux zellij alacritty mise ttf-hack-nerd

link() { # link <origem no repo> <destino>
  local src="$1" dst="$2"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    mv "$dst" "$dst.bak.$(date +%Y%m%d-%H%M%S)"
    echo "backup de $dst"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "$dst -> $src"
}

link "$DOTFILES/tmux/tmux.conf"   "$HOME/.tmux.conf"
link "$DOTFILES/alacritty"        "$HOME/.config/alacritty"
link "$DOTFILES/zellij/config.kdl"  "$HOME/.config/zellij/config.kdl"
link "$DOTFILES/zellij/layouts"     "$HOME/.config/zellij/layouts"
link "$DOTFILES/tmux/battery.sh"    "$HOME/.local/bin/dotfiles-battery"
chmod +x "$DOTFILES/tmux/battery.sh"

mkdir -p "$DOTFILES/zellij/plugins"
if [[ ! -f "$DOTFILES/zellij/plugins/gruvbox-bar.wasm" ]]; then
  curl -fsSL "https://github.com/magnuspedro/zellij-gruvbox-bar/releases/latest/download/gruvbox-bar.wasm" \
    -o "$DOTFILES/zellij/plugins/gruvbox-bar.wasm"
fi

ZELLIJ_PERMS="$HOME/.cache/zellij/permissions.kdl"
mkdir -p "$(dirname "$ZELLIJ_PERMS")"
if ! grep -Fq "$DOTFILES/zellij/plugins/gruvbox-bar.wasm" "$ZELLIJ_PERMS" 2>/dev/null; then
  cat >> "$ZELLIJ_PERMS" <<EOF
"$DOTFILES/zellij/plugins/gruvbox-bar.wasm" {
    ReadApplicationState
    RunCommands
    ChangeApplicationState
}
EOF
fi
