# Codex Workflow Cheatsheet

Короткая карта выбора инструментов. Установка, структура репозитория и синхронизация описаны в [`README.md`](../README.md).

## Базовое правило

Обычно достаточно:

```text
1 process skill + 1 domain skill
```

Добавляй ещё один skill только для отдельного риска, который не покрывает уже выбранный workflow.

## Маршрутизация задач

| Задача | Основной инструмент | Когда добавить ещё один слой |
| --- | --- | --- |
| Открытый дизайн или новое поведение | `superpowers:brainstorming` | Когда требования или интерфейс ещё не определены |
| Многошаговая реализация | `superpowers:writing-plans` | Когда план заметно снижает риск переделки |
| Обычный баг | `debugging-quality` | `superpowers:systematic-debugging` для сложной или плавающей причины |
| React/Vite/Expo контекст | `repo-context` | Затем только релевантный Vercel или TanStack skill |
| JS/TS код и рефакторинг | `js-ts-quality` | `code-health-tools` только для Knip, jscpd и cleanup evidence |
| Query, mutation, cache, form, state | `state-data-quality` | Matching TanStack skill при работе с TanStack |
| Архитектура | `architecture-review` | `architect-review` только для отдельного bounded review |
| Code review | `code-review` | `superpowers:requesting-code-review` для существенного независимого прохода |
| Проверка результата | `verification-profile` | Второй verification workflow по умолчанию не нужен |
| Security scan | matching `codex-security` skill | Только для явно заданного security scope |
| Документация | inline | `documentation-expert` или `api-documenter` при явном делегировании |
| CTO / leadership | `cto-advisor` | Без implementation workflow, если код не меняется |

## CodeGraph или `rg`

Если в репозитории есть `.codegraph/`:

- CodeGraph: «как запрос проходит от route до API?», «кто владеет этим состоянием?», «что затронет изменение символа?»;
- `rg`: точная строка, config key, текст документации, имя файла или локальная проверка.

Результат CodeGraph считается уже прочитанным. Повторная проверка нужна только при stale-warning, только что изменённом файле или явном пробеле в ответе.

Если `.codegraph/` отсутствует, используй обычный поиск. Не запускай `codegraph init` без явного решения пользователя.

## Короткие триггеры

### Архитектура

```text
Используй architecture-review и предложи минимальную декомпозицию с trade-offs.
```

### Отладка

```text
Используй debugging-quality: сначала проследи причину, затем предложи минимальный fix.
```

### State и data ownership

```text
Используй state-data-quality и определи владельца server, client, form и derived state.
```

### Code health

```text
Используй code-health-tools и проверь вывод Knip/jscpd по реальным runtime entrypoints.
```

### Code review

```text
Используй code-review и верни только конкретные findings, отсортированные по риску.
```

### React и TanStack

```text
Сначала используй repo-context, затем подключи только matching Vercel или TanStack skill.
```

### Простота кода

```text
Используй js-ts-quality.

Сначала опиши основной flow простыми словами. Затем напиши самую простую корректную реализацию:
- понятные доменные имена;
- линейный основной путь;
- минимум переходов между файлами и helpers;
- комментарии объясняют только причины и ограничения;
- существующие контракты, lifecycle, concurrency и обработку ошибок сохраняй.
- подходящие фабрики и другие абстракции предлагай как альтернативы с условием, когда они оправданы; без текущей необходимости не внедряй.

После покажи точку входа, основной путь и объясни, зачем нужна оставшаяся сложность.
```

### Security

```text
Используй matching codex-security workflow для этого явно ограниченного security scope.
```

### Документация

```text
Подготовь документацию inline; делегируй отдельному agent только независимый bounded draft.
```

### Leadership

```text
Используй cto-advisor и сформулируй решение, риски и trade-offs для команды и бизнеса.
```

## Проверка перед завершением

- Выбери минимальную доказательную проверку через `verification-profile`.
- Не добавляй тест автоматически.
- Если без нового теста рискованное поведение нельзя проверить, сначала запроси разрешение.
- Не заявляй о завершении без свежего результата команды.
