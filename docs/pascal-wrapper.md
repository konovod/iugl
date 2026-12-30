# Pascal-обёртка iugl

`pascal/iugl/` — библиотека исходников Free Pascal для приложений на
`iugl` без LCL (Windows — `iugl.dll`, Linux — `libiugl.so`). Она
повторяет идею Crystal-слоя `src/iugl/`, но живёт в том же процессе, что и
приложение, и вызывает C ABI напрямую.

```text
pascal/iugl/
  iugl_api.pas        внешние объявления ngl_* и запись события
  iugl_ui.pas         ООП-обёртка: приложение, контролы, события, таймеры
  tests/smoke.pas       дымовой пример с окном, вводом, кнопкой и снимком
```

Генератор `studio.exe --generate` по умолчанию копирует `iugl_api.pas` и
`iugl_ui.pas` в папку проекта, поэтому сгенерированное приложение
самодостаточно. Рядом с `.exe` нужны только `iugl.dll` и каталог `assets`.

## Запуск

```pascal
uses SysUtils, iugl_ui, uMainForm, uMainLogic;

var
  App: TNgApplication;
  Form: TMainForm;
  Logic: TMainLogic;
begin
  App := TNgApplication.Create;
  try
    if not App.Initialize('Пример', 640, 480, False) then
      Halt(1);
    Form := TMainForm.Create(nil);
    try
      Logic := TMainLogic.Create(Form);
      try
        App.Run(Form);
      finally
        Logic.Free;
      end;
    finally
      Form.Free;
    end;
  finally
    App.Free;
  end;
end.
```

`TNgApplication.Initialize` вызывается **до** создания контролов: он создаёт
скрытое окно и корневой узел. `Run` показывает окно, крутит таймеры,
`ngl_process`, разбирает события и завершается по `ngl_quitting` или
`CLOSE_REQUEST`. Один экземпляр приложения на процесс; многоконность iugl не
поддерживает.

## Классы

- `TNgControl` — общий предок. Геометрия (`Left/Top/Width/Height`,
  `SetBounds`), `Visible`, `Enabled`, `ClickThrough`, `BringToFront`,
  события `OnClick`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseDown`,
  `OnMouseUp`, `Tag`, `Invalidate` (no-op: iugl перерисовывает кадр целиком).
  Владеет дочерними объектами и освобождает их вместе с собой.
- `TNgPanel` — панель-контейнер: `Color` (`#RRGGBBAA`), `Border`,
  `ClipChildren`. Прокрутка у `TNgPanel` не работает; для неё есть `TNgScroll`.
- `TNgScroll` — наследник `TNgPanel` с собственной прокруткой:
  `VerticalScroll`/`HorizontalScroll`, `ScrollbarWidth`, `ScrollTo`,
  `EnsureVisible`, `ScrollContentWidth/Height`, `ScrollX/Y`,
  `ScrollMaxX/Y`, `LoadScrollbarImage` и `OnScroll`. Это единственный
  прокручиваемый контейнер.
- `TNgForm` — корневая панель приложения; добавляет `OnKeyDown`, `OnClose`,
  `Close`. Клавиши приходят в активную форму, включая Enter/Esc и
  функциональные.
- `TNgLabel` — подпись: `Caption`, `FontName`, `FontSize` (в единицах
  редактора), `FontColor`, `Bold`, `HAlign`/`VAlign`.
- `TNgImage` — картинка: `LoadAsset`, `Configure` (растяжение, 9-slice,
  логический и исходный размеры). Текстуры кэшируются приложением.
- `TNgShape` — фигура: конструктор `TNgShape.Create(Parent, 'ellipse')`
  (строки `rect`, `round`, `ellipse`, `tria-up`, `diamond`, `line`,
  `bracket`, `arc`, `custom`; старые `tria-down/left/right` создают `tria-up`
  с углом `180/270/90`), `FillColor`, `PenColor`, `PenWidth`, `Angle : Single`
  (градусы, чтение возвращает нормализованное значение `[0,360)`),
  `SetPoints(const APoints: array of Single)` (плоский `x0,y0,...` в `0..1`)
  и `ClearPoints`. Точки сохраняются в обёртке и применяются к native-узлу.
- `TNgEdit` — поле ввода: `Text`, `BackgroundColor`, шрифт, `Border`,
  `Password`, `OnChange`, `SetFocus`, `Focused`. Каретка и выделение:
  `CursorPos` (чтение/запись, индексы Unicode-символов),
  `SelStart`/`SelEnd`/`SelLength` (`SelStart`/`SelEnd` равны `-1` при
  отсутствии выделения, `SelLength = 0`), `SelectedText`,
  `SetSelection(AStart, AEnd)`, `SelectAll`,
  `CopyToClipboard`/`CutToClipboard`/`PasteFromClipboard: Boolean`
  (проверяйте результат: буфер может быть занят или запрещён для пароля).
  `Text :=` через `ngl_set_text` сбрасывает выделение и клампит каретку.
- `TNgButton` — нативный `Button`: `Caption`, `Color`, `Border`, шрифт,
  `Pressed`, `OnClick`. `LoadAsset(bsNormal|bsHover|bsPressed|bsDisabled,
  путь)` и `ConfigureAsset(...)` оставлены как совместимая обёртка над
  PNG-частями. `Pressed` задаёт нажатый вид программно (например, для группы
  кнопок); клик его не переключает, а `Enabled = False` показывает
  disabled-состояние.
- `TNgCheckBox` — `Caption`, `Checked`, `Color`, шрифт,
  `OnChange(Sender, AValue)` (0/1).
- `TNgListBox` — `Items` (строки через `#10`), `Index` (он же `ItemIndex`),
  `Color`, `Border`, шрифт, `OnChange(Sender, AValue)` (индекс или -1).
- `TNgTree` — иерархия: `AddNode(Text, ParentId = -1, Expanded = False): Integer`,
  `RemoveNode`, `ClearNodes`, `SetNodeText`, `SetExpanded`, `GetExpanded`,
  `SelectedNode`/`Index` (id узла или -1), `Color`, `Border`, шрифт,
  `OnChange(Sender, AValue)` и `OnToggle(Sender, ANodeId, AExpanded)`.
  Программный выбор разворачивает скрытых предков.
- `TNgMemo` — только отображение: `Caption`, `Color`, `Border`, шрифт,
  `AutoWrap`, `VerticalScroll`, `HorizontalScroll`, `ScrollX/Y`,
  `ScrollMaxX/Y`, `ScrollTo(X, Y)`.
- `TNgComboBox` — `Items` (строки через `#10`), `Index`/`ItemIndex`, `Color`,
  `Border`, шрифт, `OnChange(Sender, AValue)` (выбранный индекс).
- `TNgPages` — `Index`, `TabsVisible` (по умолчанию `True`), `Color`, `Border`,
  шрифт, `OnChange` и `AddPage(Caption): TNgPage`; `TNgPage.Caption`/`OnChange`,
  дети создаются с родителем-страницей. `AddPage` возвращает страницу-контейнер.
  `TabsVisible = False` скрывает полосу вкладок: выбранная страница занимает всю
  площадь `TNgPages`, выбор меняется только программно через `Index`, событий
  при переключении видимости нет.
- `TNgSlider` — `Value` 0..100, `Vertical`, `OnChange(Sender, AValue)`.
- `TNgProgressBar` — `Value` 0..100, `Vertical`, без событий.
- `TNgFlow` — раскладка детей: `Vertical`, `Autowrap`, `Border`. Размер
  вычисляется по содержимому; `Autowrap` использует явно заданный `Width`
  (горизонтальный поток) или `Height` (вертикальный) как ограничение переноса.
  Прокрутки у `TNgFlow` нет: для неё поток помещают внутрь `TNgScroll`.
- `TNgTimer` — `Interval`, `Enabled`, `OnTimer`; обслуживается циклом
  приложения.

Старый составной `TNgButton` (панель + картинка + подпись) удалён: нативный
`Button` закрывает его сценарии, включая `Pressed` и загрузку ассетов. Код,
который использовал `TNgButton` как `TNgPanel` или его scroll-методы, нужно
перевести на `TNgPanel`/`TNgScroll`; `Color`, `Border`, шрифт и события
сохранены.

Свойства, которые меняет ввод (`Checked`, `Value`, `Index`, `Pressed`),
читаются из native-состояния. Программное присваивание не генерирует
`OnChange`. Для `TNgFlow` свойства `Width`/`Height` возвращают вычисленный
размер.

## Цвета, строки и скины

Цвета — `TNgColor` (`RRGGBBAA`), функции `NgColor('#RRGGBBAA')` и
`NGRGB(r, g, b)`; alpha сохраняется. Путь к ассету — `NgAssetPath('file.png')`
(рядом с `.exe`, в `assets`). `NgMonotonicSeconds` даёт монотонное время для
расчёта `dt` в логике, `NgLastError` возвращает последнюю ошибку native-ядра
(пустая строка, если ошибки нет). Текст и имена шрифтов перед передачей в native
переводятся в UTF-8 (`UTF8Encode`), поэтому строки в системной кодировке
(например, после конкатенации с `IntToStr`) отображаются корректно.

Общие методы `TNgControl` для PNG-частей:

```pascal
if Button.LoadSkinImage(NGL_BUTTON_PART_PRESSED, NgAssetPath('pressed.png'),
  6, 6, 6, 6, 1.0) then
  Caption := IntToStr(Button.SkinImageId(NGL_BUTTON_PART_PRESSED));
Button.ClearSkinImage(NGL_BUTTON_PART_PRESSED);
```

`LoadSkinImage` загружает текстуру через кэш приложения и задаёт 9-slice;
`SetPartImage` принимает готовый id текстуры, `SkinImageId` читает id части,
`ClearSkinImage` очищает её. Номера частей — константы `NGL_*_PART_*` из
`iugl_api.pas`; неизвестная часть игнорируется native-ядром. После
`ngl_free_texture` старые id недействительны.

## События и hit-test

Нативные события приходят по handle узла; обёртка находит контрол и вызывает
его обработчик с `Sender = контрол`. `OnChange` у `CheckBox`, `ListBox`, `TNgTree` и `Slider` имеет вид
`procedure(Sender: TObject; AValue: Integer) of object`; у `TNgTree` значение —
id узла. `OnToggle` у `TNgTree` — `procedure(Sender: TObject; ANodeId: Integer;
AExpanded: Boolean) of object`. `OnScroll` у `TNgScroll` —
`procedure(Sender: TObject; AX, AY, AMaxX, AMaxY: Integer) of object`;
программный `ScrollTo` его не вызывает.
`OnMouseEnter`/`OnMouseLeave` синтезируются из `MOUSE_BORDER`. Нажатие кнопки
мыши обновляет визуальное состояние native-кнопки, `Click` приходит только при
отпускании на том же узле.

Подписи, картинки и фигуры по умолчанию «прозрачны» для мыши
(`ClickThrough`), пока им не назначен обработчик click/мыши. Это позволяет
кликать по панели под подписью или иконкой. Явное присваивание
`ClickThrough` отключает автоматический режим.

## Ограничения

- Поддерживаются Windows и Linux x86_64 (в Linux-сборке `iugl_api.pas`
  линкуется с `libiugl.so`); одно окно на процесс.
- `TNgButton` рисуется средствами iugl, а не темой LCL.
- Шрифт задаётся в единицах редактора (`font-size`), обёртка передаёт в
  native высоту `size + 2`, как редактор форм.
- `Memo` показывает многострочный текст с переносом; редактирования с
  клавиатуры и IME нет.
- Прокрутка есть у `TNgScroll`, `TNgMemo`; `TNgListBox`, `TNgTree` и
  `TNgComboBox` прокручивают строки сами. `TNgTree` не имеет клавиатурной
  навигации.
- Приложение не должно создавать контролы до `TNgApplication.Initialize`.

## Проверки

```powershell
$env:LAZARUS_DIR = 'C:\Lazarus'
powershell -ExecutionPolicy Bypass -File tools\test-iugl-pascal.ps1
```

`test-iugl-pascal.ps1` собирает `tests/smoke.pas`, затем запускает
`smoke.exe --probe`: отдельный процесс проверяет, доступны ли окно и
OpenGL 3.3, не затрагивая обёртку. При успехе скрипт кликает по кнопке в
реальном окне и проверяет снимок `build\iugl-pascal-smoke\smoke.png`.
Smoke также проверяет новые контролы, `Pressed`, скины и `Flow` внутри `Scroll`.
Недоступность графики печатается вместе с `NgLastError`; код проверки `69`
с флагом `-SkipIfGraphicsUnavailable` даёт явный `SKIP`, а без флага и при
любой ошибке самого smoke-теста проверка падает. CI передаёт этот флаг,
локальный запуск — нет.

На Linux эту же проверку выполняет `tools/test-iugl-pascal.sh` под Xvfb с
`xdotool`. Проверки кодогенерации живут в репозитории `iugl-studio`.
