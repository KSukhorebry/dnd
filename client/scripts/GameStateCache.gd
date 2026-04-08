class_name GameStateCache
extends RefCounted
## Кэш данных входа в мир: персонаж + координаты текущего и список координат всех персонажей.
## Web — localStorage, десктоп — user:// (аналогично WorldPositionCache).

const _KEY_ENTER_PREFIX := "dnd_enter_"
const _KEY_COORDS_PREFIX := "dnd_coords_"
const _USER_DIR := "user://dnd_cache"


## Сохраняет данные ответа enter:
## character (объект персонажа), coordinates (world_x, world_y, world_z),
## character_formulas (массив {key, terms}).
static func save_enter_data(world_id: int, character: Dictionary, coordinates: Dictionary, character_formulas: Array = []) -> void:
	if world_id <= 0:
		return
	var key := _KEY_ENTER_PREFIX + str(world_id)
	var payload := {
		"character": character,
		"coordinates": coordinates,
		"character_formulas": character_formulas if character_formulas is Array else [],
	}
	_save_json(key, payload)


## Загружает сохранённые данные входа.
## Возвращает {"character": {}, "coordinates": {}, "character_formulas": []} или пустые структуры.
static func load_enter_data(world_id: int) -> Dictionary:
	if world_id <= 0:
		return {"character": {}, "coordinates": {}, "character_formulas": []}
	var key := _KEY_ENTER_PREFIX + str(world_id)
	var raw = _load_json(key)
	if raw is not Dictionary:
		return {"character": {}, "coordinates": {}, "character_formulas": []}
	var d := raw as Dictionary
	return {
		"character": d.get("character", {}) if d.get("character") is Dictionary else {},
		"coordinates": d.get("coordinates", {}) if d.get("coordinates") is Dictionary else {},
		"character_formulas": d.get("character_formulas", []) if d.get("character_formulas") is Array else [],
	}


## Обновляет флаг visible у навыка в кэше enter-data.
## Используется после успешного ответа API, чтобы UI мог сразу перерисоваться без нового enter-world.
static func patch_cached_skill_visibility(world_id: int, character_id: int, skill_code: String, visible: bool) -> bool:
	if world_id <= 0 or character_id <= 0 or skill_code.is_empty():
		return false
	var data := load_enter_data(world_id)
	var ch: Dictionary = data.get("character", {})
	if ch.is_empty():
		return false
	# В текущем формате enter-data backend не возвращает id персонажа внутри character.
	# Если id присутствует (на будущее) — используем его для проверки; иначе — патчим без проверки.
	var cached_id: int = 0
	if ch.has("id"):
		cached_id = int(ch.get("id", 0))
	elif ch.has("character_id"):
		cached_id = int(ch.get("character_id", 0))
	if cached_id != 0 and cached_id != character_id:
		return false
	var skills: Variant = ch.get("skills", [])
	if not (skills is Array):
		return false
	var updated := false
	var skills_arr: Array = skills as Array
	for i in range(skills_arr.size()):
		var entry: Variant = skills_arr[i]
		if not (entry is Dictionary):
			continue
		var skill_info: Variant = (entry as Dictionary).get("skill", {})
		if not (skill_info is Dictionary):
			continue
		if str((skill_info as Dictionary).get("code", "")) != skill_code:
			continue
		var copy_entry: Dictionary = (entry as Dictionary).duplicate(true)
		copy_entry["visible"] = visible
		skills_arr[i] = copy_entry
		updated = true
		break
	if not updated:
		return false
	ch["skills"] = skills_arr
	save_enter_data(world_id, ch, data.get("coordinates", {}) if data.get("coordinates") is Dictionary else {}, data.get("character_formulas", []) if data.get("character_formulas") is Array else [])
	return true


## Сохраняет список координат всех персонажей в мире (массив {character_id, world_x, world_y, world_z}).
static func save_world_coordinates(world_id: int, coordinates_list: Array) -> void:
	if world_id <= 0:
		return
	var key := _KEY_COORDS_PREFIX + str(world_id)
	_save_json(key, {"list": coordinates_list})


## Загружает список координат всех персонажей. Возвращает массив словарей или [].
static func load_world_coordinates(world_id: int) -> Array:
	if world_id <= 0:
		return []
	var key := _KEY_COORDS_PREFIX + str(world_id)
	var raw = _load_json(key)
	if raw is not Dictionary and raw is not Array:
		return []
	if raw is Array:
		return raw
	var d := raw as Dictionary
	var list = d.get("list", [])
	return list if list is Array else []


static func _save_json(key: String, payload: Variant) -> void:
	if OS.get_name() == "Web":
		var safe_key := key.replace("'", "\\'")
		var json_str := JSON.stringify(payload)
		var escaped := json_str.replace("\\", "\\\\").replace("'", "\\'")
		JavaScriptBridge.eval("localStorage.setItem('%s', '%s')" % [safe_key, escaped])
	else:
		var dir := DirAccess.open("user://")
		if dir == null:
			return
		if not dir.dir_exists("dnd_cache"):
			if dir.make_dir("dnd_cache") != OK:
				return
		var path := _USER_DIR.path_join("%s.json" % key.replace("/", "_"))
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			return
		f.store_string(JSON.stringify(payload))
		f.close()


static func _load_json(key: String) -> Variant:
	var raw: String = ""
	if OS.get_name() == "Web":
		var safe_key := key.replace("'", "\\'")
		var v: Variant = JavaScriptBridge.eval("localStorage.getItem('%s')" % safe_key, true)
		if v == null or (v is String and (v as String).is_empty()):
			return null
		raw = str(v)
	else:
		var path := _USER_DIR.path_join("%s.json" % key.replace("/", "_"))
		if not FileAccess.file_exists(path):
			return null
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			return null
		raw = f.get_as_text()
		f.close()
	var json := JSON.new()
	if json.parse(raw) != OK:
		return null
	return json.get_data()
