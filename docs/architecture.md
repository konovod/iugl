# Архитектура iugl

`iugl` — замена прежних LCL- и Qt-ядер библиотеки.
Приложение на Crystal описывает дерево лёгких компонентов (`panel`, `label`,
`picture`, `shape`, `edit`) свойствами и обработчиками, а нативная библиотека
отвечает за окно, отрисовку, ввод и очередь событий. В отличие от LCL здесь
нет отдельного окна на каждый компонент: одно окно, один OpenGL-контекст и
один батчер.

Нативный код написан на **Free Pascal 3.2.2** (`{$mode delphi}`) и собран с
C ABI: `iugl.dll` на Windows и `libiugl.so` на Linux. Windows-бэкенд
использует штатные модули `Windows`, `GL`, `GLExt`, `fpimage`, `fpreadpng`,
`fpwritepng` (Win32/WGL + GDI). Linux-бэкенд использует SDL2 (окно, GL 3.3
core, ввод), GTK3 (диалоги) и FreeType + Fontconfig (текст). Без LCL,
Lazarus-пакетов, Qt и MSVC; Crystal-shards не нужны.

## Раскладка кода

```text
native/iugl/            Free Pascal: iugl.dll, C ABI
  iugl.lpr              экспорт ngl_* (список exports)
  include/iugl.h        заголовок ABI
  src/ngl_core.pas        дерево узлов, hit-test, события, Edit, отрисовка, ABI
  src/uPlatform.pas       [Windows] Win32-окно, WGL 3.3, очередь сырого ввода
  src/uPlatformSDL.pas    [Linux] SDL2-окно, GL 3.3, ввод, курсоры
  src/uSDL2.pas           [Linux] минимальные биндинги SDL2
  src/uGL.pas             загрузка GL-функций (WGL/GLExt или SDL_GL_GetProcAddress)
  src/uRender.pas         GL-батчер: solid / RGBA / маска / LCD-текст, один шейдер, VBO
  src/uTexture.pas        загрузка PNG-текстур
  src/uFont.pas           [Windows] атлас глифов GDI (ClearType / серый AA)
  src/uFontLinux.pas      [Linux] атлас глифов FreeType + Fontconfig
  src/uDialogsWin.pas     [Windows] IFileOpenDialog (OLE)
  src/uDialogsGTK.pas     [Linux] GtkFileChooserDialog
  src/uTheme.pas          константы оформления
src/iugl.cr             Crystal-точка входа: require всех частей
src/iugl/               Crystal-биндинги и DSL
  iugl.cr               точка входа модуля
  ffi.cr                  C ABI, публичный фасад IUGL и типы событий
  base.cr                 GUI::Component, GUI::Form, GUI.run, диспетчер событий
  declarative.cr          декларативные области: повтор DSL, ключи, сверка, invalidate
  elements.cr             GUI::Panel/Scroll/Flow/Button/CheckBox/ListBox/Tree/Slider/ProgressBar, load_images
  skins.cr                GUI::Skinnable и таблицы частей PNG-скинов
  custom.cr               ImageButton, indirect_gui_property
  fragment.cr             GUI::Fragment
  generate.cr             генерация RES::* по PNG в resources/
  helpers.cr              мелкие хелперы DSL
pascal/iugl/            Pascal-обёртка над iugl.dll
examples/                 минимальные примеры на Crystal и Pascal
spec/                     headless-спеки Crystal-рантайма
```

## Нативное ядро

- **Одно окно**: на Windows — Win32 (`WS_POPUP`, DPI-aware) + WGL-контекст
  OpenGL 3.3 core; на Linux — SDL2-окно + GL 3.3 core (GLX или EGL) и
  `SDL_GL_SetSwapInterval(1)`. На экране 1920×1080 — безрамочный полный экран
  поверх панели задач; на другом размере — фиксированное окно 1920×1080 по
  центру. `Alt+F4` закрывает приложение (в windowed-режиме — `CLOSE_REQUEST`).
- **Retained-дерево узлов**: `Panel`, `Scroll`, `Flow`, `Label`, `Button`,
  `CheckBox`, `ListBox`, `Tree`, `ComboBox`, `Slider`, `ProgressBar`, `Memo`, `Pages`,
  `Page`, `Picture`, `Shape` (ellipse, rect, round-rect, tria-up, diamond,
  line, bracket, arc, custom; угол поворота и точки кастомного контура),
  `Edit`. Свойства:
  координаты, видимость, `enabled`, родитель, z-порядок (порядок создания),
  `clipChildren`, `clickThrough`, цвета `0xRRGGBBAA`, рамка, прозрачность,
  шрифт, выравнивание, перо/кисть, картинка, маска пароля, фокус, скины-части.
  Узлы — `uint64_t` handle; после `ngl_destroy` узел невалиден.
- **Прокрутка и раскладка**: прокручивается только `Scroll` (`Panel` и `Flow`
  — никогда). `Flow` автоматически раскладывает видимых детей по
  горизонтали/вертикали с `autowrap` и вычисляет свой размер по содержимому;
  `autowrap` использует явно заданную ось как ограничение переноса. Чтобы
  прокручивать поток, его помещают внутрь `Scroll`. В обычных контейнерах
  (`Window`, `Panel`, `Page`) дети с `align` (`Top`/`Bottom`/`Left`/`Right`/
  `Client`/`Center`) раскладываются по краям и в оставшейся области; `Flow`,
  `Scroll` и `Pages` размещают детей самостоятельно. `EnsureLayouts`
  пересчитывает раскладку перед вводом, отрисовкой и hit-test. `ListBox` сам
  прокручивает строки колесом.
- **Отрисовка** — полная перерисовка видимого дерева каждый кадр одним
  GL-батчером (solid / RGBA-текстура / маска / LCD-текст, один шейдер,
  динамический VBO). Клип детей — `glScissor`. Настоящая альфа-смесь,
  поэтому затемнение авторизации (60 %) и оверлей `F3` (0.69)
  полупрозрачны. Благодаря батчеру 200 плиток стоят ~0.3 мс процессора в
  кадре; dirty-region-логика не нужна.
- **Текст** — атлас глифов 2048×2048 RGBA8. На Windows глифы растеризует GDI
  (`TextOutW` в DIB): по умолчанию ClearType (попиксельное смешивание),
  `ngl_set_font_mode(1)` / `--font=gray` — серый AA. На Linux — FreeType
  (серый AA) с подбором шрифта и fallback-цепочкой через Fontconfig;
  ClearType-режим недоступен. Кэш шрифтов, ширин и глифов общий по смыслу;
  кириллица, `Segoe UI`/системный sans, `Consolas`/mono, жирный. Текст
  однострочный, привязан к целым пикселям; кернинг не применяется. Метрики
  и вид текста на разных ОС не совпадают побайтно.
- **Картинки** — PNG декодируются `fcl-image` один раз в `ngl_load_images`
  (файлы `*.png` из каталога сортируются по имени), загружаются как
  GL-текстуры; рисуются 1:1 без сглаживания или с растяжением.
- **Ввод.** На Windows `WndProc` только наполняет очередь; на Linux
  `SDL_PollEvent` преобразует `SDL_Event` в ту же очередь (`SDL_TEXTINPUT` →
  `evChar`, BMP). Ядро делает hit-test по дереву (z-порядок, clip, `visible`,
  `enabled`, `clickThrough`), захватывает указатель при drag, шлёт
  `MouseBorder` по пути узлов, `Click` — только при отпускании на том же узле
  без смещения > 4 px. `CheckBox` переключается по клику, `ListBox` выбирает
  строку нажатием и прокручивает список колесом, `Tree` раскрывает узлы по
  стрелке, выбирает строки и прокручивается колесом; `Slider` перетягивается
  указателем; их `Change`, а также `Toggle` дерева несут значение в полях
  события.
  `Memo` показывает многострочный текст с переносом и необязательной прокруткой.
  `ComboBox` открывает overlay-список поверх дерева, `Pages` показывает
  выбранную страницу под полосой вкладок; оба управляются мышью.
  `Edit` — собственный: фокус, каретка, маска `•`
  (U+2022), Backspace/Delete/стрелки/Home/End, Ctrl+A, ввод цифр/латиницы/
  кириллицы, длина до 120 байт, событие `Change`. `Enter`/`Esc` дополнительно
  приходят окну. Колесо мыши прокручивает ближайший `Scroll` (или список
  `ListBox`) и иначе всплывает к внешнему контейнеру; общий обход
  дерева применяет смещение, обрезку, ползунок, дорожку и событие прокрутки
  (см. [`scroll.md`](scroll.md)); альфа-смешивание, клип и вложенные
  контейнеры работают через тот же обход дерева.
- **Диалоги** — Windows `IFileOpenDialog` (OLE) или GTK3
  `GtkFileChooserDialog`; оба возвращают UTF-8-путь в статическом буфере.
- **Снимки** — `ngl_capture_png` перерисовывает дерево в back buffer, читает
  кадр `glReadPixels` и пишет PNG 1920×1080. Не зависит от DWM,
  PrintWindow и фокуса.

## Crystal-слой и DSL

`src/iugl` — высокоуровневый слой iugl: экран описывается
вложенными вызовами `panel`, `label`, `picture`, `rect`, `edit` и т.п.
внутри `GUI::Form#gui` или `GUI::Fragment`. `GUI::Component` хранит ссылку
на handle, свойства с флагами изменений (`gui_property`) и обработчики
событий (`gui_event`).

Реактивная модель:

- проход по дереву запускается не на каждое событие, а по явному
  `invalidate` декларативной области (`Component#on_render`) или глобальному
  `GUI.redraw`; один проход на кадр. Та же DSL-процедура переиспользует
  существующие компоненты, пересоздаёт только отсутствующие и удаляет
  исчезнувшие; ключи сохраняют узлы при вставке и перестановке
  ([`reactive-model.md`](reactive-model.md));
- аргументы вызова DSL неизменны, динамические свойства задаются сеттерами;
  сеттер сам ставит компонент в очередь, и рантайм применяет изменения к native
  один раз в кадре — ручной `update_properties` не обязателен;
- события приходят из нативной очереди (`ngl_poll_event`) и диспетчеризуются
  по handle через `GUI::BY_HANDLE`;
- добавлены wheel-события, `ChangeEvent` с безопасной копией текста,
  `click_through`, `bring_to_front`, `reparent_to`, работа с цветом/альфой.

## Кадровый цикл

`GUI.run(mainform) { |dt| ... }`:

1. `ngl_app_init` — скрытое окно, GL-контекст, шейдер, атлас шрифтов.
2. `ngl_load_images` — загрузка PNG-текстур из `resources/`.
3. Построение дерева форм (`Build`), `ngl_show_window`.
4. Каждый кадр:
   - `tick.call(dt)` — симуляция/логика приложения (dt ограничен 0.1 с);
   - `GUI.apply_updates` — сброс грязных свойств и один проход по
     инвалидированным декларативным областям;
   - `ngl_process` — насос сообщений, ввод, отрисовка дерева, swap;
   - `dispatch_events` — разбор `ngl_poll_event` и вызов обработчиков;
   - досыпание до бюджета 1/60 с, если кадр ещё не занял время.

## Текущие ограничения

- Одно окно на процесс; многомонийность и многоконность не реализованы.
- Нет layout-менеджеров, кроме `Flow`; у остальных контролов координаты
  абсолютные, как в iugl.
- Полная перерисовка кадра (без dirty regions): на 200 плитках дёшево за
  счёт батчера, на паузе CPU всё равно нагружается отрисовкой.
- Текст без кернинга и переноса; `Edit` без IME, выделения мышью и
  Ctrl+C/V; маска — один символ `•`.
- API не потокобезопасен: все вызовы — из GUI-потока.
- DPI-масштабирование не адаптивное: макет фиксирован 1920×1080 (DPI 96).
- Платформы — Windows (Win32 + WGL + GDI) и Linux x86_64 (SDL2 + OpenGL +
  GTK3 + FreeType/Fontconfig); нативный Wayland-бэкенд без SDL не делался.
  Подробности Linux — [`linux.md`](linux.md).
- Реализованы `Button`, `CheckBox`, `ListBox`, `Tree`, `Flow`, `Slider`,
  `ProgressBar`, `Scroll`, `Memo`, `ComboBox`, `Pages`; `GLPanel` и
  произвольная отрисовка сырыми GL-вызовами отсутствуют. `Memo` работает
  только на чтение, `ComboBox`/`Pages` не имеют клавиатурной навигации.

## Возможные направления улучшений

Фиксируются здесь как кандидаты, а не как обязательства этапа:

- безопасный `Canvas` с примитивами вместо `GLPanel` и сырых GL-вызовов;
- качество текста (кернинг, перенос строк, IME/буфер обмена в `Edit`);
- оптимизация отрисовки (dirty regions/частичная перерисовка);
- переносимость (другие ОС/бэкенды окна) и адаптивный DPI.
