extends BaseScreen
## Создание мира: форма «Название», «Описание», кнопка «Создать».

@onready var background: ColorRect = $Background
@onready var title_label: Label = $Margin/VBox/Header/Title
@onready var back_btn: Button = $Margin/VBox/Header/BackBtn
@onready var card: PanelContainer = $Margin/VBox/Card
@onready var name_label: Label = $Margin/VBox/Card/CardMargin/FormVBox/NameLabel
@onready var name_edit: LineEdit = $Margin/VBox/Card/CardMargin/FormVBox/NameEdit
@onready var desc_label: Label = $Margin/VBox/Card/CardMargin/FormVBox/DescLabel
@onready var desc_edit: TextEdit = $Margin/VBox/Card/CardMargin/FormVBox/DescEdit
@onready var create_btn: Button = $Margin/VBox/Card/CardMargin/FormVBox/CreateBtn

var _auth: Node

const SCENE_WORLD_SELECT := "res://scenes/world/WorldSelect.tscn"


func _ready() -> void:
	_auth = get_node("/root/Auth")
	_apply_theme()
	back_btn.pressed.connect(_on_back_pressed)
	create_btn.pressed.connect(_on_create_pressed)


func _apply_theme() -> void:
	AppTheme.apply_screen_background(background)
	AppTheme.apply_screen_title(title_label)
	AppTheme.apply_screen_title(name_label)
	AppTheme.apply_screen_title(desc_label)
	AppTheme.style_panel(card, 12)
	AppTheme.style_button_secondary(back_btn)
	AppTheme.style_button_primary(create_btn, 8, 10)
	AppTheme.style_input(name_edit)
	AppTheme.style_input(desc_edit)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(SCENE_WORLD_SELECT)


func _on_create_pressed() -> void:
	var name_str: String = name_edit.text.strip_edges()
	if name_str.is_empty():
		name_edit.placeholder_text = "Введите название мира"
		return
	var desc_str: String = desc_edit.text.strip_edges()
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		Auth.clear()
		get_tree().change_scene_to_file("res://scenes/Login.tscn")
		return
	var payload := {"name": name_str, "description": desc_str}
	Api.create_world(payload, headers, _on_create_response)


func _on_create_response(result: int, response_code: int, _body: PackedByteArray) -> void:
	if response_code == 401:
		Auth.clear()
		get_tree().change_scene_to_file("res://scenes/Login.tscn")
		return
	if result == HTTPRequest.RESULT_SUCCESS and response_code in [200, 201]:
		get_tree().change_scene_to_file(SCENE_WORLD_SELECT)
	else:
		create_btn.text = "Ошибка. Повторить?"
