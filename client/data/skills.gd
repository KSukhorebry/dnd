class_name Skills
extends RefCounted
## Навыки: категории, степени владения. Только с API.

const SKILL_CAT_COMBAT := "combat"
const SKILL_CAT_SOCIAL := "social"
const SKILL_CAT_CRAFTS := "crafts"
const SKILL_CAT_MAGIC := "magic"

const PROF_NOVICE := "novice"
const PROF_VETERAN := "veteran"
const PROF_MASTER := "master"

const PROFICIENCY_MODS := {
	PROF_NOVICE: -5,
	PROF_VETERAN: 0,
	PROF_MASTER: 5
}

const PROFICIENCY_NAMES := {
	PROF_NOVICE: "Новичок (0)",
	PROF_VETERAN: "Бывалый (1)",
	PROF_MASTER: "Мастер (2)"
}

const PROFICIENCY_COSTS := {
	PROF_NOVICE: 0,
	PROF_VETERAN: 1,
	PROF_MASTER: 2
}

const DEFAULT_SKILL_BASE := 30

## Данные с API: [{id, code, name_ru, category, subgroup, display_order}, ...]
static var skills_from_api: Array = []

## category -> [skill_id, ...] по display_order (id для порядка и ключей UI)
static var _skills_by_category: Dictionary = {}


static func load_from_api(data: Array) -> void:
	skills_from_api.clear()
	for item in data:
		if item is Dictionary and item.has("id"):
			var raw_id = item.get("id", 0)
			var id_str: String = str(int(raw_id)) if typeof(raw_id) == TYPE_FLOAT or typeof(raw_id) == TYPE_INT else str(raw_id)
			skills_from_api.append({
				"id": id_str,
				"code": str(item.get("code", "")),
				"name_ru": str(item.get("name_ru", "")),
				"category": str(item.get("category", "")),
				"subgroup": str(item.get("subgroup", "")),
				"display_order": int(item.get("display_order", 0))
			})
	_build_skills_by_category()


static func _build_skills_by_category() -> void:
	_skills_by_category.clear()
	skills_from_api.sort_custom(func(a, b): return a.display_order < b.display_order)
	for s in skills_from_api:
		var cat: String = s.get("category", "")
		if not _skills_by_category.has(cat):
			_skills_by_category[cat] = []
		_skills_by_category[cat].append(s["id"])


static func get_skills_by_category() -> Dictionary:
	return _skills_by_category


static func get_all_skill_ids() -> Array:
	var out: Array = []
	for cat in _skills_by_category:
		for sid in _skills_by_category[cat]:
			out.append(sid)
	return out


## Возвращает название навыка по id (для отображения в UI).
static func get_skill_name(skill_id: String) -> String:
	for s in skills_from_api:
		if str(s.get("id", "")) == skill_id:
			return str(s.get("name_ru", ""))
	return ""


## Возвращает code навыка по id (для формул и API proficiencies).
static func get_skill_code(skill_id: String) -> String:
	for s in skills_from_api:
		if str(s.get("id", "")) == skill_id:
			return str(s.get("code", ""))
	return ""


## Преобразует сырое значение уровня навыка (строка или число с API) в константу PROF_*.
static func parse_level(raw_level: Variant) -> String:
	if raw_level == null:
		return PROF_NOVICE
		
	if raw_level is String:
		var lvl_str := str(raw_level)
		if lvl_str == PROF_VETERAN:
			return PROF_VETERAN
		elif lvl_str == PROF_MASTER:
			return PROF_MASTER
		return PROF_NOVICE
	
	if raw_level is int or raw_level is float:
		var level_int: int = int(raw_level)
		if level_int >= 2:
			return PROF_MASTER
		elif level_int == 1:
			return PROF_VETERAN
			
	return PROF_NOVICE
