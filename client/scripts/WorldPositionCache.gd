class_name WorldPositionCache
extends RefCounted
## Кэш позиции персонажа в мире: Web — localStorage, десктоп — user://.
## Ключ по паре (world_id, character_id); значение — world_x, world_y, world_z.

const _KEY_PREFIX := "dnd_world_pos_"
const _USER_DIR := "user://dnd_cache"


## Сохраняет координаты персонажа в мире в локальное хранилище.
static func save_position(world_id: int, character_id: int, world_x: float, world_y: float, world_z: float) -> void:
	if world_id <= 0 or character_id <= 0:
		return
	var key := _storage_key(world_id, character_id)
	var payload := {"world_x": world_x, "world_y": world_y, "world_z": world_z}
	if OS.get_name() == "Web":
		_save_web(key, payload)
	else:
		_save_file(key, payload)


## Загружает координаты из кэша. Возвращает {"world_x", "world_y", "world_z"} или пустой словарь при отсутствии.
static func load_position(world_id: int, character_id: int) -> Dictionary:
	if world_id <= 0 or character_id <= 0:
		return {}
	var key := _storage_key(world_id, character_id)
	var raw: Dictionary = {}
	if OS.get_name() == "Web":
		raw = _load_web(key)
	else:
		raw = _load_file(key)
	return raw


static func _storage_key(world_id: int, character_id: int) -> String:
	return "%s%d_%d" % [_KEY_PREFIX, world_id, character_id]


static func _save_web(key: String, payload: Variant) -> void:
	var safe_key := key.replace("'", "\\'")
	var json_str := JSON.stringify(payload)
	var escaped := json_str.replace("\\", "\\\\").replace("'", "\\'")
	JavaScriptBridge.eval("localStorage.setItem('%s', '%s')" % [safe_key, escaped])


static func _load_web(key: String) -> Dictionary:
	var safe_key := key.replace("'", "\\'")
	var raw: Variant = JavaScriptBridge.eval("localStorage.getItem('%s')" % safe_key, true)
	if raw == null or (raw is String and (raw as String).is_empty()):
		return {}
	var json := JSON.new()
	if json.parse(str(raw)) != OK:
		return {}
	var data = json.get_data()
	return _to_position_dict(data)


static func _file_path(key: String) -> String:
	return _USER_DIR.path_join("%s.json" % key.replace("/", "_"))


static func _save_file(key: String, payload: Variant) -> void:
	var dir := DirAccess.open("user://")
	if dir == null:
		return
	if not dir.dir_exists("dnd_cache"):
		if dir.make_dir("dnd_cache") != OK:
			return
	var path := _file_path(key)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(payload))
	f.close()


static func _load_file(key: String) -> Dictionary:
	var path := _file_path(key)
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK:
		f.close()
		return {}
	f.close()
	var data = json.get_data()
	return _to_position_dict(data)


static func _to_position_dict(data: Variant) -> Dictionary:
	if data is not Dictionary:
		return {}
	var d := data as Dictionary
	return {
		"world_x": float(d.get("world_x", 0.0)),
		"world_y": float(d.get("world_y", 0.0)),
		"world_z": float(d.get("world_z", 0.0)),
	}
