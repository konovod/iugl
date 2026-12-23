# AGENTS.md

`iugl` — декларативная GUI-библиотека на OpenGL 3.3 core: нативное ядро
`nonogl.dll` на Free Pascal, Crystal-обёртка с DSL `GUI::*` и Pascal-обёртка
без LCL.

Основной источник истины по устройству, API и сборке — папка [`docs/`](docs/).
Перед изменением соответствующей подсистемы прочитайте профильный документ.

## Документация

| Документ | О чём |
| --- | --- |
| [`docs/architecture.md`](docs/architecture.md) | Устройство native-ядра и Crystal-слоя, кадровый цикл, ввод, отрисовка, ограничения. |
| [`docs/native-api.md`](docs/native-api.md) | Публичный C ABI, экспорты, расширения, ограничения. |
| [`docs/reactive-model.md`](docs/reactive-model.md) | Декларативные области `on_render`, ключи, `invalidate`, динамические свойства. |
| [`docs/controls.md`](docs/controls.md) | Контролы `Button`/`CheckBox`/`ListBox`/`Flow`/`Slider`/`ProgressBar`, прокрутка `Scroll` и PNG-скины. |
| [`docs/scroll.md`](docs/scroll.md) | Прокрутка `Scroll`, размещение `Flow` внутри неё, C ABI, Crystal DSL, ассеты. |
| [`docs/pascal-wrapper.md`](docs/pascal-wrapper.md) | Pascal-обёртка `nonogl.dll`: классы, события, проверка. |
| [`docs/build.md`](docs/build.md) | Окружение, сборка, проверки, артефакты и соседние потребители. |
| [`docs/linux.md`](docs/linux.md) | Linux-бэкенд: SDL2/GTK3/FreeType, сборка, ввод и ограничения. |

При изменении поведения обновляйте соответствующий документ в том же
изменении. Для новой темы добавляйте отдельный тематический файл в `docs/` и
поддерживайте ссылки в [`README.md`](README.md) и этом файле; не превращайте
`AGENTS.md` в энциклопедию.

## Карта репозитория

- `native/nonogl/` — ядро на Free Pascal и заголовок `include/nonogl.h`;
- `src/nonogl/` — Crystal-биндинги и DSL;
- `pascal/nonogl/` — Pascal-обёртка;
- `spec/`, `examples/` — headless-спеки и минимальные примеры;
- `tools/` — скрипты сборки и проверок;
- `docs/` — документация.

Подробная раскладка — в [`docs/architecture.md`](docs/architecture.md).

## Сборка и проверки

Требования к окружению, переменным `LAZARUS_DIR`/`MINGW_DIR` и Linux-пакетам
описаны в [`docs/build.md`](docs/build.md) и [`docs/linux.md`](docs/linux.md).
Канонические команды:

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1
powershell -ExecutionPolicy Bypass -File tools\test.ps1
powershell -ExecutionPolicy Bypass -File tools\test-examples.ps1
```

```bash
bash tools/build.sh
bash tools/test.sh
```

- `tools\build.ps1` собирает `bin\nonogl.dll` и `bin\nonogl.lib`;
  `tools/build.sh` — `bin/libnonogl.so`.
- `tools\test.ps1` / `tools/test.sh` запускают Crystal-спеки и GUI smoke-тесты.

`bin/` и `build/` — генерируемые артефакты, в git не коммитятся.

## Что важно не сломать

- При изменении публичного C ABI синхронизируйте реализацию, список экспортов
  (`native/nonogl/nonogl.lpr`), заголовок
  (`native/nonogl/include/nonogl.h`), Crystal-биндинг
  (`src/nonogl/libnonogui.cr`), при необходимости Pascal-обёртку и
  документацию.
- Платформы — Windows (Win32 + WGL + GDI) и Linux x86_64 (SDL2 + OpenGL +
  GTK3 + FreeType/Fontconfig), сторонних Crystal-shards нет; общие ограничения
  перечислены в [`docs/architecture.md`](docs/architecture.md) и
  [`docs/linux.md`](docs/linux.md).
- Скрипты в `tools/` держите в ASCII: Windows PowerShell 5.1 читает их как
  ANSI. Документацию и комментарии можно писать по-русски в UTF-8.
- Библиотеку используют соседние `iugl-studio` и `iu-pult` через публичный
  ABI/DSL/Pascal-модули — не ломайте совместимость без необходимости
  (см. [`docs/build.md`](docs/build.md)).
