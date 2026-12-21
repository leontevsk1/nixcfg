# Rio vs WezTerm vs Kitty: проба на tecno

> **T2, 2026-12-20: проба отменена, пользователь остаётся на Kitty.**
> Rio удалён из отдельного профиля и PATH, его profile roots удалены; исходный
> `~/.config/rio/config.toml` восстановлен из backup с проверкой SHA-256.
> Добавленная строка `pkgs.rio` убрана. Ниже сохранён исторический отчёт T1:
> раздел запуска описывает прежнее состояние, а не текущую установку.
> Исходники профиля и диагностические материалы сохранены. Кэш `~/.cache/rio`
> сохранён (принадлежность всей пробы не доказана). Уже включённый до T1 шаблон
> Noctalia не менялся; theme-файл, впервые созданный для T1 и управляемый этим
> шаблоном, сохранён, чтобы не затронуть последующие обновления Noctalia.
> Тестовый out-link WezTerm удалён.
> Nix store физически не очищался, общие профили/системное поколение не менялись.

Проверено 2026-12-20, NixOS, Niri/Wayland. Приоритет: простота Alacritty,
KGP, лигатуры и сглаживание. Вкладки, split и встроенный мультиплексор
**не считаются преимуществами**: эту работу уже выполняет Herdr.

## Вывод

**Kitty пока оставить основным; Rio оставить установленным для пробы.** Rio
близок по форме к желаемому простому терминалу, умеет лигатуры и обычные
KGP-картинки. Но локальный Unicode-placeholder тест напрямую не отобразил
изображение. Через Herdr картинка появилась после явной передачи pixel size,
без неё icat завершался ошибкой. Это существеннее отсутствия/наличия вкладок.
WezTerm не даёт явного выигрыша под эти приоритеты: хорошая настройка шрифтов,
но больше конфигурационной поверхности и в том же тесте графические артефакты.
Это вывод для проверенных сборок, не утверждение о любой будущей версии.

## Версии и происхождение

Root input nixpkgs из `flake.lock`: `23bf3288d87fd6d46b0f2ef6e7050b770839f5d6`.

| Терминал | Фактическая версия | Источник конфигурационных особенностей |
|---|---|---|
| Rio | 0.5.32 | [исходники v0.5.32](https://github.com/raphamorim/rio/tree/v0.5.32) |
| WezTerm | 0-unstable-2026-12-10 | [01821526971234923bc13a67bb3296556b56260f](https://github.com/wezterm/wezterm/tree/01821526971234923bc13a67bb3296556b56260f) |
| Kitty | 0.51.1 | [KGP](https://sw.kovidgoyal.net/kitty/graphics-protocol/), [настройки](https://sw.kovidgoyal.net/kitty/conf/) |

Herdr 0.9.5, Neovim 0.13, Yazi 26.9.1. Rio установлен отдельным постоянным
профилем, WezTerm получен из того же pinned nixpkgs только для теста.
Системный switch, commit/push, обновление lock не выполнялись.

## Сравнение по нужным свойствам

| Свойство | Rio | WezTerm | Kitty |
|---|---|---|---|
| Минимальный рабочий профиль | TOML, вкладки выключены, event-driven Vulkan | Lua; можно скрыть вкладки и не использовать mux | Текущий рабочий текстовый конфиг |
| Кириллица и лигатуры | Видны на локальном снимке | Видны на локальном снимке | Видны на локальном снимке |
| Сглаживание / шрифты | Sugarloaf/Swash на Linux, hinting; нет эквивалента Kitty `text_composition_strategy` | HarfBuzz/FreeType, отдельные параметры растеризации | Уже настроенный `text_composition_strategy 0.5 0.5` |
| Обычный KGP: query, загрузка RGB, placement | OK, прямо и через Herdr | Картинка видна прямо и через Herdr; прямой upload не ответил ACK в пределах 2 s | OK, прямо и через Herdr |
| `kitten icat --unicode-placeholder` | Напрямую пусто; через Herdr с явным window-size картинка есть, автоматический размер не прошёл | Напрямую изображение вне ожидаемого placement + видимые placeholder-глифы; через Herdr картинка есть, но есть и лишний фрагмент | Картинка в ожидаемом placement, прямо и через Herdr |
| Иконки Herdr | Перенесены явные symbol-map; проверены после исправления границ | Временный тестовый профиль без специальных Herdr maps: другая подстановка PUA, не отсутствие поддержки fallback | Текущие явные symbol maps, корректный результат |
| Совместимость с рабочим набором | Herdr и базовые Neovim/Yazi smoke прошли; OpenCode/preview требуют ручной проверки | Проверен Herdr и тестовое изображение, не полный пользовательский профиль | Текущая рабочая среда; KGP-тест — контрольный образец |
| Отзывчивость | Не измерялась | Не измерялась | Не измерялась |

Все три умеют сглаженный текст; одинаковые семейство и физический размер не
гарантируют одинаковые толщину, межстрочный интервал и растеризацию. Hinting не
является заменой antialiasing. Здесь нет измерений input latency, FPS, CPU/RAM,
энергопотребления или скорости запуска: ранжировать их по этим пунктам нельзя.

В этой сборке WezTerm `enable_kitty_graphics` **включён по умолчанию**
([config.rs](https://github.com/wezterm/wezterm/blob/01821526971234923bc13a67bb3296556b56260f/config/src/config.rs)).
Общее утверждение «WezTerm требует opt-in KGP» для неё неверно.
Успешный KGP query сам по себе не доказывает полноту протокола.

## Что перенесено из Kitty в Rio

Конфиг: `~/hyprdev/config/rio/config.toml`, symlink
`~/.config/rio/config.toml`. Оригинальный файл сохранён как
`~/.config/rio/config.toml.before-rio-trial`.

- JetBrainsMono Nerd Font, лигатуры `calt`/`liga`, hinting.
  Rio `16 px` ≈ Kitty `12 pt` при 96 DPI; буквальное `12` было заметно мельче.
- Herdr Agent Icons Max и отдельный MiMo. В Rio 0.5.32 `end` в symbol-map
  **exclusive**, в Kitty граница inclusive; диапазоны преобразованы.
- Zsh login shell, beam cursor, отсутствие декораций/прозрачности/звонка,
  отступ 5, навигация Plain без встроенных split.
- Тема `noctalia`; её исходные цвета взяты из текущей Kitty-палитры.
  Community template Rio уже был включён в Noctalia и пишет
  `~/.config/rio/themes/noctalia.toml`; настройки Noctalia не менялись.
- Copy/paste, Super+Shift+V → Ctrl+V, изменение/сброс размера, Shift+PageUp/Down.
  В этой версии модификатор называется `control`, не `ctrl`.
- Ctrl+Shift+E — только приближение `ClearHistory`, **не** Kitty
  `clear_terminal to_cursor_scroll active`. Очистка отличается.

Не перенесены Kitty-specific watcher, remote-control и точная растеризация.
Live reload темы и все клавиши физическим вводом не проверены.

## Фактическая проверка и пределы

На всех трёх запускался один Python TTY probe: KGP query, прямой base64 RGB
upload + placement, затем `kitten icat` с `--transfer-mode=stream`,
`--passthrough=none`, `--unicode-placeholder`. Снимки после установления кадра,
не только exit code. Для Rio повторено с фиксированными window-size и image-id,
чтобы отделить ошибку определения pixel size от отображения placeholders.

Через Herdr использовались только созданные для теста именованные сессии
`rio-trial-rio`, `rio-trial-kitty`, `rio-trial-wezterm`, без агентов/плагинов.
Они остановлены и удалены; пользовательская `default` не перезапускалась.
Первый icat через Rio+Herdr отказал с «Terminal does not support reporting screen
sizes in pixels»; с `--use-window-size=90,45,900,990 --image-id=100` через Herdr
картинка отобразилась. Вероятно, помогает обработка изображений самим Herdr;
это не доказательство нативной поддержки Rio. Обход фиксированным размером не
даёт основания считать автоматическое определение размеров рабочим.
Напрямую тот же placeholder-тест не прошёл.

Rio Neovim `-u NONE --noplugin -i NONE`: запуск UI, запись и чтение кириллицы,
операторов и MiMo — exit 0, UTF-8 roundtrip OK. Yazi с текущим конфигом: запуск
в PTY, alternate screen, выход `q` — exit 0. Это **не** полная проверка
Neovim-плагинов/image.nvim или image preview Yazi. Placeholder-тест не заменяет
проверку конкретного backend image.nvim: делать вывод «image.nvim точно сломан»
по нему нельзя, но бесшовную совместимость обещать тоже нельзя.

Не проверены: живой OpenCode UI в Rio, физический ввод RU/EN, IME, clipboard
copy/paste биндами, длительная прокрутка/resize и рендер изображений конкретными
Neovim/Yazi плагинами. Clipboard снимков сохранялся и восстанавливался.
Локальные результаты/снимки/пробы находятся в `~/hyprdev/.agent/work/`;
это диагностические черновики, не часть воспроизводимого Nix build.

Проверки изменений: Nix syntax parse, TOML parse, ссылки/версии, GUI запуск,
`git diff --check`. Полный `nix eval`/rebuild не запускался: по локальному guard
сначала нужен commit, а разрешения на commit нет. Это не полная проверка NixOS.

## Запуск пробы

```sh
rio
rio -e herdr
rio -e yazi
rio -e nvim
```

`rio -e herdr` подключится к обычной Herdr-сессии; запускать это самому при
ручной пробе. `TERMINAL=kitty`, Mod+T и Mod+Return в Niri не менялись.
`pkgs.rio` добавлен в `modules/features/cli-tools.nix`, но в системное поколение
не применён. Сейчас `rio` доступен через `~/.local/bin/rio` и отдельный профиль
`~/.local/state/nix/profiles/rio-trial`. Поэтому проба переживает закрытие shell.

## Откат только этой пробы

Сначала закрыть свои тестовые окна Rio. Следующие команды — **инструкция**, не
выполненный откат. Если ссылки/файлы с момента пробы менялись, сначала проверить их.

```sh
# Удалять только если это всё ещё созданные здесь symlinks:
readlink ~/.local/bin/rio
readlink ~/.config/rio/config.toml
unlink ~/.local/bin/rio
unlink ~/.config/rio/config.toml
mv ~/.config/rio/config.toml.before-rio-trial ~/.config/rio/config.toml
nix profile remove --profile ~/.local/state/nix/profiles/rio-trial rio
```

Из `modules/features/cli-tools.nix` убрать только добавленную строку `rio`, не
сбрасывать весь файл. Новый `~/hyprdev/config/rio/` можно оставить как пример.
`~/.config/rio/themes/noctalia.toml` можно оставить: он принадлежит уже включённой
интеграции Noctalia. Пользовательские Kitty/Niri/Noctalia файлы отката не требуют.
Никаких `git reset`, переключения поколения и удаления общего Nix profile.
