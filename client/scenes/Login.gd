extends BaseScreen
## Сцена входа: POST /api/auth/token/, затем GET /api/auth/me/, отображение результата.
## Оформление: тёмная тема, карточка формы, переключение полноэкранного режима (F11 / кнопка).

@onready var card: PanelContainer = $CenterContainer/Card
@onready var title_label: Label = $CenterContainer/Card/Margin/VBox/Title
@onready var username_edit: LineEdit = $CenterContainer/Card/Margin/VBox/Username
@onready var password_edit: LineEdit = $CenterContainer/Card/Margin/VBox/Password
@onready var login_btn: Button = $CenterContainer/Card/Margin/VBox/LoginButton
@onready var register_show_btn: Button = $CenterContainer/Card/Margin/VBox/RegisterShowButton
@onready var register_form: VBoxContainer = $CenterContainer/Card/Margin/VBox/RegisterForm
@onready var register_title: Label = $CenterContainer/Card/Margin/VBox/RegisterForm/RegisterTitle
@onready var email_edit: LineEdit = $CenterContainer/Card/Margin/VBox/RegisterForm/Email
@onready var register_password_edit: LineEdit = $CenterContainer/Card/Margin/VBox/RegisterForm/Password
@onready var password_confirm_edit: LineEdit = $CenterContainer/Card/Margin/VBox/RegisterForm/PasswordConfirm
@onready var register_submit_btn: Button = $CenterContainer/Card/Margin/VBox/RegisterForm/RegisterSubmitButton
@onready var back_to_login_btn: Button = $CenterContainer/Card/Margin/VBox/RegisterForm/BackToLoginButton
@onready var status_label: Label = $CenterContainer/Card/Margin/VBox/StatusLabel
@onready var background: ColorRect = $Background

var _api: Node
var _auth: Node


func _ready() -> void:
	_api = get_node("/root/Api")
	_auth = get_node("/root/Auth")
	_apply_theme()
	login_btn.pressed.connect(_on_login_pressed)
	register_show_btn.pressed.connect(_on_register_show_pressed)
	back_to_login_btn.pressed.connect(_on_back_to_login_pressed)
	register_submit_btn.pressed.connect(_on_register_pressed)
	username_edit.text_submitted.connect(_on_line_edit_submitted)
	password_edit.text_submitted.connect(_on_line_edit_submitted)
	email_edit.text_submitted.connect(_on_register_submitted)
	register_password_edit.text_submitted.connect(_on_register_submitted)
	password_confirm_edit.text_submitted.connect(_on_register_submitted)
	status_label.text = ""
	# Тестовые данные для разработки
	username_edit.text = "zubov1989@gmail.com"
	password_edit.text = "fktrcfylh"


func _apply_theme() -> void:
	AppTheme.apply_screen_background(background)
	AppTheme.style_panel(card, 12, 8)
	AppTheme.style_input(username_edit, 8, 12)
	AppTheme.style_input(password_edit, 8, 12)
	AppTheme.style_button_primary(login_btn, 8, 12)
	AppTheme.style_button_secondary(register_show_btn)
	AppTheme.apply_screen_title(title_label)
	AppTheme.apply_screen_label_muted(status_label)
	AppTheme.apply_screen_title(register_title)
	AppTheme.style_input(email_edit, 8, 12)
	AppTheme.style_input(register_password_edit, 8, 12)
	AppTheme.style_input(password_confirm_edit, 8, 12)
	AppTheme.style_button_primary(register_submit_btn, 8, 12)
	AppTheme.style_button_secondary(back_to_login_btn)


func _on_line_edit_submitted(_new_text: String) -> void:
	_on_login_pressed()


func _on_register_show_pressed() -> void:
	title_label.visible = false
	username_edit.visible = false
	password_edit.visible = false
	login_btn.visible = false
	register_show_btn.visible = false
	register_form.visible = true
	status_label.text = ""


func _on_back_to_login_pressed() -> void:
	register_form.visible = false
	title_label.visible = true
	username_edit.visible = true
	password_edit.visible = true
	login_btn.visible = true
	register_show_btn.visible = true
	status_label.text = ""


func _on_register_submitted(_new_text: String) -> void:
	_on_register_pressed()


func _on_register_pressed() -> void:
	var email := email_edit.text.strip_edges().to_lower()
	var password := register_password_edit.text
	var password_confirm := password_confirm_edit.text

	status_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	status_label.text = ""
	register_submit_btn.disabled = true

	if email.is_empty():
		_set_error("Введите почту")
		register_submit_btn.disabled = false
		return
	if password.is_empty():
		_set_error("Введите пароль")
		register_submit_btn.disabled = false
		return
	if password != password_confirm:
		_set_error("Пароли не совпадают")
		register_submit_btn.disabled = false
		return

	var body := {"email": email, "password": password, "password_confirm": password_confirm}
	_api.post_json(Api.PATH_AUTH_REGISTER, body, PackedStringArray(), _on_register_response.bind(email))


func _on_login_pressed() -> void:
	var username := username_edit.text.strip_edges()
	var password := password_edit.text

	status_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	status_label.text = ""
	login_btn.disabled = true

	if username.is_empty() or password.is_empty():
		_set_error("Введите имя пользователя и пароль")
		login_btn.disabled = false
		return

	var body := {"username": username, "password": password}
	var headers: PackedStringArray = []
	_api.post_json(Api.PATH_AUTH_TOKEN, body, headers, _on_token_response.bind(username))


func _on_register_response(result: int, response_code: int, body: PackedByteArray, email: String) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		_set_error(Api.network_error_message(result))
		register_submit_btn.disabled = false
		return
	if response_code != 201:
		_set_error(Api.error_from_body(body, response_code))
		register_submit_btn.disabled = false
		return
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK:
		_set_error("Ошибка разбора ответа сервера")
		register_submit_btn.disabled = false
		return
	var data: Variant = json.get_data()
	if not data is Dictionary:
		_set_error("Неверный формат ответа сервера")
		register_submit_btn.disabled = false
		return
	var access: String = data.get("access", "")
	var refresh: String = data.get("refresh", "")
	if access.is_empty():
		_set_error("В ответе нет access токена")
		register_submit_btn.disabled = false
		return
	_auth.set_tokens(access, refresh)
	call_deferred("_fetch_me", email)


func _on_token_response(result: int, response_code: int, body: PackedByteArray, username: String) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		_set_error(Api.network_error_message(result))
		login_btn.disabled = false
		return

	if response_code != 200:
		_set_error(Api.error_from_body(body, response_code))
		login_btn.disabled = false
		return

	var json := JSON.new()
	var err := json.parse(body.get_string_from_utf8())
	if err != OK:
		_set_error("Ошибка разбора ответа сервера")
		login_btn.disabled = false
		return

	var data: Variant = json.get_data()
	if not data is Dictionary:
		_set_error("Неверный формат ответа сервера")
		login_btn.disabled = false
		return
	var access: String = data.get("access", "")
	var refresh: String = data.get("refresh", "")
	if access.is_empty():
		_set_error("В ответе нет access токена")
		login_btn.disabled = false
		return

	_auth.set_tokens(access, refresh)
	# Второй запрос — на следующем кадре, иначе один HTTPRequest может не принять его из колбэка первого
	call_deferred("_fetch_me", username)


func _fetch_me(fallback_username: String) -> void:
	var headers: PackedStringArray = _auth.auth_header()
	_api.get_request(Api.PATH_AUTH_ME, headers, _on_me_response.bind(fallback_username))


func _on_me_response(result: int, response_code: int, body: PackedByteArray, fallback_username: String) -> void:
	login_btn.disabled = false
	register_submit_btn.disabled = false

	if result != HTTPRequest.RESULT_SUCCESS:
		_set_error(Api.network_error_message(result))
		return

	if response_code != 200:
		_set_error(Api.error_from_body(body, response_code))
		return

	var display_name := fallback_username
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) == OK:
		var data: Variant = json.get_data()
		if data is Dictionary:
			var u: Variant = data.get("username")
			if u is String and not u.is_empty():
				display_name = u
			else:
				var e: Variant = data.get("email")
				if e is String and not e.is_empty():
					display_name = e

	status_label.add_theme_color_override("font_color", AppTheme.COLOR_SUCCESS)
	status_label.text = "Вошли как %s" % display_name
	get_tree().call_deferred("change_scene_to_file", "res://scenes/character/CharacterSelect.tscn")


func _set_error(msg: String) -> void:
	status_label.add_theme_color_override("font_color", AppTheme.COLOR_ERROR)
	status_label.text = msg
