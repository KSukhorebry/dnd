class_name SkillsSettingsPopup
extends CanvasLayer
signal closed  ## Сигнал закрытия попапа, чтобы сцена игры могла снять подсветку иконки настроек.
## Боковое меню «Настройки отображения навыков»: выезжает справа на полэкрана.
## Показывает навыки персонажа по категориям (Боевые, Социальные, Ремесленные, Магия) независимо от флага visible.

const SLIDE_DURATION := 0.2
const BAG_PANEL_FONT_SIZE := 12

const _Skills := preload("res://data/skills.gd")
const GameStateCache := preload("res://scripts/GameStateCache.gd")

@onready var _overlay: ColorRect = $Overlay
@onready var _side_panel: PanelContainer = $SidePanel
@onready var _title_label: Label = $SidePanel/Margin/VBox/HeaderRow/TitleLabel
@onready var _close_btn: Button = $SidePanel/Margin/VBox/HeaderRow/CloseBtn
@onready var _cat_combat_list: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/CatCombat/CatCombatList
@onready var _cat_social_list: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/CatSocial/CatSocialList
@onready var _cat_crafts_list: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/CatCrafts/CatCraftsList
@onready var _cat_magic_list: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/CatMagic/CatMagicList

var _api: Node
var _auth: Node
var _visible_by_skill_code: Dictionary = {}  ## Текущее состояние флага visible по коду навыка.
var _original_visible_by_skill_code: Dictionary = {}  ## Значения visible на момент открытия попапа.
var _dirty_skill_codes: Array = []  ## Коды навыков, у которых пользователь менял visible в этой сессии.


func _ready() -> void:
	_api = get_node("/root/Api")
	_auth = get_node("/root/Auth")
	visible = false
	_overlay.visible = false
	_overlay.gui_input.connect(_on_overlay_gui_input)
	_close_btn.pressed.connect(_on_close_pressed)
	_title_label.text = "Настройки отображения навыков"
	AppTheme.style_panel(_side_panel)
	AppTheme.style_button_secondary(_close_btn)
	_update_panel_offset_for_viewport()
	get_viewport().size_changed.connect(_update_panel_offset_for_viewport)


## Открыть окно для навыков персонажа.
func open_with_skills(skills: Array, character_name: String) -> void:
	_title_label.text = "Отображение навыков — %s" % character_name
	_visible_by_skill_code.clear()
	_original_visible_by_skill_code.clear()
	_dirty_skill_codes.clear()
	_rebuild_skills(skills)
	_show_panel()


func _rebuild_skills(skills: Array) -> void:
	_clear_lists()
	var by_cat := {
		_Skills.SKILL_CAT_COMBAT: _cat_combat_list,
		_Skills.SKILL_CAT_SOCIAL: _cat_social_list,
		_Skills.SKILL_CAT_CRAFTS: _cat_crafts_list,
		_Skills.SKILL_CAT_MAGIC: _cat_magic_list,
	}
	var sorted_skills: Array = skills.duplicate()
	sorted_skills.sort_custom(func(a, b):
		if not (a is Dictionary) or not (b is Dictionary):
			return false
		var ao := int(a.get("order", 0))
		var bo := int(b.get("order", 0))
		# Навыки без order (0) должны идти после отсортированных, а большие числа — выше.
		var eff_a := ao if ao != 0 else -1
		var eff_b := bo if bo != 0 else -1
		return eff_a > eff_b
	)
	for entry in sorted_skills:
		if not (entry is Dictionary):
			continue
		var skill_info = entry.get("skill", {})
		if not (skill_info is Dictionary):
			continue
		var skill_code: String = str(skill_info.get("code", ""))
		if skill_code.is_empty():
			continue
		var name_ru: String = str(skill_info.get("name_ru", ""))
		if name_ru.is_empty():
			name_ru = skill_code
		var cat: String = str(skill_info.get("category", ""))
		var list: VBoxContainer = by_cat.get(cat)
		if not list:
			continue
		var percent: Variant = entry.get("percent", null)
		var prof_code: String = _Skills.parse_level(entry.get("level", _Skills.PROF_NOVICE))
		var is_visible := bool(entry.get("visible", true))
		_visible_by_skill_code[skill_code] = is_visible
		_original_visible_by_skill_code[skill_code] = is_visible
		var row := _make_skill_row(skill_code, name_ru, prof_code, percent)
		list.add_child(row)


func _clear_lists() -> void:
	for c in [_cat_combat_list, _cat_social_list, _cat_crafts_list, _cat_magic_list]:
		if not c:
			continue
		for child in c.get_children():
			child.queue_free()


func _make_skill_row(skill_code: String, name_ru: String, prof_code: String, percent: Variant = null) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var name_lbl := Label.new()
	name_lbl.text = name_ru
	name_lbl.add_theme_font_size_override("font_size", 9)
	name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	name_lbl.custom_minimum_size.x = 90
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_apply_prof_level_color(name_lbl, prof_code)
	row.add_child(name_lbl)

	var percent_lbl := Label.new()
	percent_lbl.add_theme_font_size_override("font_size", 9)
	var base_percent: int
	if percent is int or percent is float:
		base_percent = int(percent)
	else:
		base_percent = int(_Skills.DEFAULT_SKILL_BASE + _Skills.PROFICIENCY_MODS.get(prof_code, 0))
	base_percent = clampi(base_percent, 0, 100)
	percent_lbl.text = "%d" % base_percent
	percent_lbl.custom_minimum_size.x = 32
	percent_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_prof_level_color(percent_lbl, prof_code)
	row.add_child(percent_lbl)

	var toggle_btn := Button.new()
	toggle_btn.add_theme_font_size_override("font_size", 9)
	# Фиксируем ширину, чтобы при смене текста кнопка не "прыгала".
	toggle_btn.custom_minimum_size.x = 76
	AppTheme.style_button_secondary(toggle_btn)
	_update_toggle_button_text(toggle_btn, _visible_by_skill_code.get(skill_code, true))
	toggle_btn.pressed.connect(_on_toggle_button_pressed.bind(skill_code, toggle_btn))
	row.add_child(toggle_btn)

	return row


## Подбирает цвет текста для уровня владения в попапе (подсвечиваем только текст).
func _apply_prof_level_color(lbl: Label, prof_code: String) -> void:
	var color := AppTheme.COLOR_TEXT
	if prof_code == _Skills.PROF_VETERAN:
		color = AppTheme.COLOR_VETERAN
	elif prof_code == _Skills.PROF_MASTER:
		color = AppTheme.COLOR_MASTER
	lbl.add_theme_color_override("font_color", color)


func _update_toggle_button_text(btn: Button, is_visible: bool) -> void:
	btn.text = "Скрыть" if is_visible else "Отображать"


## Обработчик кнопки отображения: локально меняет состояние, помечает навык как изменённый
## и сразу уведомляет сцену игры (как раньше, при прямом запросе).
func _on_toggle_button_pressed(skill_code: String, btn: Button) -> void:
	var current: bool = _visible_by_skill_code.get(skill_code, true)
	var next_visible := not current
	_visible_by_skill_code[skill_code] = next_visible
	_update_toggle_button_text(btn, next_visible)
	if not _dirty_skill_codes.has(skill_code):
		_dirty_skill_codes.append(skill_code)
	# Мгновенно обновляем кэш и основную сцену, чтобы UI «скиллов» реагировал сразу.
	_notify_game_about_visibility_change(skill_code, next_visible)


## Патчит кэш enter-data и даёт знать сцене игры об изменении видимости навыка.
func _notify_game_about_visibility_change(skill_code: String, is_visible: bool) -> void:
	var world_id: int = Auth.current_world_id
	var char_id: int = Auth.current_character_id
	if world_id <= 0 or char_id <= 0:
		return
	GameStateCache.patch_cached_skill_visibility(world_id, char_id, skill_code, is_visible)
	var game := get_tree().current_scene
	if game and game.has_method("on_skill_visibility_changed"):
		game.call_deferred("on_skill_visibility_changed", skill_code, is_visible)


## callback для пакетного сохранения видимости; при ошибке откатывает изменения и показывает сообщение.
func _on_set_visibility_response(
	result: int,
	response_code: int,
	body: PackedByteArray,
	char_id: int,
	items: Array
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		# При сетевой ошибке откатываем все изменённые навыки к исходному состоянию.
		for code in _dirty_skill_codes:
			var prev_visible: bool = _original_visible_by_skill_code.get(code, _visible_by_skill_code.get(code, true))
			_visible_by_skill_code[code] = prev_visible
			_notify_game_about_visibility_change(str(code), prev_visible)
		_dirty_skill_codes.clear()
		return
	if response_code != 200:
		push_warning(Api.error_from_body(body, response_code))
		for code in _dirty_skill_codes:
			var prev_visible: bool = _original_visible_by_skill_code.get(code, _visible_by_skill_code.get(code, true))
			_visible_by_skill_code[code] = prev_visible
			_notify_game_about_visibility_change(str(code), prev_visible)
		_dirty_skill_codes.clear()
		return
	# success: считаем отправленные значения источником истины и обновляем оригинальные флаги.
	for item in items:
		if not (item is Dictionary):
			continue
		var code: String = str(item.get("code", ""))
		if code.is_empty():
			continue
		var next_visible: bool = bool(item.get("visible", true))
		_original_visible_by_skill_code[code] = next_visible
		if _dirty_skill_codes.has(code):
			_dirty_skill_codes.erase(code)
	# success: локальное и основной UI уже обновлены по кликам; здесь только фиксируем _original_visible_by_skill_code.


func _update_panel_offset_for_viewport() -> void:
	if not is_node_ready() or not _side_panel:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	if not visible:
		_side_panel.offset_left = panel_width
		_side_panel.offset_right = panel_width


func _on_overlay_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_close_panel()


func _on_close_pressed() -> void:
	_close_panel()


func _show_panel() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	_side_panel.offset_left = panel_width
	_side_panel.offset_right = 0.0
	visible = true
	_overlay.visible = true
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_side_panel, "offset_left", 0.0, SLIDE_DURATION)


func _close_panel() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_side_panel, "offset_left", panel_width, SLIDE_DURATION)
	tween.tween_callback(func() -> void:
		# Перед окончательным закрытием отправляем изменения видимости на сервер (если они есть).
		_submit_visibility_changes()
		visible = false
		_overlay.visible = false
		# Сообщаем внешнему коду (сцена игры), что попап закрыт.
		closed.emit()
	)


## Собирает все изменённые навыки и отправляет один запрос на сохранение видимости.
func _submit_visibility_changes() -> void:
	if _dirty_skill_codes.is_empty():
		return
	var char_id: int = Auth.current_character_id
	if char_id <= 0:
		push_warning("Не выбран персонаж (character_id=0)")
		_dirty_skill_codes.clear()
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		push_warning("Нет авторизации")
		_dirty_skill_codes.clear()
		return

	var items: Array = []
	for code in _dirty_skill_codes:
		var c: String = str(code)
		if c.is_empty():
			continue
		var vis: bool = _visible_by_skill_code.get(c, _original_visible_by_skill_code.get(c, true))
		items.append({"code": c, "visible": vis})
	if items.is_empty():
		_dirty_skill_codes.clear()
		return

	_api.set_character_skills_visibility(
		char_id,
		items,
		headers,
		_on_set_visibility_response.bind(char_id, items)
	)
