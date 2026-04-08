extends GutTest
## Unit-тесты для Api — парсинг JSON и сообщения об ошибках.

# Api — autoload (singleton), тестируем методы без сетевых запросов.


# =============================================================================
# parse_json()
# =============================================================================

func test_parse_json_valid_object() -> void:
	var json_str := '{"name": "test", "value": 42}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_true(result is Dictionary)
	assert_eq(result["name"], "test")
	assert_eq(result["value"], 42)


func test_parse_json_valid_array() -> void:
	var json_str := '[1, 2, 3, "four"]'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_true(result is Array)
	assert_eq(result.size(), 4)
	assert_eq(result[0], 1)
	assert_eq(result[3], "four")


func test_parse_json_nested_structure() -> void:
	var json_str := '{"user": {"name": "John", "roles": ["admin", "user"]}, "active": true}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_eq(result["user"]["name"], "John")
	assert_eq(result["user"]["roles"].size(), 2)
	assert_true(result["active"])


func test_parse_json_empty_object() -> void:
	var json_str := '{}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_true(result is Dictionary)
	assert_eq(result.size(), 0)


func test_parse_json_empty_array() -> void:
	var json_str := '[]'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_true(result is Array)
	assert_eq(result.size(), 0)


func test_parse_json_invalid_json() -> void:
	var json_str := 'not valid json {'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_null(result, "Невалидный JSON возвращает null")


func test_parse_json_empty_body() -> void:
	var body := PackedByteArray()
	var result: Variant = Api.parse_json(body)
	
	assert_null(result, "Пустое тело возвращает null")


func test_parse_json_unicode() -> void:
	var json_str := '{"name": "Тест", "emoji": "🎮"}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_eq(result["name"], "Тест")
	assert_eq(result["emoji"], "🎮")


func test_parse_json_numbers() -> void:
	var json_str := '{"int": 42, "float": 3.14, "negative": -10, "zero": 0}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_eq(result["int"], 42)
	assert_almost_eq(result["float"], 3.14, 0.001)
	assert_eq(result["negative"], -10)
	assert_eq(result["zero"], 0)


func test_parse_json_null_value() -> void:
	var json_str := '{"value": null}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_null(result["value"])


func test_parse_json_boolean() -> void:
	var json_str := '{"yes": true, "no": false}'
	var body := json_str.to_utf8_buffer()
	var result: Variant = Api.parse_json(body)
	
	assert_not_null(result)
	assert_true(result["yes"])
	assert_false(result["no"])


# =============================================================================
# network_error_message()
# =============================================================================

func test_network_error_cant_connect() -> void:
	var msg := Api.network_error_message(HTTPRequest.RESULT_CANT_CONNECT)
	assert_string_contains(msg, "подключиться")


func test_network_error_cant_resolve() -> void:
	var msg := Api.network_error_message(HTTPRequest.RESULT_CANT_RESOLVE)
	assert_string_contains(msg, "разрешить")


func test_network_error_connection_error() -> void:
	var msg := Api.network_error_message(HTTPRequest.RESULT_CONNECTION_ERROR)
	assert_string_contains(msg, "соединени")


func test_network_error_timeout() -> void:
	var msg := Api.network_error_message(HTTPRequest.RESULT_TIMEOUT)
	assert_string_contains(msg, "аймаут")


func test_network_error_unknown() -> void:
	var msg := Api.network_error_message(999)
	# Должен содержать код ошибки
	assert_string_contains(msg, "999")
	assert_string_contains(msg, "шибка")


func test_network_error_result_success() -> void:
	# RESULT_SUCCESS = 0, но network_error_message для других кодов
	var msg := Api.network_error_message(HTTPRequest.RESULT_SUCCESS)
	# Попадает в default case
	assert_string_contains(msg, "0")


# =============================================================================
# Константы путей API
# =============================================================================

func test_api_paths_defined() -> void:
	assert_eq(Api.PATH_AUTH_TOKEN, "api/auth/token/")
	assert_eq(Api.PATH_AUTH_ME, "api/auth/me/")
	assert_eq(Api.PATH_CHARACTER_CREATION_DATA, "/api/character-creation-data/")
	assert_eq(Api.PATH_CHARACTERS, "/api/characters/")
	assert_eq(Api.PATH_WORLDS, "/api/worlds/")


func test_default_base_url() -> void:
	assert_eq(Api.DEFAULT_BASE_URL, "http://127.0.0.1:8888")


# =============================================================================
# _ensure_content_type() (приватный, но важный)
# =============================================================================

func test_ensure_content_type_adds_when_missing() -> void:
	var headers := PackedStringArray(["Authorization: Bearer token"])
	var result := Api._ensure_content_type(headers)
	
	assert_eq(result.size(), 2)
	# Должен содержать Content-Type
	var has_content_type := false
	for h in result:
		if h.to_lower().begins_with("content-type:"):
			has_content_type = true
			break
	assert_true(has_content_type, "Content-Type добавлен")


func test_ensure_content_type_preserves_existing() -> void:
	var headers := PackedStringArray([
		"Authorization: Bearer token",
		"Content-Type: text/plain"
	])
	var result := Api._ensure_content_type(headers)
	
	assert_eq(result.size(), 2, "Не добавляет дубликат")
	
	# Проверяем что Content-Type остался text/plain
	var content_type_count := 0
	for h in result:
		if h.to_lower().begins_with("content-type:"):
			content_type_count += 1
			assert_string_contains(h, "text/plain")
	assert_eq(content_type_count, 1)


func test_ensure_content_type_case_insensitive() -> void:
	var headers := PackedStringArray(["CONTENT-TYPE: application/xml"])
	var result := Api._ensure_content_type(headers)
	
	assert_eq(result.size(), 1, "Распознаёт Content-Type независимо от регистра")


func test_ensure_content_type_empty_headers() -> void:
	var headers := PackedStringArray()
	var result := Api._ensure_content_type(headers)
	
	assert_eq(result.size(), 1)
	assert_string_contains(result[0], "application/json")


# =============================================================================
# _url() — формирование URL
# =============================================================================

func test_url_removes_double_slashes() -> void:
	# Тестируем что _url корректно соединяет base и path
	# Независимо от trailing/leading слешей
	var base := Api.DEFAULT_BASE_URL  # "http://127.0.0.1:8888"
	
	# Проверяем что URL формируется правильно
	var url := Api._url("/api/test/")
	assert_string_starts_with(url, "http")
	assert_string_contains(url, "api/test")
	# Не должно быть двойных слешей (кроме http://)
	assert_false(url.replace("http://", "").contains("//"), "No double slashes")
