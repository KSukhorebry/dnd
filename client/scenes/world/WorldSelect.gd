extends BaseScreen
## Сцена выбора мира: три списка (все миры, созданные мной, с участием персонажа), кнопки «Назад» и «Создать новый мир».

@onready var background: ColorRect = $Background
@onready var title_label: Label = $Margin/VBox/Header/Title
@onready var character_label: Label = $Margin/VBox/Header/CharacterLabel
@onready var all_worlds_list: VBoxContainer = $Margin/VBox/Scroll/SectionsHBox/AllSection/AllScroll/AllWorldsList
@onready var my_worlds_list: VBoxContainer = $Margin/VBox/Scroll/SectionsHBox/MySection/MyScroll/MyWorldsList
@onready var character_worlds_list: VBoxContainer = $Margin/VBox/Scroll/SectionsHBox/CharSection/CharScroll/CharacterWorldsList
@onready var back_btn: Button = $Margin/VBox/Footer/BackBtn
@onready var create_world_btn: Button = $Margin/VBox/Footer/CreateWorldBtn

var _auth: Node
var _worlds_all: Array[Dictionary] = []
var _worlds_mine: Array[Dictionary] = []
var _worlds_character: Array[Dictionary] = []

const SCENE_CHARACTER_SELECT := "res://scenes/character/CharacterSelect.tscn"
const SCENE_WORLD_CREATE := "res://scenes/world/WorldCreate.tscn"
const SCENE_GAME := "res://scenes/Game.tscn"
const GameStateCache := preload("res://scripts/GameStateCache.gd")


func _ready() -> void:
	_auth = get_node("/root/Auth")
	_apply_theme()
	if Auth.current_character_name.length() > 0:
		character_label.text = "Персонаж: %s" % Auth.current_character_name
		AppTheme.apply_screen_label_muted(character_label)
	back_btn.pressed.connect(_on_back_pressed)
	create_world_btn.pressed.connect(_on_create_world_pressed)
	_refresh_worlds()


func _apply_theme() -> void:
	AppTheme.apply_screen_background(background)
	AppTheme.apply_screen_title(title_label)
	AppTheme.apply_screen_label_muted(character_label)
	AppTheme.style_button_secondary(back_btn)
	AppTheme.style_button_primary(create_world_btn, 8, 10)
	AppTheme.apply_screen_title($Margin/VBox/Scroll/SectionsHBox/AllSection/AllLabel)
	AppTheme.apply_screen_title($Margin/VBox/Scroll/SectionsHBox/MySection/MyLabel)
	AppTheme.apply_screen_title($Margin/VBox/Scroll/SectionsHBox/CharSection/CharLabel)


func _refresh_worlds() -> void:
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		Auth.clear()
		get_tree().change_scene_to_file(SCENE_CHARACTER_SELECT)
		return
	var query_params: Dictionary = {}
	var char_id: int = Auth.current_character_id
	if char_id != 0:
		query_params["character_id"] = char_id
	Api.get_worlds(query_params, headers, _on_worlds_response)


## Парсит ответ GET /api/worlds/: results.worlds, results.me_worlds, results.character_worlds.
## Каждый элемент — { "world": { id, name, description }, "count": N }. Возвращает три массива словарей мира.
func _parse_worlds_response(body: PackedByteArray) -> Array:
	var empty: Array[Dictionary] = []
	var parsed = Api.parse_json(body)
	if parsed is not Dictionary or not parsed.has("results"):
		return [empty, empty, empty]
	var results = parsed["results"]
	if results is not Dictionary:
		return [empty, empty, empty]
	var worlds: Array[Dictionary] = []
	for item in results.get("worlds", []):
		if item is Dictionary and item.has("world") and item["world"] is Dictionary:
			worlds.append(item["world"] as Dictionary)
	var me_worlds: Array[Dictionary] = []
	for item in results.get("me_worlds", []):
		if item is Dictionary and item.has("world") and item["world"] is Dictionary:
			me_worlds.append(item["world"] as Dictionary)
	var character_worlds: Array[Dictionary] = []
	for item in results.get("character_worlds", []):
		if item is Dictionary and item.has("world") and item["world"] is Dictionary:
			character_worlds.append(item["world"] as Dictionary)
	return [worlds, me_worlds, character_worlds]


func _on_worlds_response(result: int, response_code: int, body: PackedByteArray) -> void:
	if response_code == 401:
		Auth.clear()
		get_tree().change_scene_to_file(SCENE_CHARACTER_SELECT)
		return
	if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		var parsed: Array = _parse_worlds_response(body)
		_worlds_all.assign(parsed[0] as Array[Dictionary])
		_worlds_mine.assign(parsed[1] as Array[Dictionary])
		_worlds_character.assign(parsed[2] as Array[Dictionary])
	else:
		_worlds_all.clear()
		_worlds_mine.clear()
		_worlds_character.clear()
	_build_all_sections()


func _build_all_sections() -> void:
	_build_list(all_worlds_list, _worlds_all)
	_build_list(my_worlds_list, _worlds_mine)
	_build_list(character_worlds_list, _worlds_character)


func _build_list(container: VBoxContainer, worlds: Array[Dictionary]) -> void:
	for child in container.get_children():
		child.queue_free()
	for w in worlds:
		var world_id: int = int(w.get("id", 0))
		var name_str: String = str(w.get("name", "?"))
		var desc_str: String = str(w.get("description", ""))
		var row := _make_world_row(world_id, name_str, desc_str)
		container.add_child(row)


func _make_world_row(world_id: int, world_name: String, description: String) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.y = 72
	AppTheme.style_row_panel(panel, false, 8, 12)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_lbl := Label.new()
	name_lbl.text = world_name
	name_lbl.add_theme_font_size_override("font_size", 18)
	name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_lbl)
	var desc_lbl := Label.new()
	desc_lbl.text = description
	desc_lbl.add_theme_font_size_override("font_size", 14)
	desc_lbl.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(desc_lbl)
	h.add_child(v)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(spacer)

	var enter_btn := Button.new()
	enter_btn.text = "Войти"
	enter_btn.custom_minimum_size.x = 100
	AppTheme.style_button_primary(enter_btn, 8, 10)
	enter_btn.pressed.connect(_on_enter_world_pressed.bind(world_id))
	h.add_child(enter_btn)

	panel.add_child(h)
	return panel


func _on_enter_world_pressed(world_id: int) -> void:
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty() or Auth.current_character_id == 0:
		return
	Api.enter_world(world_id, Auth.current_character_id, headers, _on_enter_world_response.bind(world_id))


func _on_enter_world_response(result: int, response_code: int, body: PackedByteArray, world_id: int) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var data := _parse_enter_world_response(body)
	var coords: Dictionary = data.coordinates
	var character_formulas: Array = data.get("character_formulas", [])
	WorldPositionCache.save_position(
		world_id,
		Auth.current_character_id,
		coords.get("world_x", 0.0),
		coords.get("world_y", 0.0),
		coords.get("world_z", 0.0)
	)
	GameStateCache.save_enter_data(world_id, data.character, coords, character_formulas)
	Auth.current_world_id = world_id
	var headers: PackedStringArray = _auth.auth_header()
	Api.get_world_coordinates(world_id, headers, _on_world_coordinates_response.bind(world_id))


func _on_world_coordinates_response(_result: int, response_code: int, body: PackedByteArray, world_id: int) -> void:
	if response_code == 200:
		var list = Api.parse_json(body)
		if list is Array:
			GameStateCache.save_world_coordinates(world_id, list)
	get_tree().change_scene_to_file(SCENE_GAME)


## Парсит ответ POST /api/worlds/<id>/enter/:
## { coordinates: {world_x,y,z}, character: { ..., current_health, current_mana }, character_formulas?: [] }.
## Возвращает {character, coordinates, character_formulas}.
func _parse_enter_world_response(body: PackedByteArray) -> Dictionary:
	var empty_coords := {"world_x": 0.0, "world_y": 0.0, "world_z": 0.0}
	var empty := {"character": {}, "coordinates": empty_coords, "character_formulas": []}
	var parsed = Api.parse_json(body)
	if parsed is not Dictionary:
		return empty
	var d := parsed as Dictionary
	var coords_raw = d.get("coordinates", empty_coords)
	var coords := empty_coords.duplicate()
	if coords_raw is Dictionary:
		coords["world_x"] = float(coords_raw.get("world_x", 0.0))
		coords["world_y"] = float(coords_raw.get("world_y", 0.0))
		coords["world_z"] = float(coords_raw.get("world_z", 0.0))
	var character = d.get("character", {})
	var formulas = d.get("character_formulas", [])
	return {
		"character": character if character is Dictionary else {},
		"coordinates": coords,
		"character_formulas": formulas if formulas is Array else [],
	}


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(SCENE_CHARACTER_SELECT)


func _on_create_world_pressed() -> void:
	get_tree().change_scene_to_file(SCENE_WORLD_CREATE)
