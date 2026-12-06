#!/usr/bin/env bash
# Установка PPSSPP на Orange Pi 4 Pro (ARM64) и базовая настройка под PowerVR.
# Запускать от обычного пользователя: bash install-ppsspp.sh
set -euo pipefail

VERSION="v1.20.4"
ASSET="PPSSPP-${VERSION}-anylinux-aarch64.AppImage"
OPT="$HOME/.local/opt/ppsspp"
CFG_DIR="$HOME/.config/ppsspp/PSP/SYSTEM"
GAMES="$HOME/Games/psp"

echo "== 1/5 каталоги"
mkdir -p "$OPT" "$CFG_DIR" "$GAMES" "$HOME/.local/bin"

echo "== 2/5 эмулятор"
if [ ! -x "$OPT/PPSSPP.AppImage" ]; then
  curl -L --retry 3 -o "$OPT/PPSSPP.AppImage" \
    "https://github.com/hrydgard/ppsspp/releases/download/${VERSION}/${ASSET}"
  chmod +x "$OPT/PPSSPP.AppImage"
else
  echo "   уже установлен: $OPT/PPSSPP.AppImage"
fi

echo "== 3/5 конфиг графики"
if [ ! -f "$CFG_DIR/ppsspp.ini" ]; then
  cat > "$CFG_DIR/ppsspp.ini" <<'INI'
[General]
SetupWizardIncomplete = false

[Graphics]
GraphicsBackend = 3 (VULKAN)
InternalResolution = 2
MultiSampleLevel = 0
AnisotropyLevel = 5
TextureFiltering = 4
SkipBufferEffects = False
HighQualityDepth = 1
FullScreen = True
INI
else
  echo "   конфиг уже есть, не трогаю: $CFG_DIR/ppsspp.ini"
fi

echo "== 4/5 раскладка клавиш"
if [ ! -f "$CFG_DIR/controls.ini" ]; then
  cat > "$CFG_DIR/controls.ini" <<'INI'
[ControlMapping]
Up = 1-19,10-19
Down = 1-20,10-20
Left = 1-21,10-21
Right = 1-22,10-22
Cross = 1-66,10-189
Circle = 1-40,10-190
Square = 1-62,10-191
Triangle = 1-56,1-16,10-188
Start = 1-67,10-197
Select = 1-7,10-196
L = 1-45,10-194
R = 1-61,10-195
INI
else
  echo "   раскладка уже есть, не трогаю: $CFG_DIR/controls.ini"
fi

echo "== 5/5 скрипт запуска"
cat > "$HOME/.local/bin/nfs-rivals.sh" <<'SH'
#!/usr/bin/env bash
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
GAME="$HOME/Games/psp/Need for Speed - Underground Rivals (USA).chd"
cd "$HOME/.local/opt/ppsspp" || exit 1
exec ./PPSSPP.AppImage "$GAME" >> /tmp/ppsspp-launch.log 2>&1
SH
chmod +x "$HOME/.local/bin/nfs-rivals.sh"

echo
echo "Готово."
echo "Положите образ игры в: $GAMES"
echo "Запуск: bash $HOME/.local/bin/nfs-rivals.sh"
