# module: example

Шаблон модуля.

1. Скопируйте папку:

```bash
cp -r templates/module modules/example
```

2. Заполните `module.conf` (имя и описание).
3. Положите файлы:
   - `bin/<tool>` — CLI, если нужен;
   - `agents/<namespace>/<name>.md` — агент;
   - `commands/<namespace>/<name>.md` — команда.
4. Отредактируйте `install.sh`: раскомментируйте нужные `link_or_copy`, добавьте установку зависимостей и конфиг.
5. Установите:

```bash
./install.sh example
```

Правило: всё, что специфично для проекта, остаётся внутри `modules/example/`. Корневой `install.sh` трогать не нужно.
