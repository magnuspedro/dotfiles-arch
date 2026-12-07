#!/usr/bin/env bash
# DESC: Barra de menu no topo (logo do Arch, menu global), dock estilo Mac embaixo e Overview
# Recria os painéis do Plasma do zero (idempotente).
set -euo pipefail

TOP_HEIGHT=30
DOCK_HEIGHT=44
DOCK_LAUNCHERS="applications:firefox.desktop,applications:org.kde.dolphin.desktop,applications:Alacritty.desktop"
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Logo do Arch em amarelo Gruvbox (icons/arch-gruvbox.svg), copiado para o hicolor do usuário.
# Caminho absoluto: não depende do tema de ícones carregado.
ICON="$HOME/.local/share/icons/hicolor/scalable/apps/arch-gruvbox.svg"
mkdir -p "$(dirname "$ICON")"
cp "$DOTFILES/icons/arch-gruvbox.svg" "$ICON"

# Botões de janela à esquerda, na ordem do Mac: fechar (X), minimizar (I), maximizar (A)
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft XIA
kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight ""
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true

# Menu global para apps GTK: a sessão Wayland não lê o xinitrc.d do appmenu-gtk-module
mkdir -p "$HOME/.config/environment.d"
printf 'GTK_MODULES=appmenu-gtk-module\n' > "$HOME/.config/environment.d/90-appmenu.conf"

# Overview (Mission Control): Ctrl+Cima ou Meta+Cima, mantendo Meta+W (ao vivo também, sem esperar login)
kwriteconfig6 --file kglobalshortcutsrc --group kwin --key Overview $'Ctrl+Up\tMeta+Up\tMeta+W,Meta+W,Toggle Overview'
busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel setShortcut asaiu \
  4 kwin Overview KWin "Toggle Overview" 3 83886099 285212691 268435543 6 >/dev/null 2>&1 || true

qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
// 1) remove os painéis atuais do Plasma
panels().slice().forEach(function (p) { p.remove(); });

// 2) barra de menu no topo: logo do Arch, menu global, espaço, bandeja, relógio
var top = new Panel();
top.location = 'top';
top.height = $TOP_HEIGHT;
top.floating = false;
top.lengthMode = 'fill';
top.hiding = 'none';
var k = top.addWidget('org.kde.plasma.kickoff');
k.currentConfigGroup = ['General'];
k.writeConfig('icon', '$ICON');
k.reloadConfig();
top.addWidget('org.kde.plasma.appmenu');
top.addWidget('org.kde.plasma.panelspacer');
top.addWidget('org.kde.plasma.systemtray');
top.addWidget('org.kde.plasma.digitalclock');

// 3) dock embaixo, estilo Mac: flutuante, centralizada, do tamanho dos ícones, esconde sozinha.
//    Mostra os apps de todas as áreas de trabalho e atividades.
//    Apps abertos ganham um ponto embaixo (no lugar da linha) pelo tema do Plasma gruvbox-dock (65-theme.sh).
var dock = new Panel();
dock.location = 'bottom';
dock.height = $DOCK_HEIGHT;
dock.floating = true;
dock.lengthMode = 'fit';
dock.alignment = 'center';
dock.hiding = 'autohide';
try { dock.opacity = 'translucent'; } catch (e) {}
var t = dock.addWidget('org.kde.plasma.icontasks');
t.currentConfigGroup = ['General'];
t.writeConfig('launchers', '$DOCK_LAUNCHERS');
t.writeConfig('showOnlyCurrentDesktop', false);
t.writeConfig('showOnlyCurrentActivity', false);
t.reloadConfig();
" >/dev/null

echo "Barra do topo e dock recriadas."
