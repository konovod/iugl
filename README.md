# iugl

Декларативная GUI-библиотека на чистом OpenGL 3.3 core: нативное ядро
`nonogl` на Free Pascal (Windows DLL и Linux `.so`) и высокоуровневые обёртки
для Crystal и Pascal. Работает без LCL, Lazarus-пакетов, Qt и других
GUI-фреймворков.

Лицензия: GPL-3.0-or-later (см. `LICENSE`).

## Состав

| Путь | Что это |
| --- | --- |
| `native/nonogl/` | Нативное ядро: Win32 + WGL (Windows) и SDL2 + OpenGL + GTK3 (Linux), дерево узлов, hit-test, события, GL-батчер, текст GDI/FreeType, PNG-текстуры, `Edit`, снимок кадра. C ABI в `include/nonogl.h`. |
| `src/nonogl/` | Crystal-биндинг `NONOGL` и декларативный DSL `GUI::*` (`Form`, `Fragment`, `Panel`, `Scroll`, `Flow`, `Label`, `Button`, `CheckBox`, `ListBox`, `ComboBox`, `Slider`, `ProgressBar`, `Memo`, `Pages`, `Picture`, `Edit`, фигуры, события, PNG-скины). Точка входа — `src/nonogl.cr`. |
| `pascal/nonogl/` | Pascal-обёртка `nonogl_api.pas` + `nonogl_ui.pas` поверх `nonogl` без LCL. |
| `examples/` | Минимальные примеры на Crystal и Pascal. |
| `spec/` | Headless-спеки Crystal-рантайма. |
| `docs/` | Архитектура, C ABI, реактивная модель, скролл, Pascal-обёртка, сборка. |
| `tools/` | Сборка, тесты и smoke-проверки. |

## Сборка

Windows: Windows 11 x64, Crystal 1.22.3, Free Pascal 3.2.2 (x86_64-win64),
`gendef.exe` и `dlltool.exe` из mingw (или MSVC `lib.exe`) в `PATH`.
Пути к тулчейну можно задать через `LAZARUS_DIR`/`MINGW_DIR`:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1
powershell -ExecutionPolicy Bypass -File tools\test.ps1
powershell -ExecutionPolicy Bypass -File tools\test-examples.ps1
```

`tools\build.ps1` собирает `bin\nonogl.dll` и `bin\nonogl.lib`.

Linux x86_64: FPC 3.2.2, SDL2 (>= 2.0.10), GTK3, FreeType, Fontconfig.
Для Crystal-спек и примеров нужны Crystal 1.22.3 и `libgc-dev` (Boehm GC,
линковка `-lgc`). Для GUI-проверок — `xvfb-run`, `xdotool` и программный Mesa:

```bash
bash tools/build.sh
bash tools/test.sh
```

`tools/build.sh` собирает `bin/libnonogl.so`; подробности и зависимости —
в [`docs/linux.md`](docs/linux.md).

## Использование из Crystal

В проекте-потребителе добавьте `iugl\src` в `CRYSTAL_PATH`, а `iugl\bin` в
`CRYSTAL_LIBRARY_PATH` (на Windows также `PATH` для `nonogl.dll`, на Linux —
`LD_LIBRARY_PATH` для `libnonogl.so`), затем:

```crystal
require "nonogl"

class HelloForm < GUI::Form
  def gui
    # ...
  end
end

GUI.run(HelloForm.new(text: "hello", width: 640, height: 480))
```

По умолчанию `x` и `y` равны `0`. `Label` измеряется по тексту с системным размером обёртки
16 px и пересчитывает ширину/высоту при изменении `text` и шрифта; `Panel` и контейнеры при
создании получают размер родителя. Явные `width`/`height` (включая `0`) фиксируют ось и
отключают для неё умолчание. `font_height` остаётся совместимым alias для `font_size`.
Прокрутка есть у `Scroll`, `Memo` и `ListBox`; `Panel` не прокручивается, а `Flow` меняет
размер по содержимому и для прокрутки помещается внутрь `Scroll`. Новые контролы
и кастомизация вида PNG-ассетами описаны в [`docs/controls.md`](docs/controls.md).

## Использование из Pascal

Добавьте `iugl\pascal\nonogl` в путь поиска модулей FPC (`-Fu`), положите
`nonogl.dll` рядом с `.exe` (на Linux — `libnonogl.so` в `LD_LIBRARY_PATH` или
`-Fl iugl/bin`) и подключайте `nonogl_ui`:

```pascal
uses SysUtils, nonogl_ui;
```

## Документация

- [`docs/architecture.md`](docs/architecture.md) — устройство ядра и Crystal-слоя.
- [`docs/native-api.md`](docs/native-api.md) — C ABI и экспорты.
- [`docs/reactive-model.md`](docs/reactive-model.md) — декларативный `on_render`, ключи, `invalidate`.
- [`docs/controls.md`](docs/controls.md) - `Button`, `CheckBox`, `ListBox`, `ComboBox`, `Memo`, `Pages`, `Flow`, `Slider`, `ProgressBar` и PNG-скины.
- [`docs/scroll.md`](docs/scroll.md) — прокрутка `Scroll` и размещение `Flow` внутри неё.
- [`docs/pascal-wrapper.md`](docs/pascal-wrapper.md) — Pascal-обёртка.
- [`docs/build.md`](docs/build.md) — сборка и проверки.
- [`docs/linux.md`](docs/linux.md) — Linux-бэкенд: зависимости, SDL2/GTK3/FreeType и ограничения.
