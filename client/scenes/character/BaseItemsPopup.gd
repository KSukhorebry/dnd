class_name BaseItemsPopup
extends CanvasLayer
## Всплывающее окно «Базовые предметы»: выезжает слева на полэкрана.
## Дерево категорий с API, категории можно разворачивать/сворачивать.

const SLIDE_DURATION := 0.2
const CATEGORY_INDENT_PX := 8
const CATEGORY_FONT_SIZE := 14
const ITEM_FONT_SIZE := 12
const ITEM_CARD_RADIUS := 6
const ITEM_CARD_SHADOW := 1

## Количество по умолчанию при взятии предмета (для нестаковых — всегда 1).
const DEFAULT_TAKE_QUANTITY := 1

@onready var _side_panel: PanelContainer = $SidePanel
@onready var _overlay: ColorRect = $Overlay
@onready var close_btn: Button = $SidePanel/Margin/VBox/HeaderRow/CloseBtn
@onready var _categories_container: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/CategoriesContainer


func _ready() -> void:
	visible = false
	_overlay.visible = false
	_overlay.gui_input.connect(_on_overlay_gui_input)
	close_btn.pressed.connect(_on_close_pressed)
	AppTheme.style_button_secondary(close_btn)
	close_btn.add_theme_font_size_override("font_size", 11)
	AppTheme.style_panel(_side_panel)
	_update_panel_offset_for_viewport()
	get_viewport().size_changed.connect(_update_panel_offset_for_viewport)


## Запрашивает дерево категорий с бэка и заполняет список.
func _fetch_categories() -> void:
	_clear_categories()
	var loading := Label.new()
	loading.name = "LoadingLabel"
	loading.text = "Загрузка..."
	loading.add_theme_font_size_override("font_size", CATEGORY_FONT_SIZE)
	_categories_container.add_child(loading)

	var headers: PackedStringArray = Auth.auth_header()
	if headers.is_empty():
		loading.text = "Нет токена"
		return
	Api.get_base_items(headers, _on_base_items_response)


func _on_base_items_response(result: int, response_code: int, body: PackedByteArray) -> void:
	_clear_categories()
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		var err := Label.new()
		err.text = "Ошибка: %s (код %d)" % [Api.network_error_message(result), response_code]
		err.add_theme_font_size_override("font_size", CATEGORY_FONT_SIZE)
		_categories_container.add_child(err)
		return
	var data = Api.parse_json(body)
	if data == null or not (data is Dictionary) or not data.has("categories"):
		var err := Label.new()
		err.text = "Неверный ответ сервера"
		err.add_theme_font_size_override("font_size", CATEGORY_FONT_SIZE)
		_categories_container.add_child(err)
		return
	var categories: Array = data["categories"]
	for cat in categories:
		_build_category_node(cat, _categories_container, 0)


func _clear_categories() -> void:
	for child in _categories_container.get_children():
		child.queue_free()


## Рекурсивно строит узел категории: заголовок (развернуть/свернуть) + дочерние категории и предметы.
func _build_category_node(category_dict: Dictionary, parent: VBoxContainer, depth: int) -> void:
	var name_str: String = category_dict.get("name", "—")
	var children_arr: Array = category_dict.get("children", [])
	var items_arr: Array = category_dict.get("items", [])
	var has_content: bool = (children_arr.size() > 0) or (items_arr.size() > 0)

	var block := VBoxContainer.new()
	block.name = "CategoryBlock"
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 3)

	var arrow := Label.new()
	arrow.name = "ExpandArrow"
	arrow.text = "▼" if has_content else " "
	arrow.custom_minimum_size.x = 10
	arrow.add_theme_font_size_override("font_size", 10)
	arrow.mouse_filter = Control.MOUSE_FILTER_STOP

	var content := MarginContainer.new()
	content.name = "CategoryContent"
	content.add_theme_constant_override("margin_left", CATEGORY_INDENT_PX)
	var content_vbox := VBoxContainer.new()
	content_vbox.add_theme_constant_override("separation", 2)
	content.add_child(content_vbox)
	content.visible = has_content

	for child_cat in children_arr:
		_build_category_node(child_cat, content_vbox, depth + 1)
	for item in items_arr:
		if item is Dictionary:
			content_vbox.add_child(_build_item_card(item as Dictionary))

	header.add_child(arrow)
	var margin := Control.new()
	margin.custom_minimum_size.x = depth * CATEGORY_INDENT_PX
	header.add_child(margin)
	var name_label := Label.new()
	name_label.text = name_str
	name_label.add_theme_font_size_override("font_size", CATEGORY_FONT_SIZE)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(name_label)

	if has_content:
		header.mouse_filter = Control.MOUSE_FILTER_STOP
		header.gui_input.connect(_on_category_header_gui_input.bind(content, arrow))

	block.add_child(header)
	block.add_child(content)
	parent.add_child(block)


## Рисует «табличку» предмета: название + характеристики (для списка базовых предметов).
func _build_item_card(item: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.name = "BaseItemCard"
	AppTheme.style_panel(card, ITEM_CARD_RADIUS, ITEM_CARD_SHADOW)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	card.add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	margin.add_child(hbox)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(vbox)

	var name_label := Label.new()
	name_label.text = str(item.get("name", "—"))
	name_label.add_theme_font_size_override("font_size", ITEM_FONT_SIZE)
	name_label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	vbox.add_child(name_label)

	var details := Label.new()
	details.text = _format_item_details(item)
	details.add_theme_font_size_override("font_size", max(9, ITEM_FONT_SIZE - 2))
	details.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(details)

	var desc_val: String = str(item.get("description", "")).strip_edges()
	if desc_val.length() > 0:
		var desc := Label.new()
		desc.text = desc_val
		desc.add_theme_font_size_override("font_size", max(9, ITEM_FONT_SIZE - 2))
		desc.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(desc)

	var take_btn := Button.new()
	take_btn.text = "Взять"
	take_btn.add_theme_font_size_override("font_size", ITEM_FONT_SIZE)
	AppTheme.style_button_secondary(take_btn)
	# Привязываем действие «Взять» к POST /api/items/instance/.
	take_btn.pressed.connect(_on_take_pressed.bind(item))
	hbox.add_child(take_btn)

	return card


## Форматирует строку характеристик предмета для «таблички».
func _format_item_details(item: Dictionary) -> String:
	var parts: Array[String] = []

	if item.has("weight_grams"):
		parts.append("Вес: %d г" % int(item.get("weight_grams", 0)))
	if item.has("volume_cm3"):
		parts.append("Объём: %d см³" % int(item.get("volume_cm3", 0)))
	if item.has("base_durability"):
		var d: float = float(item.get("base_durability", 0.0))
		parts.append("Прочн.: %s" % _fmt_float_1(d))

	var flags: Array[String] = []
	if bool(item.get("is_two_handed", false)):
		flags.append("двуручный")
	if bool(item.get("is_stackable", false)):
		flags.append("стак до %d" % int(item.get("max_stack_size", 1)))
	if flags.size() > 0:
		parts.append(" / ".join(flags))

	return " • ".join(parts)


## Формат float с 1 знаком без «лишних нулей» для целых.
func _fmt_float_1(val: float) -> String:
	var rounded := snappedf(val, 0.1)
	if absf(rounded - roundf(rounded)) < 0.00001:
		return str(int(roundf(rounded)))
	return str(rounded)


## Обработчик кнопки «Взять» для базового предмета: создаёт экземпляр в координатах персонажа
## через POST /api/items/instance/, а при успехе обновляет список предметов «Локация».
func _on_take_pressed(item: Dictionary) -> void:
	var base_item_id: int = int(item.get("id", 0))
	if base_item_id <= 0:
		return
	var world_id: int = Auth.current_world_id
	var character_id: int = Auth.current_character_id
	if world_id <= 0 or character_id <= 0:
		push_warning("Нет активного мира или персонажа для взятия предмета.")
		return
	var headers: PackedStringArray = Auth.auth_header()
	if headers.is_empty():
		push_warning("Нет токена авторизации для взятия предмета.")
		return
	Api.create_item_instance(
		base_item_id,
		world_id,
		character_id,
		DEFAULT_TAKE_QUANTITY,
		headers,
		_on_take_item_response
	)


func _on_take_item_response(
	result: int,
	response_code: int,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		return
	if response_code != 201:
		push_warning(Api.error_from_body(body, response_code))
		return
	# При успехе создаём предмет и перезагружаем список «Локация» в инвентаре.
	var parent_popup := get_parent() as CharacterInventoryPopup
	if parent_popup and parent_popup.has_method("refresh_location_items_from_api"):
		parent_popup.refresh_location_items_from_api()


func _on_category_header_gui_input(event: InputEvent, content: Control, arrow: Label) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if not mb.pressed:
		return
	content.visible = not content.visible
	arrow.text = "▼" if content.visible else "▶"


## Сдвигает панель за левый край при скрытии.
func _update_panel_offset_for_viewport() -> void:
	if not is_node_ready() or not _side_panel:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	if not visible:
		_side_panel.offset_left = -panel_width
		_side_panel.offset_right = -panel_width


func _on_overlay_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		close()


func _on_close_pressed() -> void:
	close()


## Открывает окно с анимацией выезда слева и загружает дерево категорий.
func open() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	_side_panel.offset_left = -panel_width
	_side_panel.offset_right = -panel_width
	visible = true
	_overlay.visible = true
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_side_panel, "offset_left", 0.0, SLIDE_DURATION)
	tween.parallel().tween_property(_side_panel, "offset_right", 0.0, SLIDE_DURATION)
	_fetch_categories()


## Закрывает окно с анимацией выезда влево.
func close() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_side_panel, "offset_left", -panel_width, SLIDE_DURATION)
	tween.parallel().tween_property(_side_panel, "offset_right", -panel_width, SLIDE_DURATION)
	tween.tween_callback(func() -> void:
		visible = false
		_overlay.visible = false
	)
