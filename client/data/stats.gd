class_name Stats
extends RefCounted
## Характеристики персонажа: ключи, названия, лимиты.
## Совпадает с бэкендом (reference.constants.STAT_KEYS, default 5).

const TOTAL_MAX := 60
const STAT_MIN := 1
## Значение по умолчанию для каждой характеристики (как на бэкенде).
const DEFAULT_STAT_VALUE := 5

const STAT_KEYS := [
	"strength", "dexterity", "constitution", "stamina", "vision",
	"perception", "intelligence", "wisdom", "mind", "luck", "spirit"
]

## Возвращает словарь характеристик со значениями по умолчанию (для подстановки при отсутствии ключа в ответе API).
static func get_default_stats() -> Dictionary:
	var out: Dictionary = {}
	for key in STAT_KEYS:
		out[key] = DEFAULT_STAT_VALUE
	return out

const STAT_NAMES := {
	"strength": "Сила", "dexterity": "Ловкость", "constitution": "Сложение",
	"stamina": "Выносливость", "vision": "Зрение", "perception": "Восприятие",
	"intelligence": "Интеллект", "wisdom": "Мудрость", "mind": "Разум",
	"luck": "Удача", "spirit": "Дух"
}

# Node names in StatsGrid (PascalCase)
const STAT_NODE_NAMES := {
	"strength": "Strength", "dexterity": "Dexterity", "constitution": "Constitution",
	"stamina": "Stamina", "vision": "Vision", "perception": "Perception",
	"intelligence": "Intelligence", "wisdom": "Wisdom", "mind": "Mind",
	"luck": "Luck", "spirit": "Spirit"
}
