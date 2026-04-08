extends Node
## Singleton (autoload): HTTP-запросы к backend через HTTPRequest.
## Базовый URL: ProjectSettings "backend/base_url" или константа ниже.

const DEFAULT_BASE_URL := "http://127.0.0.1:8888"

const PATH_AUTH_TOKEN := "api/auth/token/"
const PATH_AUTH_TOKEN_REFRESH := "api/auth/token/refresh/"
const PATH_AUTH_REGISTER := "api/auth/register/"
const PATH_AUTH_ME := "api/auth/me/"
const PATH_CHARACTER_CREATION_DATA := "/api/character-creation-data/"
const PATH_BASE_ITEMS := "/api/base-items/"
const PATH_ITEMS_GROUND := "/api/items/ground/"
const PATH_ITEMS_INSTANCE := "/api/items/instance/"
const PATH_ITEMS_ACTION := "/api/items/action/"
const PATH_ITEMS_CHARACTER := "/api/items/character/"
const PATH_CHARACTERS := "/api/characters/"
const PATH_CHARACTER_SKILLS_VISIBILITY := "/api/characters/skills/visibility/"
const PATH_CHARACTER_SKILLS_ORDER := "/api/characters/skills/order/"
const PATH_WORLDS := "/api/worlds/"

var _http: HTTPRequest
var _pending_callback: Callable
## Данные для повтора запроса после успешного refresh при 401. null или { method, path, body?, callback, retried? }.
var _pending_retry_data: Dictionary = {}
var _pending_has_auth: bool = false


func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)


func _base_url() -> String:
	# В Web-экспорте берём origin страницы (https://dnd.wskitapp.ru), иначе — настройка или localhost
	if OS.get_name() == "Web":
		var origin = JavaScriptBridge.eval("window.location.origin", true)
		if origin is String and not origin.is_empty():
			return origin
	if ProjectSettings.has_setting("backend/base_url"):
		return ProjectSettings.get_setting("backend/base_url")
	return DEFAULT_BASE_URL


func _url(path: String) -> String:
	var base := _base_url().trim_suffix("/")
	var p := path.trim_prefix("/")
	return base + "/" + p


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var cb := _pending_callback
	_pending_callback = Callable()
	if response_code == 401 and _pending_has_auth and Auth.refresh_token != "":
		var retry := _pending_retry_data
		_pending_retry_data = {}
		_pending_has_auth = false
		if retry.size() > 0 and not retry.get("retried", false):
			_try_refresh_and_retry(retry, result, body)
			return
	if cb.is_valid():
		cb.call(result, response_code, body)
	_pending_retry_data = {}
	_pending_has_auth = false


func _ensure_content_type(h: PackedStringArray) -> PackedStringArray:
	for s in h:
		if s.to_lower().begins_with("content-type:"):
			return h
	var out := h.duplicate()
	out.append("Content-Type: application/json")
	return out


func _has_auth_headers(headers: PackedStringArray) -> bool:
	for h in headers:
		if h.to_lower().begins_with("authorization:"):
			return true
	return false


## При 401 с refresh-токеном: запрос refresh, при успехе — повтор исходного запроса с новым access.
func _try_refresh_and_retry(retry_data: Dictionary, orig_result: int, orig_body: PackedByteArray) -> void:
	_pending_callback = _on_refresh_completed.bind(retry_data, orig_result, orig_body)
	_pending_retry_data = {}
	_pending_has_auth = false
	var payload := {"refresh": Auth.refresh_token}
	var url := _url(PATH_AUTH_TOKEN_REFRESH)
	var h := _ensure_content_type(PackedStringArray())
	var err := _http.request(url, h, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		_pending_callback = Callable()
		if retry_data.get("callback", Callable()).is_valid():
			retry_data["callback"].call(orig_result, 401, orig_body)


func _on_refresh_completed(
	_result: int,
	response_code: int,
	body: PackedByteArray,
	retry_data: Dictionary,
	orig_result: int,
	orig_body: PackedByteArray
) -> void:
	_pending_callback = Callable()
	if response_code == 200:
		var data = parse_json(body)
		if data is Dictionary:
			var access: String = str(data.get("access", ""))
			var refresh: String = str(data.get("refresh", ""))
			if refresh.is_empty():
				refresh = Auth.refresh_token
			if access != "":
				Auth.set_tokens(access, refresh)
				retry_data["retried"] = true
				_execute_retry(retry_data)
				return
	var cb = retry_data.get("callback", Callable())
	if cb.is_valid():
		cb.call(orig_result, 401, orig_body)


func _execute_retry(retry_data: Dictionary) -> void:
	var method: String = retry_data.get("method", "GET")
	var path: String = retry_data.get("path", "")
	var cb: Callable = retry_data.get("callback", Callable())
	var headers: PackedStringArray = Auth.auth_header()
	_pending_callback = cb
	_pending_retry_data = retry_data
	_pending_has_auth = true
	var url := _url(path)
	if method == "POST":
		var body_dict: Dictionary = retry_data.get("body", {})
		var h := _ensure_content_type(headers)
		var err := _http.request(url, h, HTTPClient.METHOD_POST, JSON.stringify(body_dict))
		if err != OK:
			_pending_callback = Callable()
			_pending_retry_data = {}
			_pending_has_auth = false
			if cb.is_valid():
				cb.call(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())
	else:
		var err := _http.request(url, headers, HTTPClient.METHOD_GET, "")
		if err != OK:
			_pending_callback = Callable()
			_pending_retry_data = {}
			_pending_has_auth = false
			if cb.is_valid():
				cb.call(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())


## Выполняет POST с JSON-телом. callback(result, response_code, body: PackedByteArray).
func post_json(path: String, body_dict: Dictionary, headers: PackedStringArray, callback: Callable) -> void:
	_pending_retry_data = {"method": "POST", "path": path, "body": body_dict, "callback": callback}
	_pending_has_auth = _has_auth_headers(headers)
	var url := _url(path)
	var body_json := JSON.stringify(body_dict)
	var h := _ensure_content_type(headers)
	_pending_callback = callback
	var err := _http.request(url, h, HTTPClient.METHOD_POST, body_json)
	if err != OK:
		_pending_callback = Callable()
		_pending_retry_data = {}
		_pending_has_auth = false
		callback.call(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())


## Выполняет GET. callback(result, response_code, body: PackedByteArray).
func get_request(path: String, headers: PackedStringArray, callback: Callable) -> void:
	_pending_retry_data = {"method": "GET", "path": path, "callback": callback}
	_pending_has_auth = _has_auth_headers(headers)
	var url := _url(path)
	_pending_callback = callback
	var err := _http.request(url, headers, HTTPClient.METHOD_GET, "")
	if err != OK:
		_pending_callback = Callable()
		_pending_retry_data = {}
		_pending_has_auth = false
		callback.call(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())


## Данные для экрана создания персонажа: расы, навыки, перки, формулы.
## headers — заголовки с токеном авторизации (например Auth.auth_header()).
## callback(result, response_code, body: PackedByteArray). body — JSON: races[], skills[], feats[], skill_formulas{}, derived_formulas{}.
func get_character_creation_data(headers: PackedStringArray, callback: Callable) -> void:
	get_request(PATH_CHARACTER_CREATION_DATA, headers, callback)


## Список миров. query_params — опционально {"created_by_me": "1", "character_id": int}.
func get_worlds(query_params: Dictionary, headers: PackedStringArray, callback: Callable) -> void:
	var path := PATH_WORLDS
	var parts: PackedStringArray = []
	for key in query_params.keys():
		var val = query_params[key]
		if val != null and str(val).length() > 0:
			parts.append(str(key) + "=" + str(val))
	if parts.size() > 0:
		path = path + "?" + "&".join(parts)
	get_request(path, headers, callback)


## Создание мира. payload: {name, description}. callback(result, response_code, body).
func create_world(payload: Dictionary, headers: PackedStringArray, callback: Callable) -> void:
	post_json(PATH_WORLDS, payload, headers, callback)


## Вход в мир: добавить персонажа в мир. callback(result, response_code, body). world_id и character_id — int.
func enter_world(world_id: int, character_id: int, headers: PackedStringArray, callback: Callable) -> void:
	var path := PATH_WORLDS + str(world_id) + "/enter/"
	post_json(path, {"character_id": character_id}, headers, callback)


## Координаты всех персонажей в мире. callback(result, response_code, body). body — массив объектов {character_id, world_x, world_y, world_z}.
func get_world_coordinates(world_id: int, headers: PackedStringArray, callback: Callable) -> void:
	var path := PATH_WORLDS + str(world_id) + "/coordinates/"
	get_request(path, headers, callback)


## Обновление текущих ресурсов персонажа в мире:
## POST /api/worlds/<world_id>/resources/
## payload: {character_id: int, current_health?: int, current_mana?: int}
## callback(result, response_code, body).
func update_world_resources(
	world_id: int,
	character_id: int,
	current_health: Variant,
	current_mana: Variant,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	var path := PATH_WORLDS + str(world_id) + "/resources/"
	var payload: Dictionary = {"character_id": character_id}
	if current_health != null:
		payload["current_health"] = int(current_health)
	if current_mana != null:
		payload["current_mana"] = int(current_mana)
	post_json(path, payload, headers, callback)


## Настройки отображения навыков персонажа: POST /api/characters/skills/visibility/
## payload: {character_id: int, items: [{code: String, visible: bool}, ...]}
## callback(result, response_code, body).
func set_character_skills_visibility(
	character_id: int,
	items: Array,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	post_json(
		PATH_CHARACTER_SKILLS_VISIBILITY,
		{"character_id": character_id, "items": items},
		headers,
		callback
	)


## Порядок навыков персонажа: POST /api/characters/skills/order/
## payload: {character_id: int, items: [{code: String, order: int}, ...]}
## callback(result, response_code, body).
func set_character_skills_order(
	character_id: int,
	items: Array,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	post_json(
		PATH_CHARACTER_SKILLS_ORDER,
		{"character_id": character_id, "items": items},
		headers,
		callback
	)


## Базовые предметы: GET дерево категорий с предметами. callback(result, response_code, body).
func get_base_items(headers: PackedStringArray, callback: Callable) -> void:
	get_request(PATH_BASE_ITEMS, headers, callback)


## Предметы на земле в локации персонажа: GET /api/items/ground/?character_id=&world_id=
func get_ground_items(
	character_id: int,
	world_id: int,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	var path := PATH_ITEMS_GROUND
	var params: PackedStringArray = []
	if character_id > 0:
		params.append("character_id=%d" % character_id)
	if world_id > 0:
		params.append("world_id=%d" % world_id)
	if params.size() > 0:
		path = path + "?" + "&".join(params)
	get_request(path, headers, callback)


## Создаёт экземпляр предмета в координатах персонажа в мире: POST /api/items/instance/
## payload: {base_item_id, world_id, character_id, quantity}
func create_item_instance(
	base_item_id: int,
	world_id: int,
	character_id: int,
	quantity: int,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	var payload: Dictionary = {
		"base_item_id": base_item_id,
		"world_id": world_id,
		"character_id": character_id,
	}
	if quantity > 1:
		payload["quantity"] = quantity
	post_json(PATH_ITEMS_INSTANCE, payload, headers, callback)


## Выполняет действие с предметом: POST /api/items/action/
## payload: {item_instance_id, action_id, character_id, world_id, wear_preset_id?}
func perform_item_action(
	item_instance_id: int,
	action_id: int,
	character_id: int,
	world_id: int,
	headers: PackedStringArray,
	callback: Callable,
	wear_preset_id: int = 0,
) -> void:
	var payload: Dictionary = {
		"item_instance_id": item_instance_id,
		"action_id": action_id,
		"character_id": character_id,
		"world_id": world_id,
	}
	if wear_preset_id > 0:
		payload["wear_preset_id"] = wear_preset_id
	post_json(PATH_ITEMS_ACTION, payload, headers, callback)


## Все предметы персонажа: GET /api/items/character/?character_id=
func get_character_items(
	character_id: int,
	headers: PackedStringArray,
	callback: Callable
) -> void:
	var path := PATH_ITEMS_CHARACTER
	if character_id > 0:
		path = path + "?character_id=%d" % character_id
	get_request(path, headers, callback)


## Парсит JSON из тела ответа. Возвращает null при ошибке.
## Используется JSON.new()+parse (а не parse_string), чтобы не засорять лог движка при невалидном вводе.
func parse_json(body: PackedByteArray) -> Variant:
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		return null
	return json.get_data()


## Извлекает текст ошибки из тела ответа. Если тело пустое или не JSON, возвращает "Ошибка <код>" или усечённое сырое тело.
## Ожидаемый формат: { "detail": "...", "messages": ["..."]? }.
func error_from_body(body: PackedByteArray, response_code: int) -> String:
	var raw := body.get_string_from_utf8()
	if raw.is_empty():
		return "Ошибка %d" % response_code
	var json := JSON.new()
	if json.parse(raw) != OK:
		return raw if raw.length() < 200 else raw.substr(0, 197) + "..."
	var data: Variant = json.get_data()
	if data is Dictionary:
		var detail: Variant = data.get("detail")
		if detail != null and not str(detail).is_empty():
			return str(detail)
		var msgs: Variant = data.get("messages")  # optional
		if msgs is Array and msgs.size() > 0:
			return str(msgs[0])
	return "Ошибка %d" % response_code


## Сообщение об ошибке сети по коду результата HTTPRequest.
func network_error_message(result: int) -> String:
	match result:
		HTTPRequest.RESULT_CANT_CONNECT:
			return "Не удалось подключиться (нет сети?)"
		HTTPRequest.RESULT_CANT_RESOLVE:
			return "Не удалось разрешить адрес сервера"
		HTTPRequest.RESULT_CONNECTION_ERROR:
			return "Ошибка соединения"
		HTTPRequest.RESULT_TIMEOUT:
			return "Таймаут запроса"
		_:
			return "Ошибка сети (код %d)" % result
