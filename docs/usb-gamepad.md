# USB-геймпад (DragonRise 0079:0006) в PPSSPP

Проверено на Orange Pi 4 Pro: дешёвый USB-геймпад в стиле SNES — D-pad,
четыре цветные кнопки, Select, Start и два шифта. Работает в PPSSPP
**без ручного маппинга**.

## Определение

```
$ lsusb
Bus 001 Device 002: ID 0079:0006 DragonRise Inc. PC TWIN SHOCK Gamepad

$ cat /proc/bus/input/devices
N: Name="Microntek              USB Joystick"
H: Handlers=event2 js0
```

4 оси, 12 кнопок, 1 хат. SDL-GUID: `0300be79790000000600000010010000`.

Важно: SDL **не считает** его GameController (нет готового маппинга в базе),
поэтому PPSSPP работает с ним как с обычным джойстиком по своим встроенным
привязкам — и они совпадают с физической раскладкой.

## Раскладка (снята нажатиями)

| Элемент пада | Индекс |
|---|---|
| X (синяя, сверху) | button 0 |
| A (красная, справа) | button 1 |
| B (жёлтая, снизу) | button 2 |
| Y (зелёная, слева) | button 3 |
| L (левый шифт) | button 4 |
| R (правый шифт) | button 5 |
| Select | button 8 |
| Start | button 9 |
| D-pad влево / вправо | axis 0 = −32768 / +32767 |
| D-pad вверх / вниз | axis 1 = −32767 / +32767 |

Соответствие PSP: крест = A, круг = B, квадрат = X, треугольник = Y
(при желании A и B меняются местами в настройках PPSSPP).

## Проверка

1. Подключить пад, запустить PPSSPP.
2. **Settings → Controls → Control Mapping** — в списке устройств должен быть
   `Microntel/Microntek USB Joystick`; кнопки срабатывают при нажатии.
3. В игре: меню листается D-pad'ом, выбор — крестом, назад — кругом.

Если нужно переназначить: там же в **Control Mapping** нажать на действие и
нажать нужную кнопку пада. Для клавиатуры остаётся `scripts/controls.ini`
(стрелки, Enter, Esc, X/Z/A/S).

## Проверено в играх

- **Need for Speed: Carbon — Own the City (US, ULUS10114)** — меню, заезды;
- **Need for Speed: Underground Rivals (USA)** — меню, заезды.

Обе идут на 30 FPS (родной лимит PSP-версий), геймпад не влияет на производительность.

## RetroArch

Тот же пад работает и в RetroArch, но там готового автопрофиля нет — он лежит
в соседнем репозитории:
[`opi-zero3w-retroarch/config/autoconfig/Microntek USB Joystick.cfg`](https://github.com/Haidegger22/opi-zero3w-retroarch/blob/main/config/autoconfig/Microntek%20USB%20Joystick.cfg)
и документация — [`docs/USB-GAMEPAD.md`](https://github.com/Haidegger22/opi-zero3w-retroarch/blob/main/docs/USB-GAMEPAD.md).
