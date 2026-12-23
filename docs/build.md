# Сборка и проверки iugl

## Требования

| Компонент | Версия/путь |
| --- | --- |
| Windows | 11 x64, DPI 96 |
| Crystal | 1.22.3, `x86_64-pc-windows-msvc` |
| Free Pascal | 3.2.2, `x86_64-win64` (RTL/FCL, без LCL); `LAZARUS_DIR` или `fpc.exe` в `PATH` |
| OpenGL | 3.3 core (WGL, `opengl32.dll`) |
| Импорт-библиотека | `gendef.exe` + `dlltool.exe` из mingw (`MINGW_DIR`) или MSVC `lib.exe` |
| Сторонние shards | нет |

## Сборка

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1
```

`tools\build.ps1` вызывает `tools\build-native.ps1`:

1. FPC собирает `native\nonogl\nonogl.lpr` в `bin\nonogl.dll`.
2. `gendef` + `dlltool` (или `lib.exe`) создают `bin\nonogl.lib`.

## Проверки

```powershell
powershell -ExecutionPolicy Bypass -File tools\test.ps1
powershell -ExecutionPolicy Bypass -File tools\test-examples.ps1
```

| Команда | Что проверяет |
| --- | --- |
| `tools\test-crystal.ps1` | Headless Crystal-спеки: реактивная сверка дерева, ключи, `Edit`, `invalidate`, скролл. |
| `tools\test-nonogl-pascal.ps1` | Собирает `pascal/nonogl/tests/smoke.pas`, кликает по кнопке и проверяет снимок. |
| `tools\test-examples.ps1` | Собирает минимальные примеры `examples/crystal/hello.cr` и `examples/pascal/hello.pas`. |

## Артефакты

`bin\nonogl.dll`, `bin\nonogl.lib` и `build\` — результаты сборки, в git не
коммитятся.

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
