# iugl — нативный C ABI и ограничения

`iugl` — замена прежних LCL- и Qt-ядер библиотеки. Идея
та же: приложение на Crystal описывает дерево лёгких компонентов (`panel`,
`label`, `picture`, `shape`, `edit`) свойствами и обработчиками, а нативная
библиотека отвечает за окно, отрисовку, ввод и очередь событий. В отличие от
LCL здесь нет отдельного окна на каждый компонент: одно окно, один
OpenGL-контекст и один батчер. На Windows это Win32 + WGL, на Linux —
SDL2 + OpenGL 3.3 core (X11/XWayland или Wayland).

Исходники нативного ядра — в `native/iugl/`; заголовок ABI —
[`native/iugl/include/iugl.h`](../native/iugl/include/iugl.h).

## Публичный ABI

Экспорт — `extern "C"`, `cdecl`, только C-типы; строки UTF-8. Узлы —
`uint64_t` handle; после `ngl_destroy` узел невалиден. Цвета — `0xRRGGBBAA`.

```text
ngl_app_init / ngl_create_window / ngl_show_window / ngl_process / ngl_quit
ngl_create_panel / ngl_create_label / ngl_create_picture / ngl_create_shape / ngl_create_edit
ngl_create_button / ngl_create_checkbox / ngl_create_listbox / ngl_create_tree / ngl_create_flow
ngl_create_slider / ngl_create_progressbar / ngl_create_scroll
ngl_create_memo / ngl_create_combobox / ngl_create_pages / ngl_pages_add_page
ngl_set_x/y/w/h / ngl_set_visible / ngl_set_text / ngl_set_color / ngl_set_font_*
ngl_set_layout_align (Client/Top/Bottom/Left/Right/Center для обычных контейнеров)
ngl_set_pencolor / ngl_set_brushcolor / ngl_set_pen_* / ngl_set_image / ngl_set_stretch
ngl_set_password_char / ngl_set_edit_border / ngl_set_focus / ngl_set_click_through
ngl_edit_get_cursor / ngl_edit_set_cursor / ngl_edit_get_sel_start / ngl_edit_get_sel_end
ngl_edit_set_selection / ngl_edit_select_all / ngl_edit_copy / ngl_edit_cut / ngl_edit_paste
ngl_clipboard_set_text / ngl_clipboard_get_text
ngl_set_button_pressed / ngl_get_button_pressed
ngl_set_tabs_visible / ngl_get_tabs_visible
ngl_set_parent / ngl_move_node / ngl_raise / ngl_destroy
ngl_load_images / ngl_measure_text / ngl_set_font_mode / ngl_set_caret_enabled
ngl_poll_event / ngl_capture_png / ngl_paint_count / ngl_pending_events
```

Полный список сигнатур и типов (`ngl_event`, `ngl_shape`, `ngl_align`,
`ngl_valign`, `ngl_event_type`) — в `native/iugl/include/iugl.h`.

### События

`ngl_poll_event(ngl_event*)` возвращает `1`, если событие получено, и `0`,
если очередь пуста. Типы: `NONE`, `CLICK`, `CHANGE`, `MOUSE_BUTTON`,
`MOUSE_MOVE`, `MOUSE_BORDER`, `KEYBOARD`, `WHEEL`, а также `RESIZE` (изменился
размер клиентской области; `x`/`y` — новые ширина и высота) и `CLOSE_REQUEST`
(окно просит закрыться; используется в оконном режиме). В событии есть `node`,
координаты, кнопка/клавиша, `delta`, `shift` (биты: 1 Shift, 2 Ctrl, 4 Alt),
`down`, `text` (до 128 байт).
Crystal-обёртка (`src/iugl/base.cr`) преобразует сырые события в
типизированные (`ClickEvent`, `MouseButtonEvent`, `MouseMoveEvent`,
`ChangeEvent`, `MouseBorderEvent`, `KeyboardEvent`, `WheelEvent`) и
диспетчеризует по `GUI::BY_HANDLE`.

### Расширения относительно прежнего LCL-ядра

- цвета `0xRRGGBBAA` с альфой;
- `ngl_set_layout_align` раскладывает детей `Window`/`Panel`/`Page` по краям,
  в оставшейся области (`Client`) или по центру; `Flow`, `Scroll` и `Pages`
  раскладывают детей сами. Текстовое выравнивание задают отдельные
  `ngl_set_align` / `ngl_set_text_align` / `ngl_set_text_layout`;
- `ngl_set_click_through` = `hitTest = false` для узла и поддерева;
- `ngl_raise` / `ngl_set_parent` без пересадки HWND;
- `ngl_move_node(node, parent, index)` переставляет/вставляет узел в список детей
  родителя по индексу, сохраняя handle, фокус и состояние узла; циклы и корень
  отклоняются;
- `ngl_capture_png` — детерминированный снимок кадра;
- `ngl_set_font_mode`, `ngl_set_caret_enabled` — режим текста и каретки;
- `ngl_paint_count`, `ngl_pending_events` — диагностика;
- `ngl_measure_text` — измерение ширины строки для раскладки;
- `ngl_set_fullscreen` — полный экран без рамки.

### Расширения для редактора форм

Добавлены отдельными экспортами; поведение `ngl_app_init` и «Пульта» по
умолчанию не изменилось.

- `ngl_app_init_windowed(title, w, h, minw, minh)` — обычное окно с рамкой и
  изменяемым размером, без «поверх всех»; клиентская область задаётся в
  `w`/`h`. Изменение размера обновляет размер корня и viewport рендера и
  порождает событие `RESIZE`. В этом режиме закрытие окна и Alt+F4 не
  завершают процесс, а порождают `CLOSE_REQUEST`; закрывает приложение
  `ngl_quit`.
- `ngl_set_cursor(kind)` — курсор окна: 0 стрелка, 1 рука, 2 I-beam,
  3 горизонтальный размер, 4 вертикальный, 5/6 диагонали, 7 перемещение,
  8 перекрестие.
- `ngl_get_focus()` — узел `Edit` в фокусе (0, если фокуса нет);
  `ngl_set_focus(0)` снимает фокус. `ngl_node_valid(node)` проверяет, что
  handle ещё жив (нужно для очередей событий после перестроения UI).
- `ngl_set_clip_children(node, value)` — управление обрезкой детей.
- `ngl_set_viewport(node, enabled, scale, offx, offy)` — узел-вьюпорт:
  его дети рисуются с преобразованием `screen = (pos + off) * scale` от
  левого верхнего угла узла и обрезаются его прямоугольником. Служит для
  масштаба и панорамы холста; текст и картинки масштабируются как
  изображение.
- `ngl_set_nine_slice(node, l, t, r, b, scale)` — 9-slice для картинки:
  отступы в пикселях исходника, `scale` переводит их в пиксели узла
  (обычно `logical / original`). Углы не растягиваются.
- `ngl_load_texture(path)` — загрузить PNG во время работы и получить
  индекс текстуры (`-1` при ошибке); `ngl_free_texture(id)` освобождает её.
  `ngl_set_image(node, id)` принимает и такие индексы.
- `ngl_pick_folder(title, initial)`, `ngl_pick_project(title, initial)` и
  `ngl_pick_png(title, initial)` — системные диалоги выбора каталога, файла
  `project.xml` и PNG. На Windows это `IFileOpenDialog`, на Linux — GTK3
  `GtkFileChooserDialog`. `initial` — стартовый UTF-8 каталог (пустая
  строка — по умолчанию). Возвращают указатель на статический UTF-8 буфер
  (действителен до следующего вызова) или пустую строку при отмене/ошибке.
  На Windows диалоги имеют адресную строку и позволяют вставить путь; на
  Linux для ошибки инициализации GTK смотрите `ngl_last_error`.
- `ngl_pick_color(title, initial_rgba, out_rgba)` — системный диалог выбора
  цвета. `initial_rgba` и `*out_rgba` — цвет в формате `#RRGGBBAA`
  (`0xRRGGBBAA`: старший байт — красный, младший — альфа). Возвращает `1`,
  если цвет выбран, и `0` при отмене или ошибке; при ошибке текст пишется в
  `ngl_last_error`, а `out_rgba` в этом случае не изменяется. На Windows
  используется `ChooseColorW` (`CC_RGBINIT | CC_FULLOPEN`): альфа-канал
  диалог не редактирует, поэтому исходный alpha сохраняется. На Linux
  используется GTK3 `GtkColorChooserDialog` с включённой прозрачностью
  (`gtk_color_chooser_set_use_alpha`), так что alpha можно менять. `title` —
  заголовок UTF-8 (на Windows стандартный диалог показывает собственный
  заголовок).
- `ngl_request_render()` и `ngl_wait_process(timeout_ms)` — режим отрисовки
  по требованию для редактора: `wait_process` забирает сообщения окна,
  разбирает ввод и рисует кадр только если были сообщения/события или
  запрошен кадр; иначе ждёт `timeout_ms` миллисекунд. `ngl_process` и
  непрерывный цикл «Пульта» не изменились.

Совместимость с LCL-версией — на уровне назначения операций и Crystal-DSL
`GUI::Form`/`Panel`/`Scroll`/`Flow`/`Label`/`Button`/`CheckBox`/`ListBox`/
`Slider`/`ProgressBar`/`Picture`/`Edit`/`Rect`/`Memo`/`ComboBox`/`Pages`.
Реализованы `Button`, `CheckBox`, `ListBox`, `Flow`, `Slider`,
`ProgressBar`, `Scroll`, `Memo`, `ComboBox`, `Pages`
реализованы; `GLPanel` и прямой
OpenGL-колбэк не реализованы.

Прокручивается только `Scroll` (`ngl_create_scroll`): режим, ширина, размер
контента, позиция, `scroll_into_view` и ассеты полос задаются `ngl_*scroll*`
(см. [`scroll.md`](scroll.md)). `Panel` и `Flow` прокрутку не поддерживают;
`ngl_set_flow_scrollable` оставлен no-op для совместимости старых клиентов.
`Flow` сам вычисляет размер по видимым детям; при `autowrap` явно заданная
ширина (горизонтальный поток) или высота (вертикальный) служит ограничением
переноса. Событие `NGL_EVT_SCROLL = 10`. `Change` новых контролов несёт
значение в `button` события (`CheckBox` — 0/1, `ListBox` — индекс, `Slider` —
0..100). `ngl_set_button_pressed` задаёт программное pressed-состояние кнопки
(независимо от мыши и без события), `ngl_get_button_pressed` читает его.

`Tree` хранит иерархию в самом контроле: `ngl_create_tree`,
`ngl_tree_add_node(tree, parent_id, text, expanded) -> node_id`,
`ngl_tree_remove_node`, `ngl_tree_clear`, `ngl_tree_set_node_text`,
`ngl_tree_set_expanded`, `ngl_tree_get_expanded`. `-1` в `parent_id` — корень,
в `ngl_set_index`/`ngl_get_index` — отсутствие выбора. Выбор хранит стабильный
`node_id`, а не номер видимой строки. Пользовательский выбор шлёт `Change` с id;
переключение стрелки — `NGL_EVT_TOGGLE = 11` (`node` — дерево, `button` — id,
`down` — 1 раскрыт / 0 свёрнут). Части скинов — `NGL_TREE_PART_*`, значения
совпадают с `NGL_LISTBOX_PART_*`; стрелка встроенная.

Скины новых контролов задаются `ngl_set_part_image(node, part, image_id,
l, t, r, b, scale)` и читаются `ngl_get_part_image`; номера частей и цепочки
отката — в [`controls.md`](controls.md) и `iugl.h`. Для `ImageId` годятся
индексы `ngl_load_images`/`ngl_load_texture`, `image_id < 0` очищает часть.

Фигуры: `ngl_create_shape(parent, shape)` принимает `NGL_SHAPE_*` (`ELLIPSE=0`,
`RECT=1`, `TRIA_UP=2`, устаревшие `TRIA_DOWN/LEFT/RIGHT=3/4/5`, `DIAMOND=6`,
`ROUND_RECT=7`) и новые `LINE=8`, `BRACKET=9`, `ARC=10`, `CUSTOM=11`. Старые
треугольные константы канонизируются при создании в `TRIA_UP` с углом
`180/270/90`; `ngl_get_shape(node)` возвращает канонический вид (для не-фигур
`0`). Угол задаётся `ngl_set_shape_angle(node, degrees: float)` и читается
`ngl_get_shape_angle(node)` (нормализация в `[0,360)`, для не-фигур `0`).
Точки `custom` задаются `ngl_set_shape_points(node, const float* points,
int32_t point_count)`: плоский массив `x0,y0,x1,y1,...`, координаты
зажимаются в `0..1`, `point_count=0` очищает, `count<3` означает «не
рисовать». `point_count>1024` и `NaN/Inf` отклоняются с сообщением в
`ngl_last_error`, прежние точки сохраняются. `ngl_get_shape_point_count(node)`
возвращает число точек (для не-фигур `0`). Setter-ы работают только для
`nkShape`, для остальных узлов — no-op. Подробности геометрии и правил
заливки/обводки — в [`controls.md`](controls.md).

`Edit` хранит каретку и выделение в нативном узле: `Cursor` — байтовое
смещение UTF-8, `SelAnchor` — якорь выделения (`-1` — нет). Публичный ABI
`ngl_edit_get_cursor`, `ngl_edit_set_cursor`, `ngl_edit_get_sel_start`,
`ngl_edit_get_sel_end`, `ngl_edit_set_selection`, `ngl_edit_select_all`,
`ngl_edit_copy`, `ngl_edit_cut`, `ngl_edit_paste` работает с индексами
Unicode-символов (0 — начало строки) и клампит их в `[0, длина]`; для
не-`Edit` геттеры возвращают `-1`, действия — `0`/no-op. `set_selection`
нормализует порядок (`sel_start <= sel_end`), при `start = end` схлопывает
выделение, а активная каретка остаётся в конце диапазона (на большем из
`start`/`end`). Программные `set_cursor`/`set_selection`/`cut`/`paste` не
требуют фокуса и `Enabled` (как `ngl_set_text`); клавиатура и мышь — требуют.
Операции меняют эпоху каретки и запрашивают перерисовку; `Change` приходит
только при реальном изменении текста (не при навигации, выделении и
копировании).

Текст `Edit` ограничен 120 байтами UTF-8 без разрыва символа. Все правки
идут через общий диапазон: ввод, Backspace/Delete, Ctrl+X/V, программные
`cut`/`paste`. Вставляемый из буфера текст санитизируется: строгий разбор
UTF-8, `CRLF`/`CR`/`LF` и табуляция превращаются в один пробел, прочие
C0/DEL и невалидные байты отбрасываются, 4-байтовые non-BMP символы
пропускаются (как и при вводе). `copy`/`cut` для пароля запрещены; `cut`
ничего не удаляет, если копирование в буфер не удалось; `paste` в пароле
разрешён. `ngl_clipboard_set_text`/`ngl_clipboard_get_text` работают с UTF-8
системным буфером (в headless — с процесс-локальным), `get_text` возвращает
указатель на статический буфер до следующего вызова.

`Memo` использует общие `ngl_set_vert_scroll`/`ngl_set_horiz_scroll`/
`ngl_set_autowrap`; `ngl_get_scroll_*` и `ngl_set_scroll_pos` для него читают и
задают позицию текста. `ComboBox` хранит пункты в `ngl_set_all_lines`, выбор —
в `ngl_set_index`; пользовательский выбор шлёт `Change` с индексом.
`ngl_create_pages` создаёт контейнер, `ngl_pages_add_page` добавляет страницу и
возвращает её handle; выбор страницы — `ngl_set_index`, `Change` приходит на
`Pages` и на выбранную `Page` с индексом. Программные `ngl_set_index` событий
не порождают. `ngl_set_tabs_visible(node, value)` и `ngl_get_tabs_visible(node)`
скрывают/показывают полосу вкладок `Pages` (по умолчанию `true`); для других
узлов setter ничего не делает, getter возвращает `0`. При скрытой полосе
страницы занимают всю площадь `Pages`, клики в области полосы не выбирают
вкладки, а `index` и события не меняются; переключение остаётся программным
через `ngl_set_index`.

## Сборка

`tools/build-native.ps1` (FPC 3.2.2 x86_64-win64):

Windows:

```text
fpc -Twin64 -Mdelphi -O2 -Xs -vew -WG -Fu native/iugl/src iugl.lpr
gendef iugl.dll
dlltool -k -d iugl.def -l bin/iugl.lib   (или lib.exe /def /machine:x64)
```

Результат: `bin/iugl.dll` (~0.47 МБ) и `bin/iugl.lib`. Путь к FPC
переопределяется `LAZARUS_DIR`, к mingw — `MINGW_DIR`. Для поставки
достаточно `iugl.dll` рядом с `.exe`.

Linux (`tools/build.sh`):

```text
fpc -Tlinux -Mdelphi -O2 -Xs -vew -Cg -Fu native/iugl/src iugl.lpr \
    -k-lSDL2 -k-lgtk-3 -k-lglib-2.0 -k-lgobject-2.0 -k-lfreetype -k-lfontconfig
```

Результат: `bin/libiugl.so`. Нужны SDL2 (>= 2.0.10), GTK3, FreeType,
Fontconfig и OpenGL 3.3; подробнее — [`linux.md`](linux.md). Подробнее о
полной сборке — в [`build.md`](build.md).

## Ограничения

- Одно окно на процесс; многомонийность и многоконность не реализованы.
- Нет layout-менеджеров, кроме `Flow`; у остальных координаты абсолютные.
  Размер `Flow` определяется содержимым, явные размеры работают как ограничения
  переноса, а не как фиксированная рамка.
- Текст однострочный, без переноса; кернинг не применяется (ширины строк
  отличаются от FMX на 1–2 %). Глифы растеризуются GDI в целых позициях.
- `Edit`: нет IME, horizontal-прокрутки/автоследования каретки, undo/redo,
  двойного клика по слову и non-BMP (4-байтовых) символов; при переполнении
  ширины выделение и каретка работают логически, а невидимая часть обрезается.
  Для пароля копирование/вырезание запрещены, вставка разрешена.
- Полная перерисовка кадра (без dirty regions): на 200 плитках это дёшево
  благодаря батчеру; при необходимости оптимизируется отдельно.
- API не потокобезопасен: все вызовы — из GUI-потока.
- DPI-масштабирование не адаптивное: макет фиксирован 1920×1080 (ТЗ требует
  100 % DPI).
- Поддерживаются Windows (Win32 + WGL + GDI) и Linux x86_64 (SDL2 + OpenGL +
  GTK3 + FreeType/Fontconfig); см. [`linux.md`](linux.md).
