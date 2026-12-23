# Сборка и проверки iugl

## Требования

### Windows

| Компонент | Версия/путь |
| --- | --- |
| Windows | 11 x64, DPI 96 |
| Crystal | 1.22.3, `x86_64-pc-windows-msvc` |
| Free Pascal | 3.2.2, `x86_64-win64` (RTL/FCL, без LCL); `LAZARUS_DIR` или `fpc.exe` в `PATH` |
| OpenGL | 3.3 core (WGL, `opengl32.dll`) |
| Импорт-библиотека | `gendef.exe` + `dlltool.exe` из mingw (`MINGW_DIR`) или MSVC `lib.exe` |
| Сторонние shards | нет |

### Linux

| Компонент | Версия/путь |
| --- | --- |
| Дистрибутив | x86_64 Linux (проверка на Ubuntu 24.04) |
| Crystal | 1.22.3 (только для `src/`, спек и примера) |
| Boehm GC | `libgc-dev` для линковки Crystal-программ (`-lgc`); `install-crystal` его не ставит |
| Free Pascal | 3.2.2 (`fpc`, штатные `freetypeh`, `GL`, `GLExt`, `fpimage`) |
| Окно/OpenGL | SDL2 >= 2.0.10 (`libsdl2-dev`), OpenGL 3.3 core (Mesa/драйвер) |
| Диалоги | GTK3 (`libgtk-3-dev`, `glib-2.0`, `gobject-2.0`) |
| Текст | FreeType (`libfreetype-dev`), Fontconfig (`libfontconfig1-dev`) |
| GUI-проверки | `xvfb-run`, `xdotool`, `libgl1-mesa-dri` (llvmpipe), шрифты (например `fonts-dejavu-core`) |
| Сторонние shards | нет |

## Сборка

Windows:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1
```

`tools\build.ps1` вызывает `tools\build-native.ps1`:

1. FPC собирает `native\nonogl\nonogl.lpr` в `bin\nonogl.dll`.
2. `gendef` + `dlltool` (или `lib.exe`) создают `bin\nonogl.lib`.

Linux:

```bash
bash tools/build.sh
```

`tools/build.sh` собирает `native/nonogl/nonogl.lpr` с `-Tlinux` в
`bin/libnonogl.so` (линковка с SDL2, GTK3, GLib/GObject, FreeType,
Fontconfig). Импорт-библиотека на Linux не нужна. Подробности —
[`linux.md`](linux.md).

## Проверки

Windows:

```powershell
powershell -ExecutionPolicy Bypass -File tools\test.ps1
powershell -ExecutionPolicy Bypass -File tools\test-examples.ps1
```

| Команда | Что проверяет |
| --- | --- |
| `tools\test-crystal.ps1` | Headless Crystal-спеки: реактивная сверка дерева, ключи, `Edit`, `invalidate`, `Scroll`/`Flow`, новые контролы и скины. |
| `tools\test-nonogl-pascal.ps1` | Собирает `pascal/nonogl/tests/smoke.pas`, проверяет доступность OpenGL отдельным probe, кликает по кнопке и проверяет снимок. |
| `tools\test-examples.ps1` | Собирает примеры `examples/crystal/hello.cr`, `examples/crystal/controls.cr`, `examples/crystal/gallery.cr` и `examples/pascal/hello.pas`. |

В CI Windows `test-nonogl-pascal.ps1` запускается с
`-SkipIfGraphicsUnavailable`: если hosted-раннер не даёт окно/OpenGL 3.3,
probe печатает причину и скрипт выводит `SKIP`; ошибки обёртки и smoke после
успешного probe всегда остаются падением. Локально запускайте без флага.

Linux:

```bash
bash tools/test.sh
```

| Команда | Что проверяет |
| --- | --- |
| `tools/test-crystal.sh` | Те же headless-спеки с `NONOGL_HEADLESS=1` (X-сервер не нужен). |
| `tools/test-nonogl-pascal.sh` | Собирает Pascal smoke и кликает по кнопке под Xvfb через `xdotool`; проверяет снимок. |
| `tools/test-linux-input.sh` | Ввод текста в `Edit`, Backspace/стрелки/End/Delete, колесо, resize и close request (Alt+F4) в windowed-режиме. |
| `tools/test-linux-dialogs.sh` | Открывает каждый GTK3-диалог под Xvfb и отменяет его по Esc. |
| `tools/test-examples.sh` | Собирает Crystal- и Pascal-примеры против `bin/libnonogl.so`. |

Без `xvfb-run`/`xdotool` GUI-скрипты печатают `SKIP` и не считаются ошибкой;
CI ставит их обязательно.

## Артефакты

Windows: `bin\nonogl.dll`, `bin\nonogl.lib`; Linux: `bin\libnonogl.so`.
Каталоги `bin\` и `build\` — результаты сборки, в git не коммитятся.

## Использование в соседних репозиториях

В общей рабочей папке рядом лежат `iugl-studio` и `iu-pult`. Их скрипты
ищут библиотеку в `..\iugl` (переопределяется переменной `NONOGL_DIR`):
Crystal-код подключает `iugl\src` через `CRYSTAL_PATH`, линкуется с
`iugl\bin`, а Pascal-проекты используют `iugl\pascal\nonogl`.

## Устранение неполадок

- **Crystal не находит `nonogl.lib`** — соберите библиотеку через
  `tools\build.ps1` и проверьте `CRYSTAL_LIBRARY_PATH`.
- **`fpc.exe` не найден** — задайте `LAZARUS_DIR` или добавьте FPC в `PATH`.
- **`gendef.exe` не найден** — задайте `MINGW_DIR` или добавьте mingw в `PATH`.
- **Linux: `libnonogl.so: cannot open shared object file`** — добавьте
  `iugl/bin` в `LD_LIBRARY_PATH` (или пропишите rpath у потребителя).
- **Linux: нет текста в окне** — установите шрифты и Fontconfig
  (`fonts-dejavu-core` достаточно для латиницы/кириллицы).
- **Linux: GTK-диалоги возвращают пустую строку** — проверьте `ngl_last_error`:
  нужен запущенный X11/Wayland-дисплей и установленная GTK3.
