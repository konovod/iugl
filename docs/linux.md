# Linux-бэкенд

На Linux `iugl` собирается в `bin/libiugl.so` с тем же C ABI (`include/iugl.h`)
и тем же списком экспортов `ngl_*`, что и Windows-версия.

## Зависимости

| Компонент | Назначение |
| --- | --- |
| Free Pascal 3.2.2 (x86_64-linux) | сборка `native/iugl/iugl.lpr`; нужны штатные `freetypeh`, `GL`, `GLExt`, `fpimage` |
| SDL2 >= 2.0.10 (`libsdl2-dev` / `libSDL2-2.0.so.0`) | окно, OpenGL-контекст 3.3 core, ввод, курсоры |
| GTK3 (`libgtk-3-dev`, `libglib-2.0`, `libgobject-2.0`) | системные диалоги выбора файлов и каталогов |
| FreeType (`libfreetype-dev`) | растеризация глифов в атлас |
| Fontconfig (`libfontconfig1-dev`) | подбор шрифта по семейству и начертанию |
| OpenGL 3.3 core (Mesa/драйвер) | отрисовка; SDL загружает GL через GLX или EGL |
| Crystal 1.22.3 | спеки и пример на Crystal (для сборки библиотеки не нужен) |
| Boehm GC (`libgc-dev`) | линковка Crystal-программ (`-lgc`); нужен для спек и примеров, но не для `libiugl.so`. `install-crystal` его не ставит |

`tools/build.sh` линкует `libiugl.so` с `SDL2`, `gtk-3`, `glib-2.0`,
`gobject-2.0`, `freetype`, `fontconfig`. Сторонних Crystal-shards нет.

## Сборка и проверки

```bash
bash tools/build.sh          # bin/libiugl.so
bash tools/test.sh           # сборка + все проверки
bash tools/test-crystal.sh   # headless Crystal-спеки (без X-сервера)
bash tools/test-iugl-pascal.sh
bash tools/test-linux-input.sh
bash tools/test-linux-dialogs.sh
bash tools/test-examples.sh
```

Для GUI-проверок нужны `xvfb-run`, `xdotool`, `libgl1-mesa-dri` (программный
Mesa/llvmpipe). Без `xvfb-run`/`xdotool` соответствующие скрипты печатают `SKIP`.
Диалоги проверяются через `xdotool` (фокус по размеру окна и Esc).

Crystal-код по-прежнему пишет `@[Link("iugl")]`; на Linux линкер ищет
`libiugl.so`. При сборке потребителя:

```bash
export CRYSTAL_PATH="/path/to/iugl/src:$CRYSTAL_PATH"
export CRYSTAL_LIBRARY_PATH="/path/to/iugl/bin${CRYSTAL_LIBRARY_PATH:+:$CRYSTAL_LIBRARY_PATH}"
export LD_LIBRARY_PATH="/path/to/iugl/bin${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" # запуск
```

Pascal-модули `iugl_api.pas`/`iugl_ui.pas` подключаются как обычно;
на Linux `iugl_api` использует внешнее имя `iugl`, поэтому FPC нужен
`-Fl/path/to/iugl/bin` при линковке, а при запуске — `LD_LIBRARY_PATH` с
`libiugl.so`. `iugl_ui.pas` не зависит от модуля `Windows`.

## Устройство бэкенда

- `uPlatformSDL.pas` — окно SDL2, GL-контекст 3.3 core, очередь ввода,
  системный буфер обмена (`SDL_SetClipboardText`/`SDL_GetClipboardText` с
  освобождением результата `SDL_free`) и преобразование `SDL_Event` в
  `TInputEvent`. SDL владеет видео-подсистемой и событийной очередью
  процесса; библиотека вызывает `SDL_Init(SDL_INIT_VIDEO)` и при завершении
  `SDL_QuitSubSystem`, не вызывая `SDL_Quit`.
- `uGL.pas` на Linux загружает все нужные точки входа OpenGL через
  `SDL_GL_GetProcAddress` (подходит и для GLX, и для EGL/Wayland), а не через
  GLX-загрузчик FPC. На Windows остаётся прежний путь WGL/`GLExt`.
- `uFontLinux.pas` — атлас глифов 2048×2048 через FreeType; шрифт ищется
  Fontconfig по запрошенному семейству и весу. Для отсутствующих глифов
  используется fallback-цепочка (`DejaVu Sans`, `Liberation Sans`,
  `Noto Sans`, `FreeSans`, `Arial`, `sans-serif`).
- `uDialogsGTK.pas` — `GtkFileChooserDialog` для `ngl_pick_folder`,
  `ngl_pick_project`, `ngl_pick_png`.
- Win32/WGL, GDI и `IFileOpenDialog` остаются в Windows-модулях
  (`uPlatform.pas`, `uFont.pas`, `uDialogsWin.pas`); выбор идёт через
  `{$IFDEF MSWINDOWS}` в `ngl_core.pas` и `uTexture.pas`.

## Ввод

- Левые/правые кнопки мыши, движение, захват указателя на время удержания,
  колесо (`±120`; горизонтальное колесо превращается в wheel + Shift).
- `KEYDOWN` преобразуется в логические коды, которые ожидает ядро:
  `Backspace`, `Tab`, `Enter`, `Esc`, `Delete`, стрелки, `Home`, `End`,
  латинские буквы и цифры; модификаторы Shift/Ctrl/Alt.
- Текст приходит через `SDL_TEXTINPUT` (учитывает раскладку и commit от IME)
  и ставится в очередь как `evChar` для BMP-символов. Не-BMP символы
  игнорируются, composition/preedit не реализованы. `SDL_TEXTINPUT` при
  зажатых Ctrl/Alt отбрасывается, чтобы `Ctrl+A/C/X/V` не вводили буквы.
- `Edit`: выделение мышью/перетаскиванием, Shift-навигация и
  `Ctrl+A/C/X/V` работают через тот же ABI; буфер обмена — SDL (X11/Wayland).
  В headless-спеках используется процесс-локальный буфер.
- `Alt+F4` и закрытие окна: в windowed-режиме приходит `CLOSE_REQUEST`,
  в полноэкранном — завершение приложения.

## Режимы окна

- Windowed (`ngl_app_init_windowed`): обычное изменяемое окно с минимальным
  размером; resize обновляет `ClientW/ClientH` и порождает `RESIZE`.
- Полноэкранный (`ngl_app_init`): если текущий режим дисплея совпадает с
  `W×H`, используется `SDL_WINDOW_FULLSCREEN_DESKTOP`; иначе создаётся
  безрамочное окно `W×H` по центру с `ALWAYS_ON_TOP` (как фиксированный
  `1920×1080` на Windows). На Wayland позиционирование и always-on-top —
  best-effort со стороны композитора.
- HiDPI принудительно отключён (`SDL_VIDEO_HIGHDPI_DISABLED=1`): координаты
  окна, ввода и кадрового буфера остаются 1:1, как в модели 96 DPI.

## Диалоги

GTK3 инициализируется лениво при первом вызове `ngl_pick_*` в GUI-потоке
(без `gtk_main`). Диалог модальный, `keep-above`, центрируется; на X11/Wayland
это самостоятельное top-level окно (transient parent не выставляется).
Выбранный путь конвертируется в UTF-8; результат живёт в статическом буфере
до следующего вызова, как на Windows. При отмене возвращается пустая строка.
Если GTK не смог инициализироваться (нет дисплея), возвращается пустая строка,
а `ngl_last_error` содержит причину.

## Отличия и ограничения

- Текст на Linux рендерится серым AA FreeType; ClearType и `ngl_set_font_mode`
  на него не влияют. Метрики и вид текста отличаются от Windows, поэтому
  снимки между ОС не сравниваются побайтно.
- Поддержка Linux — x86_64; нативный Wayland-бэкенд без SDL не делался.
  На X11/XWayland и Wayland используется один и тот же SDL2-путь.
- `Edit`: нет IME-редактирования, горизонтальной прокрутки/автоследования
  каретки, undo/redo и не-BMP символов; буфер обмена и выделение реализованы.
- Одно окно на процесс, API не потокобезопасен, адаптивного DPI нет.
- Диалоги требуют установленной GTK3 и запущенного дисплея (X11/Wayland).
- Остальные ограничения ядра общие с Windows (см.
  [`architecture.md`](architecture.md)).
