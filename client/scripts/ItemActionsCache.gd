class_name ItemActionsCache
extends RefCounted
## Кэш действий предметов персонажа: Web — localStorage, десктоп — user://.
## Ключ по character_id; значение — массив объектов из API item-actions (с equip_variants при необходимости).

const _KEY_PREFIX := "dnd_item_actions_"
const _USER_DIR := "user://dnd_cache"
## Версия формата кэша; при смене старый кэш игнорируется и данные запрашиваются заново.
const _CACHE_VERSION := 2


## Загружает из кэша массив действий для персонажа. Пустой массив при отсутствии, ошибке или устаревшем формате.
## character_id — int, 0 = пусто.
static func load_actions(character_id: int) -> Array:
	if character_id == 0:
		return []
	var key: String = str(character_id)
	var raw: Array = []
	if OS.get_name() == "Web":
		raw = _load_web(key)
	else:
		raw = _load_file(key)
	return _unwrap(raw)


## Сохраняет в кэш массив действий для персонажа (в формате с версией).
static func save_actions(character_id: int, data: Array) -> void:
	if character_id == 0:
		return
	var key: String = str(character_id)
	var payload := {"v": _CACHE_VERSION, "actions": data}
	if OS.get_name() == "Web":
		_save_web(key, payload)
	else:
		_save_file(key, payload)


static func _key(character_id: String) -> String:
	return _KEY_PREFIX + character_id


static func _unwrap(parsed: Variant) -> Array:
	if parsed is Dictionary and parsed.get("v", 0) == _CACHE_VERSION:
		var actions = parsed.get("actions", [])
		return actions if actions is Array else []
	# Старый формат (массив без версии) — считаем устаревшим, запрос уйдёт за новыми данными (equip_variants).
	return []


static func _load_web(character_id: String) -> Array:
	var k := _key(character_id)
	var safe_key := k.replace("'", "\\'")
	var raw: Variant = JavaScriptBridge.eval("localStorage.getItem('%s')" % safe_key, true)
	if raw == null or (raw is String and (raw as String).is_empty()):
		return []
	var json := JSON.new()
	if json.parse(str(raw)) != OK:
		return []
	var data = json.get_data()
	return data if data is Array else []


static func _save_web(character_id: String, payload: Variant) -> void:
	var k := _key(character_id)
	var safe_key := k.replace("'", "\\'")
	var json_str := JSON.stringify(payload)
	var escaped := json_str.replace("\\", "\\\\").replace("'", "\\'")
	JavaScriptBridge.eval("localStorage.setItem('%s', '%s')" % [safe_key, escaped])


static func _file_path(character_id: String) -> String:
	# UUID допустим в имени файла (только буквы, цифры, дефис).
	return _USER_DIR.path_join("item_actions_%s.json" % character_id.replace("-", "_"))


static func _load_file(character_id: String) -> Array:
	var path := _file_path(character_id)
	if not FileAccess.file_exists(path):
		return []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return []
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return []
	f.close()
	var data = json.get_data()
	return data if data is Array else []


static func _save_file(character_id: String, payload: Variant) -> void:
	var dir := DirAccess.open("user://")
	if dir == null:
		return
	if not dir.dir_exists("dnd_cache"):
		if dir.make_dir("dnd_cache") != OK:
			return
	var path := _file_path(character_id)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(payload))
	f.close()
