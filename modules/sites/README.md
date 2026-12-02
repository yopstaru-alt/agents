# module: sites

Hugo-сайты `rnbo.space` и `c-t.space`.

## Что ставит

- `site-sync` → `~/.local/bin/site-sync`
- агент `site/sync` → `~/.config/opencode/agents/site/sync.md`
- команды `/site/sync`, `/site/status`, `/site/publish`
- навык `typography-validation` → `~/.config/opencode/skills/typography-validation/`
- конфиг `~/.config/site-sync/config` (если ещё нет)
- клоны в `~/sites/` (если ещё нет)
- по желанию — таймер каждые 15 минут

## Использование

```bash
~/.local/bin/site-sync status
~/.local/bin/site-sync pull
~/.local/bin/site-sync publish "что изменил"
~/.local/bin/site-sync doctor
```

В OpenCode: `/site/sync`, `/site/status`, `/site/publish "сообщение"`.

## Синхронизация

GitHub — источник истины. Таймер по умолчанию выключен: синхронизация запускается вручную в начале работы. Включить:

```bash
../../install.sh --timer sites
```

Тогда модуль поставит launchd (macOS) или cron (Linux) с `pull --quiet`. Коммитов и пушей таймер не делает.

## Конфиг

`~/.config/site-sync/config`:

```bash
SITES_ROOT="$HOME/sites"
PROJECTS=(rnbo-space c-t-space)
HUGO_BIN="/opt/homebrew/bin/hugo"
NOTIFY=1
STATE_DIR="$HOME/.local/state/site-sync"
```

Отчёты: `~/.local/state/site-sync/last-report.txt`, лог: `sync.log`.
