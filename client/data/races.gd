class_name Races
extends RefCounted
## Расы и лимиты характеристик. Только с API.

const RACE_HUMAN := "human"
const RACE_DWARF := "dwarf"

## Данные с API: [{id, code, name_ru, stat_limits, body_anatomy?}, ...]
static var races_from_api: Array = []


static func load_from_api(data: Array) -> void:
	races_from_api.clear()
	for item in data:
		if item is Dictionary and item.has("id"):
			var raw_id = item.get("id", 0)
			var id_int := int(raw_id) if raw_id != null else 0
			races_from_api.append({
				"id": str(id_int),
				"code": str(item.get("code", "")),
				"name_ru": str(item.get("name_ru", "")),
				"stat_limits": item.get("stat_limits", {}),
				"body_anatomy": item.get("body_anatomy", {}),
			})


static func get_stat_max(stat_key: String, race_id: String) -> int:
	for r in races_from_api:
		if str(r.get("id", "")) == race_id:
			var limits: Dictionary = r.get("stat_limits", {})
			if limits.has(stat_key):
				return int(limits[stat_key])
			return 10
	return 10


static func get_name(race_id: String) -> String:
	for r in races_from_api:
		if r.get("id", "") == race_id:
			return str(r.get("name_ru", race_id))
	return race_id


## Возвращает полный словарь расы по id (id, code, name_ru, stat_limits, body_anatomy) или пустой словарь.
static func get_race_dict(race_id: String) -> Dictionary:
	for r in races_from_api:
		if str(r.get("id", "")) == race_id:
			return r
	return {}


## UUID расы по коду (human, dwarf). Для отправки в API.
static func get_race_id_by_code(code: String) -> String:
	for r in races_from_api:
		if str(r.get("code", "")) == code:
			return str(r.get("id", ""))
	if races_from_api.size() > 0:
		return str(races_from_api[0].get("id", ""))
	return ""
