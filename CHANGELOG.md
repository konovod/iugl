## 2026-12-30

### Задача 017: выделение и буфер обмена в `Edit`

- Native: в `TNode` добавлены `SelAnchor` и `EditDragNode`; мышь ставит
  каретку в ближайший промежуток, перетаскивание и `Shift+клик` выделяют
  текст, клавиатура поддерживает Shift+стрелки/Home/End, `Ctrl+A/C/X/V`,
  Backspace/Delete с заменой выделения. Все правки идут через
  `EditReplaceRange` с лимитом 120 байт UTF-8, санитизацией вставки и
  одиночным `Change` только при реальном изменении текста.
- Отрисовка `Edit` использует `font_name`, рисует полупрозрачную подложку
  выделения до текста с общим клипом и каретку на активном конце.
- ABI: `ngl_edit_get_cursor`, `ngl_edit_set_cursor`, `ngl_edit_get_sel_start`,
  `ngl_edit_get_sel_end`, `ngl_edit_set_selection`, `ngl_edit_select_all`,
  `ngl_edit_copy`, `ngl_edit_cut`, `ngl_edit_paste`,
  `ngl_clipboard_set_text`, `ngl_clipboard_get_text` (системный буфер на
  Windows/SDL, процесс-локальный в headless).
- Crystal: `GUI::Edit#cursor`, `selection_start/end`, `select`, `select_all`,
  `selected_text`, `copy/cut/paste`, а также `IUGL.clipboard_set_text/get_text`.
- Pascal: `TNgEdit.CursorPos`, `SelStart/SelEnd/SelLength`, `SelectedText`,
  `SetSelection`, `SelectAll`, `CopyToClipboard/CutToClipboard/PasteFromClipboard`.
- Документация и тесты: новый `spec/edit_spec.cr`, обновлены
  `docs/native-api.md`, `docs/controls.md`, `docs/pascal-wrapper.md`,
  `docs/architecture.md`, `docs/linux.md`, `docs/reactive-model.md`,
  Pascal smoke и Linux input smoke.

### Фигуры: угол поворота и новые виды

- Native/Crystal/Pascal: у фигур появилось свойство `angle` (градусы,
  нормализация в `[0,360)`, поворот нормализованного контура вокруг центра до
  масштабирования в `W×H`); добавлены виды `line`, `bracket`, `arc`, `custom`
  (замкнутый многоугольник по точкам `0..1`, триангуляция ухами с кэшем).
  Прежние числовые константы и треугольные псевдонимы сохранены.
- ABI: `ngl_set_shape_angle`/`ngl_get_shape_angle`,
  `ngl_set_shape_points`/`ngl_get_shape_point_count`, `ngl_get_shape`;
  `NGL_SHAPE_LINE/BRACKET/ARC/CUSTOM = 8..11`.
- Crystal DSL: `ShapeProperties` с `angle`, классы `Line`, `Bracket`, `Arc`,
  `Custom#set_points`/`clear_points`; `Customizable` расширен.
- Pascal: `TNgShape.Angle`, `SetPoints`/`ClearPoints`, новые строки видов.
- Редактор `iugl-studio`: новый список видов, инспектор `angle`/`points`,
  предпросмотр и кодогенерация (`Angle := ...` при ненулевом угле,
  `SetPoints([...])` для `custom`), обновлены документация и спеки.
- Документация и тесты: `docs/controls.md`, `docs/native-api.md`,
  `docs/pascal-wrapper.md`, `docs/architecture.md`, `spec/shape_spec.cr`,
  Pascal smoke, спеки `iugl-studio`.

## 2026-12-29

### Скрываемая полоса вкладок Pages

- Native: `Pages` получил `TabsVisible` (по умолчанию `true`) и ABI
  `ngl_set_tabs_visible`/`ngl_get_tabs_visible`; при скрытой полосе она не
  рисуется и не участвует в hit-test, а страница занимает всю площадь.
- Crystal: `GUI::Pages#tabs_visible` (активное свойство); переключение не меняет
  `index` и не создаёт событий.
- Pascal: `TNgPages.TabsVisible`; значение сохраняется до создания handle и
  применяется к уже существующему handle.
- Документация и тесты: `docs/controls.md`, `docs/native-api.md`,
  `docs/pascal-wrapper.md`, `spec/controls_spec.cr`, Pascal smoke.

## 2026-12-23

### Компонент Tree

- Native и Crystal DSL: иерархический `Tree` с раскрытием/сворачиванием,
  стабильными `node_id`, выбором, встроенной прокруткой и PNG-скинами строк;
  `Change` несёт id выбранного узла, новое событие `Toggle` — id и состояние.
- ABI: `ngl_create_tree`, `ngl_tree_add_node`, `ngl_tree_remove_node`,
  `ngl_tree_clear`, `ngl_tree_set_node_text`, `ngl_tree_set_expanded`,
  `ngl_tree_get_expanded`; `ngl_set_index`/`ngl_get_index` работают с id узла.
- Pascal-обёртка: `TNgTree` с `AddNode`/`RemoveNode`/`ClearNodes`,
  `SelectedNode`, `OnChange` и `OnToggle`.
- Добавлены `spec/controls_spec.cr`-проверки дерева, пример в `controls.cr`,
  Pascal smoke и документация.

### Переименование в IUGL

- Библиотека, каталоги исходников, заголовок, модули Crystal/Pascal, скрипты и
  артефакты переименованы в `iugl`/`IUGL`: `iugl.dll`, `iugl.lib`,
  `libiugl.so`, `require "iugl"`, модуль `IUGL`, `iugl_api`/`iugl_ui`.
- C ABI не изменился: экспортируются те же функции `ngl_*`; сохранены
  Pascal-классы `TNg*` и Crystal DSL `GUI::*`.
- Переменные окружения: `IUGL_HEADLESS`, `IUGL_DIR`.

### Memo, ComboBox и Pages

- Native и Crystal DSL: `Memo` (многострочный текст, перенос, необязательная
  прокрутка, без редактирования), `ComboBox` (выпадающий список поверх дерева)
  и `Pages`/`Page` (вкладки и выбранная страница).
- ABI: `ngl_create_memo`, `ngl_create_combobox`, `ngl_create_pages`,
  `ngl_pages_add_page`; scroll-геттеры и `ngl_set_scroll_pos` поддержаны для
  `Memo`.
- Pascal-обёртка: `TNgMemo`, `TNgComboBox`, `TNgPages`, `TNgPage`.

### Pascal OOP-обёртка новых контролов, `Pressed` и прокрутка только в `Scroll`

- Pascal: добавлены `TNgCheckBox`, `TNgListBox`, `TNgSlider`,
  `TNgProgressBar`, `TNgFlow`, `TNgScroll`; `TNgButton` переведён на нативный
  `Button`, сохранены `Caption`, ассеты и `Pressed`. Добавлены общие PNG-скины
  и события `OnChange`/`OnScroll` со значениями.
- Native ABI: `ngl_set_button_pressed`/`ngl_get_button_pressed` для
  программного pressed-состояния; `Button.pressed` в Crystal.
- Прокрутка теперь только у `Scroll`: `Flow` больше не scroll-узел, сам
  вычисляет размер по содержимому, а для прокрутки помещается в `Scroll`.
  `autowrap` использует явно заданную ось как ограничение переноса.
- Обновлены Crystal-спеки, Pascal smoke, пример и документация.

### Linux CI: зависимость Crystal от Boehm GC

- В Linux-job CI добавлен `libgc-dev`: `install-crystal` не устанавливает
  библиотеку разработки Boehm GC, без которой линковка Crystal-программ
  падает с `cannot find -lgc`.
- Зависимость описана в `docs/linux.md`, `docs/build.md` и `README.md`.

### Контролы Button/CheckBox/ListBox/Flow/Slider/ProgressBar, Scroll и PNG-скины

- Native-ядро: новые узлы `nkButton`, `nkCheckBox`, `nkListBox`, `nkFlow`,
  `nkSlider`, `nkProgressBar`, `nkScroll`; создание через
  `ngl_create_button`/`checkbox`/`listbox`/`flow`/`slider`/`progressbar`/`scroll`.
- `Flow` раскладывает детей (горизонтально/вертикально, `autowrap`,
  `scrollable`); `ListBox` хранит строки (`ngl_set_all_lines`/`set_line`),
  выбирает строку и прокручивается колесом; `Slider` и `ProgressBar` работают
  со значением `0..100`; `CheckBox` переключается и шлёт `Change`.
- Прокрутка теперь только у `Scroll` и `Flow`; `Panel` всегда без прокрутки.
  `GUI::Scroll` наследует `Panel` и несёт свойства прокрутки; старые имена
  `vert_scroll`/`horiz_scroll` — алиасы.
- PNG-скины: `ngl_set_part_image`/`ngl_get_part_image` (9-slice, состояния,
  цепочки отката) и Crystal-методы `set_skin_image`/`clear_skin_image`/
  `skin_image_id` у `Button`, `CheckBox`, `ListBox`, `Flow`, `Slider`,
  `ProgressBar`.
- Crystal: `ChangeEvent#value` теперь берётся из поля `button` native-события
  (индекс `ListBox`, 0/1 `CheckBox`, значение `Slider`).
- Документация: новый [`docs/controls.md`](docs/controls.md), обновлены
  `scroll.md`, `native-api.md`, `architecture.md`, `pascal-wrapper.md`,
  `build.md`; добавлены `spec/controls_spec.cr` и пример
  `examples/crystal/controls.cr`.

### Pascal smoke: диагностика и явный SKIP без OpenGL в CI

- Добавлен `NgLastError` для чтения последней ошибки native-ядра из
  Pascal-обёртки.
- `smoke.pas --probe` отдельно проверяет доступность окна и OpenGL 3.3;
  Windows-скрипт печатает причину сбоя и поддерживает явный
  `-SkipIfGraphicsUnavailable` для CI, не пропуская ошибки самого smoke.
- CI Windows передаёт этот флаг; локальные запуски без OpenGL по-прежнему
  падают с диагностикой.

### Linux: SDL2 + OpenGL, GTK3-диалоги, FreeType/Fontconfig

- Нативное ядро собирается на Linux в `bin/libiugl.so` с прежним C ABI:
  SDL2-окно и OpenGL 3.3 core, загрузка GL через `SDL_GL_GetProcAddress`,
  ввод/курсоры/резка окна и close request в windowed-режиме.
- Текст на Linux растеризуется FreeType с подбором шрифта и fallback через
  Fontconfig; системные диалоги — `GtkFileChooserDialog`.
- Pascal-обёртка не зависит от `Windows` и выбирает имя библиотеки по ОС;
  добавлены Linux-скрипты сборки/проверок, Xvfb smoke-тесты ввода и диалогов,
  Linux-job в CI и документация [`docs/linux.md`](docs/linux.md).

### Crystal: разумные умолчания размеров и шрифта

- `Label` по умолчанию измеряет ширину по тексту, высоту по размеру шрифта и
  пересчитывается при изменении `text`/шрифта, пока размер не задан явно.
- `Panel` и контейнеры при создании получают размер родителя; остальные
  контролы — ненулевые размеры по умолчанию.
- `font_size` стал каноническим свойством с дефолтом 16 px, `font_height`
  работает как совместимый alias.
- `examples/crystal/hello.cr` сокращён до декларативного описания без ручных
  размеров и ключей; добавлены `spec/defaults_spec.cr`.

## 2026-12-23

# тесты на CI падают -

тесты на CI падают -
```
FFFFF.FF

Failures:

  1) declarative reconciliation reuses nodes, ignores immutable call arguments and applies setters
     Failure/Error: IUGL.get_x(panel1.handle).should eq(7) # changed constructor arg is ignored

       Expected: 7
            got: 0

Error:      # spec\reactive_spec.cr:62

  2) declarative reconciliation keeps Edit text that is not reassigned by a setter
     Failure/Error: native_text(edit).should eq("initial")

       Expected: "initial"
            got: ""

Error:      # spec\reactive_spec.cr:81

  3) declarative reconciliation reorders keyed children without recreating them
     Failure/Error: seen["x"].handle.should_not eq(0)

       Expected: actual_value != 0
            got: 0

Error:      # spec\reactive_spec.cr:127

  4) declarative reconciliation destroys a removed middle subtree and keeps its siblings
     Failure/Error: GUI::BY_HANDLE.has_key?(old_handle).should be_false

       Expected: false
            got: true

Error:      # spec\reactive_spec.cr:166

  5) declarative reconciliation replaces only a mismatched unkeyed slot
     Failure/Error: GUI::BY_HANDLE.has_key?(old_first_handle).should be_false

       Expected: false
            got: true

Error:      # spec\reactive_spec.cr:202

  6) declarative reconciliation flushes property setters once per frame and coalesces invalidates
     Failure/Error: IUGL.get_x(label.handle).should eq(42)

       Expected: 42
            got: 0

Error:      # spec\reactive_spec.cr:247

  7) panel scrolling measures content, clamps offsets and disables axes
     Failure/Error: host.scroll_max_x.should eq(300)

       Expected: 300
            got: 0

Error:      # spec\scroll_spec.cr:27

Finished in 230.93 milliseconds
8 examples, 7 failures, 0 errors, 0 pending

Failed examples:

crystal spec spec\reactive_spec.cr:32 # declarative reconciliation reuses nodes, ignores immutable call arguments and applies setters
crystal spec spec\reactive_spec.cr:68 # declarative reconciliation keeps Edit text that is not reassigned by a setter
crystal spec spec\reactive_spec.cr:98 # declarative reconciliation reorders keyed children without recreating them
crystal spec spec\reactive_spec.cr:134 # declarative reconciliation destroys a removed middle subtree and keeps its siblings
crystal spec spec\reactive_spec.cr:178 # declarative reconciliation replaces only a mismatched unkeyed slot
crystal spec spec\reactive_spec.cr:233 # declarative reconciliation flushes property setters once per frame and coalesces invalidates
crystal spec spec\scroll_spec.cr:18 # panel scrolling measures content, clamps offsets and disables axes
Exception: D:\a\iugl\iugl\tools\test-crystal.ps1:16
Line |
  16 |  … $LASTEXITCODE -ne 0) { throw "Crystal specs failed ($LASTEXITCODE)" }
     |                           ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     | Crystal specs failed (1)
Error: Process completed with exit code 1.
```
https://github.com/konovod/iugl/actions/runs/51303465751/job/158484127422

## 2026-12-23

# добавить разумные умолчания в crystal обертку, чтобы уменьшить количество бойлерплейт кода. Размер…

надо добавить разумные умолчания в crystal обертку, чтобы уменьшить количество бойлерплейт кода. Размер текста пусть берется системный, x и y - 0, ширина и высота неким известным величинам (для label - от размера текста, для других контролов можно сделать дефолтные значения или привязать к родительскому контролу). В идеале hello.cr должен выглядеть так
```
require "iugl"

class HelloForm < GUI::Form
  def gui
    on_render do
      panel(color: 0x20252BFF_u32) do
        label(text: "Hello from iugl", x: 20, y: 20)
        close = label(text: "Click to close", x: 20, y: 80, font_color: 0x4C8DFFFF_u32)
        close.on_click { |_| IUGL.quit }
      end
    end
  end
end

GUI.run(HelloForm.new(text: "iugl hello", width: 640, height: 480))
```

## 2026-12-23

# давай добавим AGENTS.md (по большей части он будет ссылаться на папку docs)

давай добавим AGENTS.md (по большей части он будет ссылаться на папку docs)

## 2026-12-23

# давай добавим поддержку linux

давай добавим поддержку linux

## 2026-12-23

# CI падает на Pascal Smoke

CI падает на Pascal Smoke:
```
Free Pascal Compiler version 3.2.2 [2025/05/03] for x86_64
Copyright (c) 1993-2021 by Florian Klaempfl and others
Target OS: Win64 for x64
Compiling D:\a\iugl\iugl\pascal\iugl\tests\smoke.pas
Compiling .\pascal\iugl\iugl_ui.pas
Compiling .\pascal\iugl\iugl_api.pas
Linking D:\a\iugl\iugl\build\iugl-pascal-smoke\smoke.exe
1957 lines compiled, 0.2 sec, 195280 bytes code, 9572 bytes data
Exception: D:\a\iugl\iugl\tools\test-iugl-pascal.ps1:63
Line |
  63 |  … $p.HasExited) { throw "wrapper smoke exited early ($($p.ExitCode))" }
     |                    ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     | wrapper smoke exited early (1)
Error: Process completed with exit code 1.

```

## 2026-12-23

# давай добавим недостающие контролы. Начнем с простых - Button, CheckBox, ListBox, Scroll (или он по…

давай добавим недостающие контролы. Начнем с простых - Button, CheckBox, ListBox, Scroll (или он потерял смысл т.к. теперь это умеет panel?), Flow, Slider, ProgressBar. Дать возможность кастомизировать их вид с помощью png ассетов.

## 2026-12-23

# Windows CI теперь проходит, а вот Linux падает

Windows CI теперь проходит, а вот Linux падает:
```
Run bash tools/test.sh
tools/test.sh: line 8: /home/runner/work/iugl/iugl/tools/build.sh: Permission denied
Error: Process completed with exit code 126
```

## 2026-12-23

# Linux CI падает с новой ошибкой

Linux CI падает с новой ошибкой:
```
Run bash tools/test.sh
building libiugl.so with fpc ...
Free Pascal Compiler version 3.2.2+dfsg-49 [2026/02/27] for x86_64
Copyright (c) 1993-2021 by Florian Klaempfl and others
Target OS: Linux for x86-64
Compiling /home/runner/work/iugl/iugl/native/iugl/iugl.lpr
Compiling ./native/iugl/src/ngl_core.pas
Compiling ./native/iugl/src/uTheme.pas
Compiling ./native/iugl/src/uGL.pas
Compiling ./native/iugl/src/uSDL2.pas
Compiling ./native/iugl/src/uRender.pas
Compiling ./native/iugl/src/uTexture.pas
Compiling ./native/iugl/src/uPlatformSDL.pas
uPlatformSDL.pas(144,3) Note: Local variable "idx" not used
uPlatformSDL.pas(62,3) Note: Local variable "HandCursor" is assigned but never used
Compiling ./native/iugl/src/uFontLinux.pas
Compiling ./native/iugl/src/uFontConfig.pas
Compiling ./native/iugl/src/uDialogsGTK.pas
ngl_core.pas(965,7) Note: Local variable "cr" not used
ngl_core.pas(966,11) Note: Local variable "tp" not used
ngl_core.pas(966,15) Note: Local variable "tl" not used
ngl_core.pas(966,19) Note: Local variable "trv" not used
ngl_core.pas(1612,12) Note: Local variable "prefix" not used
ngl_core.pas(1660,7) Note: Local variable "y1" is assigned but never used
ngl_core.pas(1660,27) Note: Local variable "x4" is assigned but never used
Linking /home/runner/work/iugl/iugl/build/native-linux/libiugl.so
6621 lines compiled, 0.3 sec
9 note(s) issued
library: /home/runner/work/iugl/iugl/bin/libiugl.so
/usr/bin/x86_64-linux-gnu-ld.bfd: cannot find -lgc (this usually means you need to install the development package for libgc): No such file or directory
collect2: error: ld returned 1 exit status
Error: execution of command failed with exit status 1: cc "${@}" -o /home/runner/.cache/crystal/crystal-run-spec.tmp  -rdynamic -L/home/runner/work/iugl/iugl/bin -liugl -lpcre2-8 -lm -lgc -lpthread -lpthread -ldl
Error: Process completed with exit code 1.
```

## 2026-12-23

# давай добавим паскалевскую ООП-обертку для новых классов контролов

давай добавим паскалевскую ООП-обертку для новых классов контролов

## 2026-12-23

# очередная ошибка Linux CI

очередная ошибка Linux CI: 
```
Run bash tools/test.sh
building libiugl.so with fpc ...
Free Pascal Compiler version 3.2.2+dfsg-49 [2026/02/27] for x86_64
Copyright (c) 1993-2021 by Florian Klaempfl and others
Target OS: Linux for x86-64
Compiling /home/runner/work/iugl/iugl/native/iugl/iugl.lpr
Compiling ./native/iugl/src/ngl_core.pas
Compiling ./native/iugl/src/uTheme.pas
Compiling ./native/iugl/src/uGL.pas
Compiling ./native/iugl/src/uSDL2.pas
Compiling ./native/iugl/src/uRender.pas
Compiling ./native/iugl/src/uTexture.pas
Compiling ./native/iugl/src/uPlatformSDL.pas
uPlatformSDL.pas(144,3) Note: Local variable "idx" not used
uPlatformSDL.pas(62,3) Note: Local variable "HandCursor" is assigned but never used
Compiling ./native/iugl/src/uFontLinux.pas
Compiling ./native/iugl/src/uFontConfig.pas
Compiling ./native/iugl/src/uDialogsGTK.pas
ngl_core.pas(965,7) Note: Local variable "cr" not used
ngl_core.pas(966,11) Note: Local variable "tp" not used
ngl_core.pas(966,15) Note: Local variable "tl" not used
ngl_core.pas(966,19) Note: Local variable "trv" not used
ngl_core.pas(1612,12) Note: Local variable "prefix" not used
ngl_core.pas(1660,7) Note: Local variable "y1" is assigned but never used
ngl_core.pas(1660,27) Note: Local variable "x4" is assigned but never used
Linking /home/runner/work/iugl/iugl/build/native-linux/libiugl.so
6621 lines compiled, 0.4 sec
9 note(s) issued
library: /home/runner/work/iugl/iugl/bin/libiugl.so
......................

Finished in 1.3 milliseconds
22 examples, 0 failures, 0 errors, 0 pending
Free Pascal Compiler version 3.2.2+dfsg-49 [2026/02/27] for x86_64
Copyright (c) 1993-2021 by Florian Klaempfl and others
Target OS: Linux for x86-64
Compiling /home/runner/work/iugl/iugl/pascal/iugl/tests/smoke.pas
Compiling ./pascal/iugl/iugl_api.pas
Compiling ./pascal/iugl/iugl_ui.pas
Linking /home/runner/work/iugl/iugl/build/iugl-pascal-smoke/smoke
2049 lines compiled, 0.2 sec
Pascal smoke ok
Free Pascal Compiler version 3.2.2+dfsg-49 [2026/02/27] for x86_64
Copyright (c) 1993-2021 by Florian Klaempfl and others
Target OS: Linux for x86-64
Compiling /home/runner/work/iugl/iugl/native/iugl/tests/smoke_linux.pas
Compiling ./pascal/iugl/iugl_api.pas
Linking /home/runner/work/iugl/iugl/build/linux-input-smoke/smoke_linux
354 lines compiled, 0.1 sec
scroll did not move: 0
linux input smoke failed (11)
```

## 2026-12-23

# добавим недостающие контролы (`Memo`, `ComboBox`, `Pages`. GLPanel имеет мало смысла т.к. мы всё ри…

добавим недостающие контролы (`Memo`, `ComboBox`, `Pages`. GLPanel имеет мало смысла т.к. мы всё рисуем на OpenGL, но может стоит сделать контрол позволяющий пользователю рисовать что-то сырыми функциями?). Управление Memo с клавиатуры пока не делаем, его задача - отображать многострочный текст (с опициональной прокруткой).

## 2026-12-23

# давай воссоздадим пример `d:\projects\work\NextCloud3\AndreyKonovod\crystal\something\gallery.cr` -…

давай воссоздадим пример `d:\projects\work\NextCloud3\AndreyKonovod\crystal\something\gallery.cr` - запустится ли он как есть с нашей библиотекой, если нет то надо ли что-то доработать в библиотеке\примере?

## 2026-12-23

# Библиотека теперь называется IUGL, соответственно убрать упоминания `nono` отовсюду. API можно оста…

Библиотека теперь называется IUGL, соответственно убрать упоминания `nono` отовсюду. API можно оставить с префиксом ngl чтобы не переделывать.

## 2026-12-23

# продумать API и добавить компонент Дерево (tree). Похоже на listbox, но список древовидный, можно р…

нужно продумать API и добавить компонент Дерево (tree). Похоже на listbox, но список древовидный, можно разворачивать и сворачивать узлы. Постараемся обойтись минимальным (но достаточным) числом функций API.

## 2026-12-29

# доработать компонент "вкладки" - сделать возможность скрывать панель переключения, чтобы вкладка за…

надо доработать компонент "вкладки" - сделать возможность скрывать панель переключения, чтобы вкладка занимала всю область компонента и переключать вкладки можно было только программно. добавить это переключение в API и в редактор форм

## 2026-12-30

# доработать компонент фигура - добавить свойство "угол поворота" (в градусах) и соответственно остав…

доработать компонент фигура - добавить свойство "угол поворота" (в градусах) и соответственно оставить только один тип треугольника (треугольник вверх), остальные будут формироваться с помощью задания угла поворота. При этом поворот корректно учитывает непрямоугольность, т.е. при повороте 90 будут отображаться тот же треугольник что и раньше "треугольник вправо". Добавить типы линия (отображается вертикальная линия), скобка (отображается три стороны прямоугольника, кроме нижней), дуга (отображается верняя половина эллипса). Добавить тип "пользовательский" (с помощью функции задаем массив координат точек (значения от 0 до 1), работает аналогично встроенным фигурам, т.е. корректно поддерживает поворот и масштабирование). В редакторе добавить соответствующие поля

## 2026-12-30

# доработать компонент однострочного ввода. Пусть он поддерживает выделение текста - и мышкой (мышкой…

надо доработать компонент однострочного ввода. Пусть он поддерживает выделение текста - и мышкой (мышкой можно кликнуть чтобы поставить курсор в ближайший промежуток между символами, а также кликнуть и перетащить чтобы еще и выделить часть текста) и клавиатурой (общепринятые комбинации - выделение с shift, работа с буфером обмена через ctrl-c\x\v\a). Также дать возможность выполнять эти функции программно через API (считывать и менять позицию выделения и копировать\вставлять из буфера обмена).
