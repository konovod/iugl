# Pascal-обёртка nonogl

`pascal/nonogl/` — библиотека исходников Free Pascal для приложений на
`nonogl` без LCL (Windows — `nonogl.dll`, Linux — `libnonogl.so`). Она
повторяет идею Crystal-слоя `src/nonogl/`, но живёт в том же процессе, что и
приложение, и вызывает C ABI напрямую.

```text
pascal/nonogl/
  nonogl_api.pas        внешние объявления ngl_* и запись события
  nonogl_ui.pas         ООП-обёртка: приложение, контролы, события, таймеры
  tests/smoke.pas       дымовой пример с окном, вводом, кнопкой и снимком
```

Генератор `studio.exe --generate` по умолчанию копирует `nonogl_api.pas` и
`nonogl_ui.pas` в папку проекта, поэтому сгенерированное приложение
самодостаточно. Рядом с `.exe` нужны только `nonogl.dll` и каталог `assets`.

## Запуск

```pascal
uses SysUtils, nonogl_ui, uMainForm, uMainLogic;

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
`CLOSE_REQUEST`. Один экземпляр приложения на процесс; многоконность nonogl не
поддерживает.

## Классы

- `TNgControl` — общий предок. Геометрия (`Left/Top/Width/Height`,
  `SetBounds`), `Visible`, `Enabled`, `ClickThrough`, `BringToFront`,
  события `OnClick`, `OnMouseEnter`, `OnMouseLeave`, `OnMouseDown`,
  `OnMouseUp`, `Tag`, `Invalidate` (no-op: nonogl перерисовывает кадр целиком).
  Владеет дочерними объектами и освобождает их вместе с собой.
- `TNgPanel` — панель-контейнер: `Color` (`#RRGGBBAA`), `Border`,
  `ClipChildren`. Свойства прокрутки `TNgPanel` теперь не действуют: прокрутка
  есть только у `Scroll`/`Flow` (см. ниже).
- `TNgForm` — корневая панель приложения; добавляет `OnKeyDown`, `OnClose`,
  `Close`. Клавиши приходят в активную форму, включая Enter/Esc и
  функциональные.
- `TNgLabel` — подпись: `Caption`, `FontName`, `FontSize` (в единицах
  редактора), `FontColor`, `Bold`, `HAlign`/`VAlign`.
- `TNgImage` — картинка: `LoadAsset`, `Configure` (растяжение, 9-slice,
  логический и исходный размеры). Текстуры кэшируются приложением.
- `TNgShape` — фигура: конструктор `TNgShape.Create(Parent, 'ellipse')`,
  `FillColor`, `PenColor`, `PenWidth`.
- `TNgEdit` — поле ввода: `Text`, `BackgroundColor`, шрифт, `Border`,
  `Password`, `OnChange`, `SetFocus`, `Focused`.
- `TNgButton` — составная кнопка (панель + картинка фона + подпись):
  `Caption`, шрифт, `Color`, `Enabled`, `Pressed`, `OnClick`. Ассеты
  состояний задаются через `LoadAsset(bsNormal|bsPressed|bsDisabled, путь)` и
  `ConfigureAsset(...)`; при отсутствии ассета состояния берётся обычный, при
  отсутствии обычного — цвет фона.
- `TNgTimer` — `Interval`, `Enabled`, `OnTimer`; обслуживается циклом
  приложения.

Добавлены `Button`, `CheckBox`, `ListBox`, `Flow`, `Slider`, `ProgressBar`,
`Scroll` и PNG-скины (`set_skin_image`/`ngl_set_part_image`); `Panel` больше
не прокручивается. Новые native-контролы доступны из Pascal через сырой ABI
(`nonogl_api.pas`: `ngl_create_button`, `ngl_create_checkbox`,
`ngl_create_listbox`, `ngl_create_flow`, `ngl_create_slider`,
`ngl_create_progressbar`, `ngl_create_scroll`, `ngl_set_part_image` и т.д.) и
описаны в [`controls.md`](controls.md). OOP-классов для них в `nonogl_ui.pas`
пока нет; существующий `TNgButton` остаётся составным, а свойства прокрутки
`TNgPanel` (`VerticalScroll`/`HorizontalScroll`) теперь не действуют, т.к.
прокрутка есть только у `Scroll`/`Flow`. Подробности API — в
[`controls.md`](controls.md) и [`scroll.md`](scroll.md).

Цвета — `TNgColor` (`RRGGBBAA`), функции `NgColor('#RRGGBBAA')` и
`NGRGB(r, g, b)`; alpha сохраняется. Путь к ассету — `NgAssetPath('file.png')`
(рядом с `.exe`, в `assets`). `NgMonotonicSeconds` даёт монотонное время для
расчёта `dt` в логике, `NgLastError` возвращает последнюю ошибку native-ядра
(пустая строка, если ошибки нет). Текст и имена шрифтов перед передачей в native
переводятся в UTF-8 (`UTF8Encode`), поэтому строки в системной кодировке
(например, после конкатенации с `IntToStr`) отображаются корректно.

## События и hit-test

Нативные события приходят по handle узла; обёртка находит контрол и вызывает
его обработчик с `Sender = контрол`. `OnMouseEnter`/`OnMouseLeave`
синтезируются из `MOUSE_BORDER`. Нажатие кнопки мыши обновляет визуальное
состояние `TNgButton`, `Click` приходит только при отпускании на том же узле.

Подписи, картинки и фигуры по умолчанию «прозрачны» для мыши
(`ClickThrough`), пока им не назначен обработчик click/мыши. Это позволяет
кликать по панели под подписью или иконкой. Явное присваивание
`ClickThrough` отключает автоматический режим.

## Ограничения

- Поддерживаются Windows и Linux x86_64 (в Linux-сборке `nonogl_api.pas`
  линкуется с `libnonogl.so`); одно окно на процесс.
- `TNgButton` рисуется средствами nonogl, а не темой LCL.
- Шрифт задаётся в единицах редактора (`font-size`), обёртка передаёт в
  native высоту `size + 2`, как редактор форм.
- Текст однострочный; переносов и IME нет (ограничения nonogl).
- Приложение не должно создавать контролы до `TNgApplication.Initialize`.

## Проверки

```powershell
$env:LAZARUS_DIR = 'C:\Lazarus'
powershell -ExecutionPolicy Bypass -File tools\test-nonogl-pascal.ps1
```

`test-nonogl-pascal.ps1` собирает `tests/smoke.pas`, затем запускает
`smoke.exe --probe`: отдельный процесс проверяет, доступны ли окно и
OpenGL 3.3, не затрагивая обёртку. При успехе скрипт кликает по кнопке в
реальном окне и проверяет снимок `build\nonogl-pascal-smoke\smoke.png`.
Недоступность графики печатается вместе с `NgLastError`; код проверки `69`
с флагом `-SkipIfGraphicsUnavailable` даёт явный `SKIP`, а без флага и при
любой ошибке самого smoke-теста проверка падает. CI передаёт этот флаг,
локальный запуск — нет.

На Linux эту же проверку выполняет `tools/test-nonogl-pascal.sh` под Xvfb с
`xdotool`. Проверки кодогенерации живут в репозитории `iugl-studio`.
