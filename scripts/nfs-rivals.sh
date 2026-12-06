#!/usr/bin/env bash
# Запуск Need for Speed: Underground Rivals (PSP) в PPSSPP.
# Скопируйте в ~/.local/bin/nfs-rivals.sh и сделайте исполняемым.
set -u
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
GAME="$HOME/Games/psp/Need for Speed - Underground Rivals (USA).chd"
cd "$HOME/.local/opt/ppsspp" || exit 1
exec ./PPSSPP.AppImage "$GAME" >> /tmp/ppsspp-launch.log 2>&1
