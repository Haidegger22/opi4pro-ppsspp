# PPSSPP + Need for Speed: Underground Rivals на Orange Pi 4 Pro

Практическое руководство: как поставить эмулятор PSP на плату с Allwinner A733
(Orange Pi 4 Pro), настроить графику под слабый GPU PowerVR и получить играбельный
Need for Speed: Underground Rivals.

Проверено на живой плате: Debian 13 (Trixie), ядро 6.6.98, панель 1024×600,
GPU PowerVR B-Series BXM-4-64 (Vulkan 1.3.277).

## Что внутри

- [INSTALL.md](INSTALL.md) — пошаговая установка копипастой, со скриптами.
- [docs/nfsu-rivals.md](docs/nfsu-rivals.md) — про саму игру: версии, управление, режимы.
- [docs/performance.md](docs/performance.md) — замеры FPS, что влияет, какие настройки выбирать.
- [scripts/](scripts/) — готовые скрипты установки и запуска.
- [docs/usb-gamepad.md](docs/usb-gamepad.md) — USB-геймпад SNES-типа (DragonRise 0079:0006): раскладка кнопок, проверка, работа без маппинга.

## Коротко

```bash
# 1. Эмулятор
mkdir -p ~/.local/opt/ppsspp && cd ~/.local/opt/ppsspp
curl -L -o PPSSPP.AppImage \
  https://github.com/hrydgard/ppsspp/releases/download/v1.20.4/PPSSPP-v1.20.4-anylinux-aarch64.AppImage
chmod +x PPSSPP.AppImage

# 2. Игра (образ PSP, формат .chd/.iso/.cso) — кладём в ~/Games/psp
# 3. Запуск
./PPSSPP.AppImage "$HOME/Games/psp/Need for Speed - Underground Rivals (USA).chd"
```

## Главные выводы

1. **PSP на этой плате идёт, PS2 — нет.** PS2-версия NFSU упирается в эмуляцию
   Emotion Engine и GS: 6–13 FPS в гонке. PSP-версия на Vulkan держит полную скорость
   эмуляции, а FPS ограничен самой игрой (30).
2. **Рендерер — Vulkan.** OpenGL на PowerVR идёт через zink и заметно медленнее.
3. **MSAA включать нельзя.** На PowerVR сглаживание даёт артефакты: вертикальные
   полосы и «пунктир» по кадру. Качество берём внутренним разрешением, а не MSAA.
4. **5× разрешение — и при этом 30 FPS.** В реальной гонке игра идёт на полных
   30 кадрах без просадок; ранние цифры «19–20» были артефактом замера в меню
   (метод по смене кадров занижает статичные сцены).
5. **Клавиатурная раскладка настраивается в `controls.ini`** числовыми кодами
   (Android keycode), а не буквами — буквы зависят от языковой раскладки.

## Совместимость

| Компонент | Значение |
|---|---|
| Плата | Orange Pi 4 Pro (A733, sun60iw2) |
| ОС | Debian 13 Trixie, ядро 6.6.98 |
| GPU | PowerVR B-Series BXM-4-64, Vulkan 1.3 |
| PPSSPP | 1.20.4 (AppImage, anylinux-aarch64) |
| Игра | NFS Underground Rivals (USA), ULUS-10007 |

Лицензия: MIT (тексты и скрипты). Образы игр и BIOS не распространяются.
