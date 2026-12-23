# Прокрутка Scroll и Flow

Прокручиваются только два контейнера:

- `GUI::Scroll` (`ngl_create_scroll`, узел `nkScroll`) — панель с
  вертикальной и горизонтальной прокруткой (наследует `border`, `color`,
  `click_through`);
- `GUI::Flow` (`ngl_create_flow`, узел `nkFlow`) — только при
  `scrollable: true`.

`Panel` (`ngl_create_panel`) больше не поддерживает прокрутку: `ngl_set_scroll_*`
и `ngl_set_scrollbar_image` для неё не действуют. Прежние `Panel`-свойства
прокрутки переехали в `GUI::Scroll`; имена `vert_scroll`/`horiz_scroll`
оставлены алиасами `vertical_scroll`/`horizontal_scroll`.

## Поведение

- У `Scroll` по умолчанию включены обе оси (`Auto`); у `Flow` оси включаются
  вместе с `scrollable: true`. Полоса появляется только при переполнении
  контента и исчезает, когда всё помещается.
- Ось отключается полностью (`Off`): нет полосы, колеса, перетаскивания и
  программного смещения по ней.
- Полосы накладываются на контент и не уменьшают viewport. При обеих полосах
  их ползунки не заходят в общий угол.
- `x/y` детей остаются координатами контента. Ядро применяет смещение при
  отрисовке, обрезке, hit-test и доставке событий, поэтому вложенные панели и
  `Edit` получают правильные локальные координаты.
- Контейнер с активной прокруткой обрезает детей (`clip_children`).
- Размер контента по умолчанию считается по видимым прямым детям. Явный
  размер (`scroll_content_size=`, `content-w/content-h`) нужен для
  виртуализированных списков и контента без постоянных узлов; `0` — авто.
- После уменьшения контента или контейнера смещение поджимается до диапазона.
- `Flow` дополнительно сам раскладывает детей (см.
  [`controls.md`](controls.md)); его `autowrap` и `scrollable` работают вместе.

Колесо двигает ближайший прокручиваемый контейнер под указателем, если он
действительно может сдвинуться; иначе событие всплывает к внешнему или
приходит приложению как обычное `Wheel`. `Shift+колесо` прокручивает по
горизонтали. Ползунок перетаскивается с захватом указателя, клик по дорожке
перелистывает страницу. Минимальная длина ползунка — 24 px, ширина по
умолчанию — 12 px.

## C ABI

См. `native/nonogl/include/nonogl.h`:

- `ngl_create_scroll`, `ngl_create_flow`;
- `ngl_set_scroll_mode/get_scroll_mode` — `NGL_SCROLL_OFF/AUTO` по оси;
- `ngl_set_scroll_pos`, `ngl_get_scroll_x/y`, `ngl_get_scroll_max_x/y`;
  удобные `ngl_set_scroll_v/h` и `ngl_get_scroll_v/h`;
- `ngl_set_scrollbar_width`, `ngl_set_scroll_content_size`;
- `ngl_scroll_into_view`, `ngl_set_scroll_interactive`;
- `ngl_set_scrollbar_image(node, axis, part, image_id, l, t, r, b, scale)` —
  дорожка, ползунок, `hover`, `active` и уголок (`part=4`);
- legacy-алиасы `ngl_set_vert_scroll/ngl_set_horiz_scroll`.

Событие `NGL_EVT_SCROLL` приходит после пользовательской прокрутки не чаще раза
в кадр: `x/y` — новые смещения, `delta/key` — пределы по X/Y. Программная
установка позиции событие не создаёт.

## Crystal DSL

```crystal
scroll(x: 0, y: 0, width: 300, height: 200, vertical_scroll: true,
       horizontal_scroll: false, scrollbar_width: 14) do |s|
  s.scroll_content_size = {800, 4000}  # 0 — авто
  s.scroll_to(0, 120)
  s.ensure_visible(child)
  s.on_scroll { |e| puts "#{e.x},#{e.y} / #{e.max_x},#{e.max_y}" }
  s.set_scrollbar_image(0, 0, img_track, t: 8, b: 8)
  s.set_scrollbar_image(0, 1, img_thumb, t: 12, b: 12)
end

flow(x: 20, y: 240, width: 400, height: 200, scrollable: true) do |f|
  f.scroll_to(80, 0)
  f.set_scrollbar_image(1, 1, img_thumb, l: 8, r: 8)
end
```

`Flow` и `Scroll` имеют общий набор методов прокрутки (`scroll_x/y`,
`scroll_max_x/y`, `scroll_to`, `scroll_content_size=`, `scroll_interactive=`,
`set_scrollbar_image`); у `Flow` ширина полосы задаётся свойством
`scrollbar_width`.

Изображения — существующие текстуры (ресурсы/`ngl_load_texture`). 9-slice
задаётся отступами исходника и масштабом; без ассета используется встроенная
тёмная дорожка и капсула ползунка. Отсутствующее состояние заменяется обычным
ползунком.

## ListBox

`ListBox` прокручивает свои строки колесом мыши, но это внутренняя
навигация списка, а не общий API `ngl_set_scroll_*`; полоса рисуется
встроенной, ассеты полос к `ListBox` не применяются.

## Ограничения

- Нет инерции, перетаскивания контента и клавиатурной прокрутки.
- `Flow` не поддерживает отдельное отключение только одной оси: `scrollable`
  включает обе, лишняя полоса не появляется без переполнения.
