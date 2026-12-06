# Установка PPSSPP на Orange Pi 4 Pro

Все команды — копипастой, от пользователя `orangepi` (не root).
Пути указаны относительно `$HOME`; если у вас другой пользователь — подставьте свои.

## 0. Что понадобится

- Orange Pi 4 Pro с Debian 13 и рабочим столом (проверено на MATE, панель 1024×600);
- ~2 ГБ свободного места на NVMe;
- образ игры PSP в формате `.chd`, `.iso` или `.cso`;
- интернет (эмулятор ~47 МБ).

## 1. Эмулятор

Официальные сборки PPSSPP для ARM64 Linux выходят как AppImage — установка не нужна.

```bash
mkdir -p ~/.local/opt/ppsspp
cd ~/.local/opt/ppsspp
curl -L --retry 3 -o PPSSPP.AppImage \
  https://github.com/hrydgard/ppsspp/releases/download/v1.20.4/PPSSPP-v1.20.4-anylinux-aarch64.AppImage
chmod +x PPSSPP.AppImage
```

Проверка версии:

```bash
./PPSSPP.AppImage --version
```

> AppImage требует FUSE. Если его нет: `./PPSSPP.AppImage --appimage-extract`
> и запускать `squashfs-root/AppRun`.

## 2. Образ игры

```bash
mkdir -p ~/Games/psp
# положите сюда файл, например:
#   ~/Games/psp/Need for Speed - Underground Rivals (USA).chd
ls -lh ~/Games/psp/
```

Форматы: `.chd` (сжатый, рекомендуется), `.iso`, `.cso`.
Для `.chd` из архива с вложенным zip — распаковывать только нужный файл:

```bash
unzip -o -j archive.zip "*/Need for Speed - Underground Rivals (USA).chd" -d ~/Games/psp
```

## 3. Первый запуск и мастер настройки

```bash
export DISPLAY=:0 XAUTHORITY=$HOME/.Xauthority
cd ~/.local/opt/ppsspp
./PPSSPP.AppImage "$HOME/Games/psp/Need for Speed - Underground Rivals (USA).chd"
```

При первом старте PPSSPP открывает мастер. Если окно остаётся чёрным — мастер
не завершён; лечится флагом в конфиге (см. шаг 4).

## 4. Конфиг: графика под PowerVR

Файлы настроек:

```
~/.config/ppsspp/PSP/SYSTEM/ppsspp.ini    — общие настройки
~/.config/ppsspp/PSP/SYSTEM/controls.ini  — привязки клавиш
```

Скрипт `scripts/install-ppsspp.sh` создаёт их сам. Вручную достаточно этих строк
в `ppsspp.ini`:

```ini
[Graphics]
GraphicsBackend = 3 (VULKAN)
InternalResolution = 2
MultiSampleLevel = 0
AnisotropyLevel = 5
TextureFiltering = 4
SkipBufferEffects = False
HighQualityDepth = 1
FullScreen = True

[General]
SetupWizardIncomplete = false
```

Почему так:

- `GraphicsBackend = 3` — Vulkan. OpenGL на PowerVR идёт через zink (эмуляция GL
  поверх Vulkan) и теряет кадры.
- `InternalResolution` — множитель от 512×272: 2 — умеренно (около 3×), 5 — максимум.
  На максимуме игра выглядит отлично, а в гонке держатся полные 30 FPS.
- `MultiSampleLevel = 0` — MSAA обязателен к выключению, иначе артефакты
  (полосы и пунктир) на PowerVR.
- `AnisotropyLevel = 5` — 16× фильтрация, стоит копейки.
- `TextureFiltering = 4` — максимальное качество фильтрации текстур.
- `SkipBufferEffects = False` — не отключать постобработку, это часть картинки.

## 5. Управление

PPSSPP хранит привязки в `controls.ini` **числовыми кодами Android** (`1-XX`),
а не буквами. Буквы и символы зависят от раскладки: при русской раскладке
`точка` даёт `ю`, и привязка «не работает».

Рабочая раскладка для NFS Underground Rivals:

| Клавиша | Код | Кнопка PSP | В игре |
|---|---|---|---|
| Enter | 1-66 | Cross (×) | газ |
| L | 1-40 | Circle (○) | нитро |
| Space | 1-62 | Square (□) | тормоз/назад |
| . (точка) | 1-56 | Triangle (△) | сброс машины, «назад» в меню |
| Backspace | 1-67 | Start | пауза |
| 0 | 1-7 | Select | смена камеры |
| Q | 1-45 | L (шифт) | обзор назад |
| Tab | 1-61 | R (шифт) | ручник (E-Brake) |
| стрелки | 1-19…22 | D-pad | руль |

Пример `controls.ini` целиком — в `scripts/controls.ini`.

> Важно: ручник в NFSU Rivals — это **R**, нитро — **○**, обзор назад — **L**.
> Если повесить «ручник» на ○, машина будет ускоряться, а не тормозить.

## 6. Ярлык запуска

`scripts/nfs-rivals.sh` кладётся в `~/.local/bin`, рядом — `.desktop` для меню
и карусели:

```bash
install -Dm755 scripts/nfs-rivals.sh ~/.local/bin/nfs-rivals.sh
```

Проверенный запуск:

```bash
bash ~/.local/bin/nfs-rivals.sh
```

## 7. Частые проблемы

| Симптом | Причина | Решение |
|---|---|---|
| Чёрный экран, игра «висит» | не завершён мастер настройки | `SetupWizardIncomplete = false` |
| Артефакты: полосы, пунктир | включён MSAA | `MultiSampleLevel = 0` |
| Буквы не работают, цифры работают | русская раскладка | переключить на EN или назначить цифру |
| Медленно, 5–10 FPS | OpenGL/zink или 5× | Vulkan, `InternalResolution = 2` |
| Нет звука/треск | буфер PulseAudio | запускать через скрипт (там выставлен буфер) |

## 8. Что НЕ стоит делать

- Ставить PS2-версию NFSU: эмуляция Emotion Engine+GS на этой плате даёт 6–13 FPS.
- Включать MSAA «для красоты» — на PowerVR он ломает картинку.
- Гоняться за 60 FPS в Rivals: игра рассчитана на 30, ограничитель в коде.
