# nixcfg

Декларативное описание NixOS-машин. Flakе-parts + import-tree: `modules/` собирается автоматически.

## Хосты

| Хост | Железо | Стек |
|---|---|---|
| `tecno` | ноутбук | niri (Wayland) + Noctalia/matugen, kitty |
| `forge` | Xeon E3-1231v3 / GTX 970 (Maxwell) | план: zen-ядро + nvidia legacy_580 (closed) + X11 + XFCE + podman rootless; полный план — `INSIGHTS.md` в дотфайлах (`~/hyprdev`) |

## Структура

- `modules/hosts/<host>/default.nix` — запись `flake.nixosConfigurations.<host>` (nixosSystem)
- `modules/hosts/<host>/configuration.nix` — конфиг хоста
- `modules/hosts/<host>/hardware-configuration.nix` — сгенерирован `nixos-generate-config`
- `modules/features/*.nix` — переиспользуемые фичи:
  - общие для обоих хостов: `browsers` (Firefox-политики + Chromium), `proxy` (Throne + gsettings для System Proxy),
    `cli-tools` (терминальный стек, neovim, kitty), `fonts`; база системы — `common`
  - tecno-only: `niri`, `noctalia`, `noctalia-greeter`, `luciole`
- `flake.nix` — inputs (nixpkgs-unstable, flake-parts, import-tree, wrapper-modules)

## Дисциплина

- Коммиты атомарные, **коммитить перед `nix eval`** (лениво кэширует последний коммит).
- Проверка без билда: `nix eval --raw .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath`
- Применение: `sudo nixos-rebuild switch --flake ~/nixcfg#<host>`
- Поколения: configurationLimit = 5 + gc daily `--delete-generations +5`.
- Полные грабли — скилл `nixos-rebuild-guard` и `INSIGHTS.md` в репо дотфайлов hyprdev.

## Бинарный кеш

GitHub Actions собирает `tecno` и `forge` и отправляет их замыкания в публичный
`https://leontevskii.cachix.org`. Обе машины используют его как substituter с
публичным ключом подписи в `modules/features/common.nix`; `devenv` не нужен.
На машинах отрицательный результат поиска store path в substituter хранится
5 минут (`narinfo-cache-negative-ttl`): это сокращает срок до повторного поиска
в кеше, но не останавливает уже начатую сборку из исходников. Запускайте rebuild
после успешного CI для того же коммита и `flake.lock`.
Перед запуском CI добавьте в GitHub → Settings → Secrets and variables → Actions
секрет репозитория `CACHIX_AUTH_TOKEN`: токен Cachix с правом **Write** для
кеша `leontevskii`. Значение токена не храните в репозитории. Без него workflow
останавливается до сборки. Загрузка результатов в Cachix требует успешного
завершения шагов `Push … to Cachix` и `Verify … is visible in Cachix` для обоих
хостов. Последний шаг проверяет публичный `.narinfo` корневого system closure,
а не только успешный exit code клиента `cachix`.
Адрес этой записи — `https://leontevskii.cachix.org/<store-hash>.narinfo`
(без имени пакета после хеша); её `StorePath` должен точно совпадать с результатом
сборки. Workflow запускается при изменениях `flake.nix`, `flake.lock`, `modules/**`,
`packages/**` и самого workflow; также доступен ручной запуск `workflow_dispatch`.

Если rebuild запускается сразу после CI или локальный Nix уже успел закешировать
отрицательный lookup, принудительно обновите его для этой операции:

```sh
sudo nixos-rebuild switch \
  --flake ~/nixcfg#tecno \
  --option narinfo-cache-negative-ttl 0
```

Эту же команду с опцией `0` используйте при первом применении изменения TTL:
новое значение `300` попадёт в `/etc/nix/nix.conf` только после успешного
переключения на новое поколение.

Для `forge` замените `#tecno` на `#forge`. Перед переключением можно проверить
план без сборки:

```sh
nix build \
  .#nixosConfigurations.tecno.config.system.build.toplevel \
  --dry-run \
  --option narinfo-cache-negative-ttl 0
```

## Firefox и прокси

- В `browsers.nix` только приватность и прокси; расширения, профиль, UI и группы вкладок настраиваются в самом браузере.
- Прокси системный (`network.proxy.type = 5`): активен, только пока в Throne включён System Proxy
  (пишет в gsettings `org.gnome.system.proxy`, поэтому модуль `proxy` ставит glib и схемы).
- `proxy.nix` также подменяет DNS через `networking.resolvconf.extraConfig` (`name_servers`:
  1.1.1.1, 77.88.8.8; DHCP-серверы роутера `192.168.*` и `fe80::*` в `name_server_blacklist`):
  DNS роутера отдаёт NXDOMAIN для `youtube.com`, а Throne TUN обходит приватные диапазоны
  и не перехватывает запросы к `192.168.1.1`. Без этого ytm-rs (режим прокси `system`,
  без `HTTPS_PROXY`) падает с `dns error: Name or service not known`. `networkmanager.insertNameservers`
  не подходит: его dispatcher-скрипт правит resolv.conf до того, как NM перезапишет его сам.

## Файловый менеджер и диалоги файлов (tecno)

- `modules/features/luciole.nix` устанавливает Luciole из официального flake:
  папки (`inode/directory`), «Показать в папке» (`org.freedesktop.FileManager1`)
  и FileChooser (`luciole;gtk`). GNOME-портал отвечает за демонстрацию экрана и
  скриншоты. Nautilus отключён через `programs.niri.useNautilus = false`.
- Luciole открывает корзину и сетевые папки через GVfs, диски — через UDisks2.
  При выборе носителя в боковой панели Luciole монтирует его; фонового
  автомонтирования из `thunar-volman` больше нет.
- Для Qt-приложений, включая Telegram, в `~/.config/qt6ct/qt6ct.conf` нужно
  `standard_dialogs=xdgdesktopportal` в секции `[Appearance]`. Это пользовательский
  файл, не управляемый NixOS: настройка сохраняет тему qt6ct/Noctalia, но отдаёт
  выбор файлов порталу. После изменения полностью перезапустить Telegram.
- Форма виджетов (кнопки, чекбоксы, диалоги) — не Fusion и не Breeze, а Kvantum:
  пакет `kdePackages.qtstyleplugin-kvantum`, в qt6ct `style=kvantum`, активная
  тема `~/.config/Kvantum/kvantum.kvconfig` → `Noctalia`. SVG и геометрию даёт
  `~/.config/Kvantum/Noctalia/` (форк KvGnomeDark, ближе к Adwaita), цвета
  переписывает шаблон Noctalia `config/noctalia/community-templates/kvantum`
  в hyprdev. `QT_STYLE_OVERRIDE` не задавать — он обходит qt6ct. После смены
  стиля перезапустить Qt-приложения.
- После применения NixOS-конфига перезайти в сессию. Пользовательские
  `~/.config/mimeapps.list` и `~/.config/xdg-desktop-portal/niri-portals.conf`
  имеют приоритет над настройками NixOS.

## Greeter (tecno): история и уроки

Сейчас: штатный `services.displayManager.noctalia-greeter` из nixpkgs (`modules/features/noctalia-greeter.nix`).
Путь: tuigreet → noctalia-greeter → mdgreet → regreet → снова noctalia-greeter.
Из regreet вернулись на noctalia-greeter, потому что в regreet периодически не работал ввод
(мышь/клавиатура), а причину найти не удалось.

Что узнали:

- **Greeter — это стек, а не приложение**: greetd → компоновщик → GTK/Slint-приложение. Каждый слой
  может сломаться. У noctalia-greeter компоновщик свой и встроенный, у regreet/mdgreet мы сами
  собирали обвязку (niri-конфиг, `dbus-run-session`, `swaybg`, `systemd-cat`, `plymouth --retain-splash`)
  — лишние слои без выгоды.
- **Предпочитать штатный модуль nixpkgs** собственной обвязке. Всё, что мы дописывали вокруг
  greeter-а, — дополнительные точки отказа.
- **Прерывистый баг ввода не ловится постфактум.** В «хороших» и «плохих» загрузках логи niri и
  regreet совпадали построчно, ошибок ввода (libseat/libinput) не было. Если баг повторится у
  другого greeter-а, диагностику (`niri msg event-stream` в журнал, debug-логи) надо включать
  заранее, а не после сбоя. Не включать `WAYLAND_DEBUG` — в журнал попадут нажатия клавиш, в
  том числе пароль.
- **Проверять вид до перезагрузки**: `regreet --demo` с `XDG_CONFIG_HOME` на пустой каталог
  (иначе GTK подхватит `~/.config/gtk-4.0`) и скриншот через `grim`. Демо не проверяет ввод,
  автоматический вход и поведение при реальном старте — только внешний вид.
- **Greeter-пользователь не читает `$HOME`.** Всё нужное ему (обои, палитра) должно лежать в
  `/nix/store` или в `/var/lib/...`. Для «живых» файлов вне стора мы делали хук Noctalia +
  `tmpfiles`, но если greeter умеет синхронизацию сам (Noctalia Greeter: Settings → Security →
  Auto-Sync Greeter + `passwordlessSyncUsers`), этот хук не нужен.
- **Input на собственном nixpkgs автора** (так было с mdgreet) выбивает пакет из бинарного кэша
  и приводит к сборке Rust из исходников. Без кэша автора такие inputs не брать.
- **Страховка при смене greeter-а**: применять через `boot`, не `switch`; в загрузчике
  остаётся предыдущее поколение; на случай неработающего greeter-а — `Ctrl+Alt+F2` и вход с TTY.
- **Не заявлять «готово» по проверке в демо.** Greeter реально проверяется только перезагрузкой.
- **Если regreet когда-нибудь вернётся**: в `regreet --demo` верстка Material-стиля делается только
  CSS-ом поверх GTK (размытие фона на нескольких мониторах не работает, заранее размытые обои
  лежат в одном файле для `swaybg`); коммиты `ea61bdc`, `126a26a`, `750cdab` в истории.

## Связанные репозитории

- **hyprdev** (`~/hyprdev`) — дотфайлы (user-уровень, симлинки в ~/.config). WM-агностичная часть (nvim, zsh, yazi, starship, fastfetch, eza, kitty, opencode) общая для обоих хостов; niri/noctalia — только tecno. Репо-база знаний — `INSIGHTS.md`.
