class_name Feats
extends RefCounted
## Перки: id, название, описание, cost. Только с API.

static var list_from_api: Array = []


## Список перков (только с API).
static func get_list() -> Array:
	return list_from_api


## Загружает список перков с API. payload: Array of { "id", "code", "name_ru", "description", "cost" }.
static func set_feats_from_api(payload: Array) -> void:
	list_from_api.clear()
	for item in payload:
		if item is Dictionary and item.has("id"):
			var raw_id = item.get("id", 0)
			var id_str: String = str(int(raw_id)) if typeof(raw_id) == TYPE_FLOAT or typeof(raw_id) == TYPE_INT else str(raw_id)
			list_from_api.append({
				"id": id_str,
				"code": str(item.get("code", "")),
				"name_ru": str(item.get("name_ru", item.get("name", ""))),
				"description": str(item.get("description", "")),
				"cost": int(item.get("cost", 1))
			})


## Стоимость перка по id или code (для совместимости и API).
static func get_cost(feat_id_or_code: String) -> int:
	for feat in get_list():
		if str(feat.get("id", "")) == feat_id_or_code or str(feat.get("code", "")) == feat_id_or_code:
			return feat.get("cost", 1)
	return 1


static func get_total_cost(feat_ids: Array) -> int:
	var total: int = 0
	for fid in feat_ids:
		total += get_cost(fid)
	return total
