extends BaseScreen
## Меню выбора персонажа: заголовок с счётчиком, список слотов (персонаж / +), футер.

@onready var background: ColorRect = $Background
@onready var title_label: Label = $Margin/HBox/RightPanel/Header/Title
@onready var count_label: Label = $Margin/HBox/RightPanel/Header/CountLabel
@onready var card: PanelContainer = $Margin/HBox/RightPanel/Card
@onready var characters_list: VBoxContainer = $Margin/HBox/RightPanel/Card/CardMargin/Scroll/CharactersList
@onready var logout_btn: Button = $Margin/HBox/RightPanel/Footer/LogoutBtn

var _characters: Array[Dictionary] = []  # [{id, name, age, gender, race, level}]
var _selected_index: int = -1
var _inventory_popup: CharacterInventoryPopup

const SCENE_CHARACTER_CREATE := "res://scenes/character/CharacterCreate.tscn"
const SCENE_CHARACTER_INVENTORY_POPUP := "res://scenes/character/CharacterInventoryPopup.tscn"
const SCENE_LOGIN := "res://scenes/Login.tscn"
const SCENE_WORLD_SELECT := "res://scenes/world/WorldSelect.tscn"

const ROW_HEIGHT := 56
const ICON_SIZE := 40
const BUTTON_INVENTORY_WIDTH := 88
const BUTTON_ENTER_WIDTH := 80


func _ready() -> void:
	_apply_theme()
	logout_btn.pressed.connect(_on_logout_pressed)
	var inventory_scene: PackedScene = load(SCENE_CHARACTER_INVENTORY_POPUP) as PackedScene
	if inventory_scene:
		_inventory_popup = inventory_scene.instantiate() as CharacterInventoryPopup
		add_child(_inventory_popup)
	else:
		push_error("Не удалось загрузить сцену инвентаря: %s" % SCENE_CHARACTER_INVENTORY_POPUP)
	_refresh_characters()


func _apply_theme() -> void:
	AppTheme.apply_screen_background(background)
	AppTheme.style_panel(card, 12)
	AppTheme.apply_screen_title(title_label)
	AppTheme.apply_screen_label_muted(count_label)
	AppTheme.style_button_secondary(logout_btn)


func _refresh_characters() -> void:
	var headers: PackedStringArray = Auth.auth_header()
	if headers.is_empty():
		Auth.clear()
		get_tree().change_scene_to_file(SCENE_LOGIN)
		return
	Api.get_request(Api.PATH_CHARACTERS, headers, _on_characters_response)


func _on_characters_response(result: int, response_code: int, body: PackedByteArray) -> void:
	if response_code == 401:
		Auth.clear()
		get_tree().change_scene_to_file(SCENE_LOGIN)
		return
	_characters = []
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var parsed = Api.parse_json(body)
		if parsed is Dictionary and parsed.has("results"):
			_characters.assign(parsed["results"])
		elif parsed is Array:
			_characters.assign(parsed)
	_selected_index = -1
	var focus_id: int = Auth.pending_focus_character_id
	Auth.pending_focus_character_id = 0
	if focus_id != 0:
		for i in range(_characters.size()):
			if int(_characters[i].get("id", 0)) == focus_id:
				_selected_index = i
				break
	_build_list()


func _character_subtitle(ch: Dictionary) -> String:
	"""Собирает подзаголовок строки: возраст, пол, раса (id)."""
	var parts: PackedStringArray = []
	if ch.has("age"):
		parts.append("Возраст: %d" % int(ch["age"]))
	if ch.has("gender"):
		var g: String = str(ch["gender"])
		if g == "male":
			parts.append("Муж.")
		elif g == "female":
			parts.append("Жен.")
		else:
			parts.append(g)
	if ch.has("race_name"):
		parts.append(str(ch["race_name"]))
	return ", ".join(parts)


func _scroll_to_control(control: Control) -> void:
	var scroll: ScrollContainer = control.get_parent().get_parent() as ScrollContainer
	if scroll:
		scroll.ensure_control_visible(control)


func _build_list() -> void:
	for child in characters_list.get_children():
		child.queue_free()

	var n := _characters.size()
	count_label.text = str(n)

	for i in range(n):
		var ch: Dictionary = _characters[i]
		var subtitle: String = _character_subtitle(ch)
		var row := _make_character_row(i, ch.get("name", "?"), ch.get("level", 1), subtitle)
		characters_list.add_child(row)

	# Слот "+" — создать персонажа
	var add_row := _make_add_row()
	characters_list.add_child(add_row)

	if _selected_index >= 0 and _selected_index < n:
		var row_control: Control = characters_list.get_child(_selected_index)
		call_deferred("_scroll_to_control", row_control)


func _make_character_row(index: int, char_name: String, level: int, subtitle: String) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = ROW_HEIGHT
	AppTheme.style_row_panel(panel, index == _selected_index, 8, 12)

	var row_h := HBoxContainer.new()
	row_h.add_theme_constant_override("separation", 16)
	row_h.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var icon := _make_character_icon()
	row_h.add_child(icon)

	var info_block := _make_character_info_block(char_name, level, subtitle)
	row_h.add_child(info_block)

	if index == _selected_index:
		row_h.add_child(_make_action_buttons_row())

	panel.add_child(row_h)
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.gui_input.connect(_on_row_gui_input.bind(index))
	return panel


func _make_character_icon() -> ColorRect:
	var icon := ColorRect.new()
	icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	icon.color = Color(1, 1, 1, 0.12)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _make_character_info_block(char_name: String, level: int, subtitle: String) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size.x = 0

	var name_lbl := Label.new()
	name_lbl.text = "Ур. %d %s" % [level, char_name]
	name_lbl.add_theme_font_size_override("font_size", 18)
	name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.clip_text = true
	v.add_child(name_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = subtitle
	sub_lbl.add_theme_font_size_override("font_size", 14)
	sub_lbl.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_lbl.clip_text = true
	v.add_child(sub_lbl)
	return v


func _make_action_buttons_row() -> HBoxContainer:
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var enter_btn := Button.new()
	enter_btn.text = "Войти"
	enter_btn.custom_minimum_size.x = BUTTON_ENTER_WIDTH
	AppTheme.style_button_primary(enter_btn, 8, 10)
	enter_btn.pressed.connect(_on_enter_pressed)
	btn_row.add_child(enter_btn)
	return btn_row


func _on_row_gui_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_selected_index = index
			_build_list()


func _on_enter_pressed() -> void:
	if _selected_index < 0 or _selected_index >= _characters.size():
		return
	var ch: Dictionary = _characters[_selected_index]
	Auth.current_character_id = int(ch.get("id", 0))
	Auth.current_character_name = str(ch.get("name", ""))
	get_tree().change_scene_to_file(SCENE_WORLD_SELECT)


func _on_inventory_pressed() -> void:
	if _selected_index < 0 or _selected_index >= _characters.size():
		return
	if not _inventory_popup:
		return
	var ch: Dictionary = _characters[_selected_index]
	var char_id: int = int(ch.get("id", 0))
	var char_name: String = str(ch.get("name", ""))
	_inventory_popup.open_for_character(char_id, char_name)


func _make_add_row() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = ROW_HEIGHT
	AppTheme.style_row_panel(panel, false, 8, 12)

	var btn := Button.new()
	btn.flat = true
	btn.text = "+"
	btn.add_theme_font_size_override("font_size", 28)
	btn.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	var btn_sb := StyleBoxFlat.new()
	btn_sb.bg_color = Color(0, 0, 0, 0)
	btn.add_theme_stylebox_override("normal", btn_sb)
	btn.add_theme_stylebox_override("hover", btn_sb.duplicate())
	btn.add_theme_stylebox_override("pressed", btn_sb.duplicate())
	btn.pressed.connect(_on_create_pressed)
	panel.add_child(btn)
	return panel


func _on_create_pressed() -> void:
	get_tree().change_scene_to_file(SCENE_CHARACTER_CREATE)


func _on_logout_pressed() -> void:
	Auth.clear()
	get_tree().change_scene_to_file(SCENE_LOGIN)
