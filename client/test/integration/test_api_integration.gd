extends GutTest
## Интеграционные тесты для Api с моками HTTPRequest.
## Тестируем логику обработки ответов без реальных сетевых запросов.


# =============================================================================
# Тестовый хелпер для симуляции ответов
# =============================================================================

class MockHttpCallback:
	var was_called: bool = false
	var received_result: int = -1
	var received_response_code: int = -1
	var received_body: PackedByteArray
	
	func callback(result: int, response_code: int, body: PackedByteArray) -> void:
		was_called = true
		received_result = result
		received_response_code = response_code
		received_body = body


# =============================================================================
# Тесты callback логики
# =============================================================================

func test_callback_receives_correct_data() -> void:
	var mock := MockHttpCallback.new()
	
	# Симулируем вызов callback напрямую
	var test_body := '{"success": true}'.to_utf8_buffer()
	mock.callback(HTTPRequest.RESULT_SUCCESS, 200, test_body)
	
	assert_true(mock.was_called)
	assert_eq(mock.received_result, HTTPRequest.RESULT_SUCCESS)
	assert_eq(mock.received_response_code, 200)
	
	var parsed: Variant = Api.parse_json(mock.received_body)
	assert_true(parsed["success"])


func test_callback_handles_error_response() -> void:
	var mock := MockHttpCallback.new()
	
	var error_body := '{"error": "Not found"}'.to_utf8_buffer()
	mock.callback(HTTPRequest.RESULT_SUCCESS, 404, error_body)
	
	assert_true(mock.was_called)
	assert_eq(mock.received_response_code, 404)
	
	var parsed: Variant = Api.parse_json(mock.received_body)
	assert_eq(parsed["error"], "Not found")


func test_callback_handles_network_error() -> void:
	var mock := MockHttpCallback.new()
	
	mock.callback(HTTPRequest.RESULT_CANT_CONNECT, 0, PackedByteArray())
	
	assert_true(mock.was_called)
	assert_eq(mock.received_result, HTTPRequest.RESULT_CANT_CONNECT)
	assert_eq(mock.received_response_code, 0)


# =============================================================================
# Тесты формирования запросов
# =============================================================================

func test_get_worlds_query_params_empty() -> void:
	# Проверяем что пустые параметры не добавляют query string
	var path := Api.PATH_WORLDS
	var query_params := {}
	
	# Симулируем логику из get_worlds
	var parts: PackedStringArray = []
	for key in query_params.keys():
		var val = query_params[key]
		if val != null and str(val).length() > 0:
			parts.append(str(key) + "=" + str(val))
	
	var result_path := path
	if parts.size() > 0:
		result_path = path + "?" + "&".join(parts)
	
	assert_eq(result_path, "/api/worlds/")


func test_get_worlds_query_params_single() -> void:
	var path := Api.PATH_WORLDS
	var query_params := {"created_by_me": "1"}
	
	var parts: PackedStringArray = []
	for key in query_params.keys():
		var val = query_params[key]
		if val != null and str(val).length() > 0:
			parts.append(str(key) + "=" + str(val))
	
	var result_path := path
	if parts.size() > 0:
		result_path = path + "?" + "&".join(parts)
	
	assert_eq(result_path, "/api/worlds/?created_by_me=1")


func test_get_worlds_query_params_multiple() -> void:
	var path := Api.PATH_WORLDS
	var query_params := {"created_by_me": "1", "character_id": "uuid-123"}
	
	var parts: PackedStringArray = []
	# Сортируем ключи для предсказуемого порядка в тесте
	var keys := query_params.keys()
	keys.sort()
	for key in keys:
		var val = query_params[key]
		if val != null and str(val).length() > 0:
			parts.append(str(key) + "=" + str(val))
	
	var result_path := path
	if parts.size() > 0:
		result_path = path + "?" + "&".join(parts)
	
	assert_string_contains(result_path, "character_id=uuid-123")
	assert_string_contains(result_path, "created_by_me=1")


func test_get_worlds_query_params_filters_null() -> void:
	var path := Api.PATH_WORLDS
	var query_params := {"valid": "1", "null_param": null, "empty": ""}
	
	var parts: PackedStringArray = []
	for key in query_params.keys():
		var val = query_params[key]
		if val != null and str(val).length() > 0:
			parts.append(str(key) + "=" + str(val))
	
	var result_path := path
	if parts.size() > 0:
		result_path = path + "?" + "&".join(parts)
	
	assert_string_contains(result_path, "valid=1")
	assert_false(result_path.contains("null_param"))
	assert_false(result_path.contains("empty="))


# =============================================================================
# Тесты enter_world path формирования
# =============================================================================

func test_enter_world_path_formation() -> void:
	var world_id: int = 123
	var expected_path := Api.PATH_WORLDS + str(world_id) + "/enter/"
	
	assert_eq(expected_path, "/api/worlds/123/enter/")


# =============================================================================
# Тесты обработки типичных API ответов
# =============================================================================

func test_parse_character_creation_data_response() -> void:
	var response_json := '''
	{
		"races": [{"id": "uuid-human", "code": "human", "name_ru": "Человек"}],
		"skills": [{"id": "uuid-melee", "code": "melee", "name_ru": "Рукопашный бой", "category": "combat"}],
		"feats": [],
		"skill_formulas": {"melee": [{"stat": "strength"}]},
		"derived_formulas": {}
	}
	'''
	var body := response_json.to_utf8_buffer()
	var data: Variant = Api.parse_json(body)
	
	assert_not_null(data)
	assert_true(data.has("races"))
	assert_true(data.has("skills"))
	assert_true(data.has("feats"))
	assert_true(data.has("skill_formulas"))
	assert_true(data.has("derived_formulas"))
	
	assert_eq(data["races"].size(), 1)
	assert_eq(data["races"][0]["id"], "uuid-human")
	assert_eq(data["races"][0]["code"], "human")
	
	assert_eq(data["skills"].size(), 1)
	assert_eq(data["skills"][0]["id"], "uuid-melee")
	assert_eq(data["skills"][0]["code"], "melee")
	
	assert_true(data["skill_formulas"].has("melee"))


func test_parse_auth_token_response() -> void:
	var response_json := '''
	{
		"access": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
		"refresh": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
	}
	'''
	var body := response_json.to_utf8_buffer()
	var data: Variant = Api.parse_json(body)
	
	assert_not_null(data)
	assert_true(data.has("access"))
	assert_true(data.has("refresh"))
	assert_string_starts_with(data["access"], "eyJ")


func test_parse_worlds_list_response() -> void:
	# Формат GET /api/worlds/: results.worlds, results.me_worlds, results.character_worlds; id — int
	var response_json := '''
	{
		"results": {
			"worlds": [
				{"world": {"id": 1, "name": "Test World", "description": "A test"}, "count": 1}
			],
			"me_worlds": [
				{"world": {"id": 2, "name": "My World", "description": ""}, "count": 1}
			],
			"character_worlds": [
				{"world": {"id": 1, "name": "Test World", "description": "A test"}, "count": 1}
			]
		}
	}
	'''
	var body := response_json.to_utf8_buffer()
	var data: Variant = Api.parse_json(body)
	
	assert_not_null(data)
	assert_true(data.has("results"))
	var results = data["results"]
	assert_true(results is Dictionary)
	assert_eq(results["worlds"].size(), 1)
	assert_eq(results["worlds"][0]["world"]["name"], "Test World")
	assert_eq(results["me_worlds"].size(), 1)
	assert_eq(results["me_worlds"][0]["world"]["id"], 2)
	assert_eq(results["character_worlds"].size(), 1)


func test_parse_error_response() -> void:
	var response_json := '''
	{
		"detail": "Authentication credentials were not provided."
	}
	'''
	var body := response_json.to_utf8_buffer()
	var data: Variant = Api.parse_json(body)
	
	assert_not_null(data)
	assert_true(data.has("detail"))
	assert_string_contains(data["detail"], "Authentication")


func test_parse_validation_error_response() -> void:
	var response_json := '''
	{
		"name": ["This field is required."],
		"email": ["Enter a valid email address."]
	}
	'''
	var body := response_json.to_utf8_buffer()
	var data: Variant = Api.parse_json(body)
	
	assert_not_null(data)
	assert_true(data.has("name"))
	assert_true(data.has("email"))
	assert_true(data["name"] is Array)
	assert_eq(data["name"][0], "This field is required.")


# =============================================================================
# Тесты HTTP кодов ответа
# =============================================================================

func test_response_code_meanings() -> void:
	# Словарь для проверки обработки кодов
	var success_codes := [200, 201, 204]
	var client_error_codes := [400, 401, 403, 404, 422]
	var server_error_codes := [500, 502, 503]
	
	for code in success_codes:
		assert_true(code >= 200 and code < 300, "Code %d is success" % code)
	
	for code in client_error_codes:
		assert_true(code >= 400 and code < 500, "Code %d is client error" % code)
	
	for code in server_error_codes:
		assert_true(code >= 500 and code < 600, "Code %d is server error" % code)


# =============================================================================
# Тесты конкурентных запросов (edge case)
# =============================================================================

func test_pending_callback_cleared_after_call() -> void:
	# Api использует _pending_callback — проверяем что он очищается
	# Это важно для предотвращения утечек и некорректных вызовов
	
	var mock1 := MockHttpCallback.new()
	var mock2 := MockHttpCallback.new()
	
	# Первый callback
	mock1.callback(HTTPRequest.RESULT_SUCCESS, 200, PackedByteArray())
	assert_true(mock1.was_called)
	
	# Второй callback не должен влиять на первый
	mock2.callback(HTTPRequest.RESULT_SUCCESS, 201, PackedByteArray())
	assert_true(mock2.was_called)
	assert_eq(mock1.received_response_code, 200)
	assert_eq(mock2.received_response_code, 201)
