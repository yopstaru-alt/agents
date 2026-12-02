# agents

Монорепозиторий агентов и инструментов OpenCode. Корень — **только диспетчер**: здесь нет логики конкретного проекта.

## Структура

```
agents/
  install.sh              # диспетчер: список модулей и запуск их install.sh
  lib/common.sh           # общие функции (symlink, backup, say/die)
  modules/
    sites/                # всё про rnbo.space и c-t.space
      module.conf
      install.sh
      bin/site-sync
      agents/site/sync.md
      commands/site/*.md
      skills/typography-validation/   # навык «Валидация типографики»
      README.md
  templates/module/       # заготовка нового модуля
```

Правило: если что-то знает про Hugo, rnbo.space, git-remote или сервер — это живёт в `modules/sites/`, а не в корне.

## install.sh (корневой)

Корневой скрипт ничего не устанавливает сам — только находит модули и вызывает их `install.sh`.

```bash
./install.sh --list          # список модулей
./install.sh sites           # установить только сайты
./install.sh all             # все модули
./install.sh --copy sites    # копировать файлы вместо симлинков
./install.sh --timer sites   # разрешить модулю поставить таймер
```

Без аргументов печатает справку и список модулей, ничего не меняя.

## Свои агенты vs встроенные

- Встроенные (`build`, `plan`, `general`, `explore`) скомпилированы в OpenCode и **не лежат файлами** в `~/.config/opencode/agents`.
- Всё, что лежит в `~/.config/opencode/agents/` — ваше. Модуль ставит туда симлинки из этого репозитория.
- Вложенные пути задают пространство имён:
  - `agents/site/sync.md` → агент `site/sync`;
  - `commands/site/sync.md` → команда `/site/sync`.

Проверка:

```bash
opencode agent list          # site/sync, build, plan, general, explore
ls ~/.config/opencode/agents # только site/
```

## Новый модуль

```bash
cp -r templates/module modules/cms
# отредактировать module.conf, install.sh, agents/, commands/
./install.sh cms
```

Модуль сам решает, что ему нужно: бинарник, конфиг, зависимости, таймер. Корень об этом не знает.

## Установка на новой машине

```bash
git clone https://github.com/yopstaru-alt/agents.git ~/agents
~/agents/install.sh sites
```

Секретов в репозитории нет. SSH-ключи добавляются вручную на каждой машине.

## Безопасность по умолчанию

- агенты-наблюдатели не могут редактировать файлы (`edit: deny`);
- shell разрешён только для конкретных инструментов (`*site-sync*`), остальное — `ask`;
- таймеры выключены, пока не передан `--timer`;
- публикация — только по явной команде.
