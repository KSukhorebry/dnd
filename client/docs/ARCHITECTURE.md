# Архитектура клиента DnD

## Общие хелперы и компоненты (рефакторинг 2025)

- **BaseScreen** — базовый класс экранов (scripts/BaseScreen.gd). Обрабатывает F11 в _input.
- **LoaderOverlay** — оверлей «Загрузка…» (scripts/LoaderOverlay.gd). `dismiss()` для скрытия.
- **FullscreenButton** — сцена scenes/ui/FullscreenButton.tscn. Кнопка ⛶ + F11.
- **Api.parse_json(body)** — парсинг JSON из тела ответа
- **Api.network_error_message(result)** — сообщение об ошибке сети

---

## Текущее состояние

```
client/
├── autoload/          # Api, Auth, Boot, AppTheme
├── data/              # races, stats, skills, feats, derived_stats, skill_formulas
├── scenes/
│   ├── character/     # CharacterSelect, CharacterCreate
│   ├── world/         # WorldSelect, WorldCreate
│   ├── ui/            # FullscreenButton
│   ├── Login.tscn     # точка входа
│   └── Game.tscn      # сцена игры (заглушка)
├── scripts/           # BaseScreen, LoaderOverlay, SkillHintCircle
└── project.godot
```

**Проблемы:**
- `CharacterCreate.gd` ~540 строк: данные + валидация + UI + стили
- Цвета и стили дублируются в Login, CharacterSelect, CharacterCreate
- Игровые правила (расы, статы, навыки) захардкожены в UI-скрипте
- `_toggle_fullscreen` копипаста во всех сценах
- Нет переиспользуемых UI-компонентов

---

## Предлагаемая структура

```
client/
├── autoload/
│   ├── Api.gd
│   ├── Auth.gd
│   ├── Boot.gd
│   └── Theme.gd          # Autoload "AppTheme": цвета, хелперы стилей
├── data/
│   ├── races.gd          # Константы рас, лимиты статов
│   ├── stats.gd          # Ключи и имена характеристик
│   └── skills.gd         # Категории, навыки, грейды
├── scenes/
│   ├── ui/               # Переиспользуемые компоненты
│   │   └── FullscreenButton.tscn (+ .gd)  ✓
│   ├── character/     # CharacterSelect, CharacterCreate
│   ├── world/         # WorldSelect, WorldCreate
│   ├── ui/            # FullscreenButton
│   ├── Login.tscn     # точка входа
│   └── Game.tscn      # сцена игры (заглушка)
├── scripts/
│   └── SkillHintCircle.gd          # Иконка подсказки формулы навыка
└── project.godot
```

---

## Слои

### 1. data/ — игровые данные (статичные)

- `races.gd`: `RACE_HUMAN`, `RACE_DWARF`, `get_stat_limits(race)`
- `stats.gd`: `STAT_KEYS`, `STAT_NAMES`, `STAT_NODE_NAMES`, `TOTAL_MAX`, `STAT_MIN`
- `skills.gd`: `SKILLS_BY_CATEGORY`, `PROFICIENCY_*`, `DEFAULT_SKILL_BASE`

Данные не зависят от UI. Можно подгружать из JSON/Resource позже.

### 2. autoload/Theme.gd (AppTheme) — оформление

```gdscript
# Цвета
const COLOR_BG, COLOR_CARD, COLOR_ACCENT, ...

# Хелперы
func style_panel(ctrl: PanelContainer, ...) -> void
func style_button(btn: Button, variant: String) -> void  # "primary"|"secondary"
func style_input(ctrl: Control) -> void
```

Все сцены вызывают `AppTheme.style_*()` вместо своих `_COLOR_*` и `_apply_theme`.

### 3. CharacterCreate.gd — валидация и расчёты (встроены)

- `_validate_stats(race, values) -> bool`
- `_get_skill_points_total() -> int`
- `_get_skill_percent(skill_id) -> int`
- `_get_skill_points_spent() -> int`

Валидация и расчёты инлайнированы в CharacterCreate (без отдельного класса).

### 4. scenes/ui/ — компоненты ✓

- `FullscreenButton`: кнопка + F11, инстансируется в Login, CharacterSelect, CharacterCreate.

### 5. CharacterCreate.gd — оркестратор

- Подключает сигналы
- Связывает UI с валидатором и данными из `data/`
- Применяет тему через `Theme`
- Остаётся ответственным за layout и поведение формы

---

## Порядок рефакторинга

1. Создать `data/races.gd`, `data/stats.gd`, `data/skills.gd` — вынести константы
2. Создать `autoload/Theme.gd` — вынести цвета и хелперы стилей
3. Рефакторить Login, CharacterSelect, CharacterCreate — использовать Theme
4. ~~Создать creation_validator.gd~~ — валидация инлайнирована в CharacterCreate
5. ~~FullscreenButton~~ — готово
6. При желании — разнести CharacterCreate на под-сцены (RaceSection, StatsSection, SkillsSection)

---

## Альтернатива: Theme Resource

Вместо Theme.gd можно сделать `theme/app_theme.tres` — нативный Godot Theme. Плюс: редактор, превью. Минус: динамические стили (например, цвет по грейду) придётся оставить в коде.

Гибрид: базовые цвета/шрифты в .tres, кастомные стили в Theme.gd.
