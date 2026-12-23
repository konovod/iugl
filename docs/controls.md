# Контролы и PNG-скины

Добавлены `Button`, `CheckBox`, `ListBox`, `Flow`, `Slider`, `ProgressBar` и
самостоятельный `Scroll`. Прокрутка есть только у `Scroll`: `Panel` и `Flow`
не прокручиваются. Это сознательное изменение API относительно прежней версии,
где прокрутку имела `Panel`.

Общие свойства (`x`, `y`, `width`, `height`, `enabled`, `visible`, шрифт у
текстовых контролов) описаны в [`architecture.md`](architecture.md) и
[`reactive-model.md`](reactive-model.md).

## Button

- Текст по центру, шрифт `font_name`/`font_size`/`font_color`/`font_style`.
- Встроенный вид: фон `Color` (по умолчанию тёмный), рамка `Border`, текст.
- Состояния: обычное, наведение, нажатие, `enabled=false`.
- `pressed : Bool` (Pascal `Pressed`) включает pressed-вид программно, например
  для группы взаимоисключающих кнопок. Нажатие мышью и `pressed=true`
  равнозначны для выбора PNG-части; `disabled` имеет приоритет. Клик не
  переключает `pressed`, приложение меняет его само; программная запись не
  создаёт событий.
- Клик приходит как обычный `Click`; программных значений нет.

## CheckBox

- `checked : Bool` (событие `Change` при переключении мышью).
- Бокс слева, подпись `text` справа; высота бокса зависит от высоты
  контрола (12–22 px).
- Успешный клик меняет `checked` и отправляет `Change` с `value = 1/0`
  (и общий `Click`). Встроенный фон бокса — `color`.

## ListBox

- `items : String` — элементы через `\n` (в Crystal есть перегрузка
  `items=(Array(String))`).
- `index : Int32` — выбранная строка, `-1` если ничего не выбрано.
- Выбор меняется кликом по строке и отправляет `Change` с `value = index`
  только при фактической смене. `index=` без события, прокручивает к строке.
- Высота строки `max(font_size + 8, 20)`. Колесо прокручивает список, если
  все строки не помещаются; полоса прокрутки рисуется встроенной. Общие
  `ngl_set_scroll_*` к `ListBox` не применяются. Встроенный фон — `color`.

## Flow

- Раскладывает видимых детей по порядку (`Children`, он же z-порядок).
  `vertical: false` — слева направо, `true` — сверху вниз.
- `autowrap: true` — перенос на новую строку/колонку при выходе за ширину/
  высоту. Явно заданная ширина (для горизонтального потока) или высота (для
  вертикального) служит ограничением переноса и сохраняется между пересчётами.
- Размер `Flow` вычисляется по содержимому: без `autowrap` это сумма ширин и
  максимальная высота (или наоборот для `vertical`), с `autowrap` растёт
  поперечная ось. Добавление, удаление, скрытие и изменение размеров детей
  пересчитывает размер и раскладку.
- Координаты детей задаёт `Flow`; ручные `x`/`y` перезаписываются.
- `Flow` не прокручивается. Для прокрутки его помещают внутрь `Scroll`: рост
  размера `Flow` автоматически увеличивает прокручиваемое содержимое.
- `color`/`transparent` отдельными свойствами не выводятся: фон задаётся
  PNG-частью `background` или остаётся прозрачным; `border` рисует рамку.

## Slider

- `value : Int32` в диапазоне `0..100`, `vertical : Bool`.
- Нажатие по дорожке/бегунку задаёт значение и начинает перетаскивание;
  движение меняет значение, `Change` приходит с новым `value` при каждом
  изменении. `value=` без события.
- Горизонтально значение растёт вправо, вертикально — вверх.

## ProgressBar

- `value : Int32` `0..100`, `vertical : Bool`. Только отображение, события не
  генерирует.

## Scroll

- Наследник `Panel` (`border`, `color`, `click_through`), но с собственной
  прокруткой: `vertical_scroll`, `horizontal_scroll` (по умолчанию `true`),
  `scrollbar_width`, `scroll_x/y`, `scroll_max_x/y`, `scroll_to`,
  `scroll_content_size=`, `ensure_visible`, `scroll_interactive=`,
  `set_scrollbar_image`.
- Старые имена `vert_scroll`/`horiz_scroll` оставлены алиасами
  `vertical_scroll`/`horizontal_scroll` (работают и в аргументах
  конструктора).
- Поведение прокрутки, колесо, перетаскивание и ассеты полос — как описано в
  [`scroll.md`](scroll.md); `Panel` теперь всегда без прокрутки.

## PNG-скины

Ассет — существующая текстура (`RES::*`, `ngl_load_images`, `ngl_load_texture`).
В Crystal:

```crystal
button.set_skin_image(:normal, img_normal, l: 6, t: 6, r: 6, b: 6, scale: 1.0_f32)
button.set_skin_image(:pressed, img_pressed)
button.clear_skin_image(:pressed)
button.skin_image_id(:normal) # => индекс текстуры или -1
```

`set_skin_image(part, image, l, t, r, b, scale)` и `clear_skin_image(part)` —
общие для скинируемых контролов; неизвестное имя части — `ArgumentError`.
`l/t/r/b` — отступы 9-slice в пикселях исходника, `scale` переводит их в
пиксели узла. Без отступов PNG растягивается. Низкоуровневый доступ:
`set_part_image(part : Int32, ...)` и `ngl_set_part_image` /
`ngl_get_part_image`. `image_id < 0` очищает часть.

Части локальны для типа контрола:

| Контрол | Символы частей | Откат |
| --- | --- | --- |
| `Button` | `:normal`, `:hover`, `:pressed`, `:disabled` | `disabled → normal`; `pressed → hover → normal`; `hover → normal`; иначе встроенный вид. PNG — фон всей кнопки, текст рисуется поверх |
| `CheckBox` | `:box`, `:box_hover`, `:box_pressed`, `:box_checked`, `:box_checked_hover`, `:box_checked_pressed`, `:box_disabled`, `:box_checked_disabled`, `:check` | checked-состояния → `box_checked → box`; disabled → обычному состоянию. `check` — оверлей поверх бокса; встроенная галочка рисуется, только если нет `check` и выбранный бокс не checked-часть |
| `ListBox` | `:background`, `:row`, `:row_hover`, `:row_selected`, `:row_selected_hover`, `:row_disabled` | `row_selected_hover → row_selected → row`; `row_hover → row`; `row_disabled → row` |
| `Flow` | `:background` | иначе прозрачный фон/рамка `border` |
| `Slider` | `:track`, `:track_v`, `:fill`, `:fill_v`, `:thumb`, `:thumb_v`, `:thumb_hover`, `:thumb_hover_v`, `:thumb_pressed`, `:thumb_pressed_v`, `:thumb_disabled`, `:thumb_disabled_v` | вертикальный `_v` при отсутствии берёт базовую часть. `track`/`fill` растягиваются на весь rect, `fill` обрезается по значению; бегунок имеет размер исходника × `scale`, центрируется по оси значения |
| `ProgressBar` | `:track`, `:track_v`, `:fill`, `:fill_v` | `_v` при отсутствии берёт базовую; `fill` рисуется на весь rect и обрезается до доли значения (снизу для вертикального) |

Смена/очистка части действует со следующего кадра, `invalidate` не нужен.
После `ngl_free_texture`/повторного `ngl_load_images` старые id в частях
недействительны (как и у полос прокрутки).

## Ограничения

- Новые контролы управляются мышью; клавиатурного фокуса, Tab/Space/стрелок
  для них пока нет.
- `Memo`, `ComboBox`, `Pages`, `GLPanel` по-прежнему заглушки.
- Прокрутка есть только у `Scroll`; `Flow` и `Panel` её не имеют.
- `ListBox` без горизонтальной прокрутки и без виртуализации строк.
- PNG-скины не поворачиваются: для вертикальных `Slider`/`ProgressBar`
  предусмотрены отдельные части `_v`.
