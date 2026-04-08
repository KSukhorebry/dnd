extends GutTest
## Unit-тесты для Auth — управление токенами и состоянием авторизации.

# Auth — это autoload (singleton), поэтому тестируем напрямую.
# Важно: восстанавливаем состояние после каждого теста.

var _original_access_token: String
var _original_refresh_token: String
var _original_pending_focus_character_id: int
var _original_current_character_id: int
var _original_current_character_name: String
var _original_current_world_id: int


func before_each() -> void:
	# Сохраняем оригинальное состояние
	_original_access_token = Auth.access_token
	_original_refresh_token = Auth.refresh_token
	_original_pending_focus_character_id = Auth.pending_focus_character_id
	_original_current_character_id = Auth.current_character_id
	_original_current_character_name = Auth.current_character_name
	_original_current_world_id = Auth.current_world_id
	
	# Очищаем состояние перед тестом
	Auth.clear()


func after_each() -> void:
	# Восстанавливаем оригинальное состояние
	Auth.access_token = _original_access_token
	Auth.refresh_token = _original_refresh_token
	Auth.pending_focus_character_id = _original_pending_focus_character_id
	Auth.current_character_id = _original_current_character_id
	Auth.current_character_name = _original_current_character_name
	Auth.current_world_id = _original_current_world_id


# =============================================================================
# is_logged_in()
# =============================================================================

func test_is_logged_in_false_when_no_token() -> void:
	Auth.access_token = ""
	assert_false(Auth.is_logged_in(), "Не авторизован без токена")


func test_is_logged_in_true_when_token_present() -> void:
	Auth.access_token = "some_access_token"
	assert_true(Auth.is_logged_in(), "Авторизован с токеном")


func test_is_logged_in_with_refresh_token_only() -> void:
	Auth.access_token = ""
	Auth.refresh_token = "some_refresh_token"
	# is_logged_in проверяет только access_token
	assert_false(Auth.is_logged_in(), "Refresh token не влияет на is_logged_in")


# =============================================================================
# auth_header()
# =============================================================================

func test_auth_header_empty_when_no_token() -> void:
	Auth.access_token = ""
	var header := Auth.auth_header()
	assert_eq(header.size(), 0, "Пустой заголовок без токена")


func test_auth_header_contains_bearer_token() -> void:
	Auth.access_token = "test_token_12345"
	var header := Auth.auth_header()
	
	assert_eq(header.size(), 1, "Один заголовок")
	assert_eq(header[0], "Authorization: Bearer test_token_12345")


func test_auth_header_with_special_characters() -> void:
	Auth.access_token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.dozjgNryP4J3jVmNHl0w5N_XgL0n3I9PlFUP0THsR8U"
	var header := Auth.auth_header()
	
	assert_string_starts_with(header[0], "Authorization: Bearer ")
	assert_string_contains(header[0], "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9")


# =============================================================================
# set_tokens()
# =============================================================================

func test_set_tokens_sets_both() -> void:
	Auth.set_tokens("new_access", "new_refresh")
	
	assert_eq(Auth.access_token, "new_access")
	assert_eq(Auth.refresh_token, "new_refresh")


func test_set_tokens_overwrites_existing() -> void:
	Auth.access_token = "old_access"
	Auth.refresh_token = "old_refresh"
	
	Auth.set_tokens("new_access", "new_refresh")
	
	assert_eq(Auth.access_token, "new_access")
	assert_eq(Auth.refresh_token, "new_refresh")


func test_set_tokens_allows_empty() -> void:
	Auth.set_tokens("", "")
	
	assert_eq(Auth.access_token, "")
	assert_eq(Auth.refresh_token, "")


# =============================================================================
# clear()
# =============================================================================

func test_clear_resets_tokens() -> void:
	Auth.access_token = "some_token"
	Auth.refresh_token = "some_refresh"
	
	Auth.clear()
	
	assert_eq(Auth.access_token, "")
	assert_eq(Auth.refresh_token, "")


func test_clear_resets_character_state() -> void:
	Auth.pending_focus_character_id = 123
	Auth.current_character_id = 456
	Auth.current_character_name = "Test Character"
	
	Auth.clear()
	
	assert_eq(Auth.pending_focus_character_id, 0)
	assert_eq(Auth.current_character_id, 0)
	assert_eq(Auth.current_character_name, "")


func test_clear_resets_world_state() -> void:
	Auth.current_world_id = 789
	
	Auth.clear()
	
	assert_eq(Auth.current_world_id, 0)


func test_clear_resets_all_fields() -> void:
	# Устанавливаем все поля
	Auth.access_token = "access"
	Auth.refresh_token = "refresh"
	Auth.pending_focus_character_id = 1
	Auth.current_character_id = 2
	Auth.current_character_name = "name"
	Auth.current_world_id = 3
	
	Auth.clear()
	
	# Все должны быть сброшены (id = 0)
	assert_eq(Auth.access_token, "")
	assert_eq(Auth.refresh_token, "")
	assert_eq(Auth.pending_focus_character_id, 0)
	assert_eq(Auth.current_character_id, 0)
	assert_eq(Auth.current_character_name, "")
	assert_eq(Auth.current_world_id, 0)


# =============================================================================
# Интеграционный тест: полный флоу авторизации
# =============================================================================

func test_auth_flow() -> void:
	# 1. Начальное состояние — не авторизован
	Auth.clear()
	assert_false(Auth.is_logged_in())
	assert_eq(Auth.auth_header().size(), 0)
	
	# 2. Логин — получаем токены
	Auth.set_tokens("access_123", "refresh_456")
	assert_true(Auth.is_logged_in())
	assert_eq(Auth.auth_header()[0], "Authorization: Bearer access_123")
	
	# 3. Выбираем персонажа
	Auth.current_character_id = 789
	Auth.current_character_name = "Hero"
	
	# 4. Входим в мир
	Auth.current_world_id = 42
	
	# 5. Логаут
	Auth.clear()
	assert_false(Auth.is_logged_in())
	assert_eq(Auth.current_character_id, 0)
	assert_eq(Auth.current_world_id, 0)


# =============================================================================
# Тесты на прямой доступ к полям
# =============================================================================

func test_direct_field_access() -> void:
	# Проверяем, что поля доступны напрямую
	Auth.access_token = "direct_access"
	assert_eq(Auth.access_token, "direct_access")
	
	Auth.current_character_id = 42
	assert_eq(Auth.current_character_id, 42)
	
	Auth.current_character_name = "Direct Name"
	assert_eq(Auth.current_character_name, "Direct Name")
	
	Auth.current_world_id = 100
	assert_eq(Auth.current_world_id, 100)
	
	Auth.pending_focus_character_id = 99
	assert_eq(Auth.pending_focus_character_id, 99)
