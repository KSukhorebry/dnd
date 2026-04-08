class_name CharacterInventoryPopup
extends CanvasLayer
## Боковое меню «Инвентарь»: выезжает справа на полэкрана.
## Заголовок, блок сумок (Всё/Руки), хранилища (Всё), 8 зон тела.

enum BagType { ALL, HANDS }

const ZONE_COUNT := 8
const ZONE_NAMES: Dictionary = {
	1: "Голова и шея",
	2: "Верхняя часть корпуса",
	3: "Живот и поясница",
	4: "Таз и пах",
	5: "Плечи / Верх рук",
	6: "Предплечья и кисти",
	7: "Бёдра / Верх ног",
	8: "Голени и стопы",
}
const BAG_BUTTON_LABELS: Dictionary = {
	BagType.ALL: "Всё",
	BagType.HANDS: "Руки",
}

enum StorageType { ALL, LOCATION }

const BAG_PANEL_FONT_SIZE := 12
const SLIDE_DURATION := 0.2
const SCENE_BASE_ITEMS_POPUP := "res://scenes/character/BaseItemsPopup.tscn"

@onready var title_label: Label = $SidePanel/Margin/VBox/HeaderRow/TitleLabel
@onready var base_items_btn: Button = $SidePanel/Margin/VBox/HeaderRow/BaseItemsBtn
@onready var close_btn: Button = $SidePanel/Margin/VBox/HeaderRow/CloseBtn
@onready var inventory_manager: InventoryManager = $InventoryManager
@onready var _side_panel: PanelContainer = $SidePanel
@onready var _overlay: ColorRect = $Overlay
@onready var _grid: GridContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/GridContainer
@onready var _bags_list_container: VBoxContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/BagsListPanel/BagsListMargin/BagsListVBox/BagsListScroll/BagsListContainer
@onready var _bag_btn_all: Button = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/BagsButtonsVBox/BagBtnAll
@onready var _bag_btn_hands: Button = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/BagsButtonsVBox/BagBtnHands
@onready var _bags_buttons_vbox: VBoxContainer = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/BagsButtonsVBox
@onready var _storage_btn_all: Button = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/StorageButtonsVBox/StorageBtnAll
@onready var _storage_btn_location: Button = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/StorageButtonsVBox/StorageBtnLocation
@onready var _bag_items_container: VBoxContainer = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/BagItemsPanel/BagItemsScroll/BagItemsMargin/BagItemsContainer
@onready var _storage_items_container: VBoxContainer = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/StorageItemsPanel/StorageItemsScroll/StorageItemsMargin/StorageItemsContainer

## Список контейнеров предметов по зонам 1–8 (VBoxContainer).
var _zone_item_containers: Array[VBoxContainer] = []
var _selected_bag_id: int = BagType.ALL
var _bag_buttons: Array[Button] = []
var _selected_storage_id: int = StorageType.ALL
var _storage_buttons: Array[Button] = []

## ID персонажа, для которого открыт инвентарь; список предметов с API. 0 = не открыт.
var _character_id: int = 0
var _inventory_items: Array = []

## Действия предметов персонажа (из API), кэшируются в localStorage / user://.
var _item_actions: Array = []

## Строка «С базы: …» над блоком сумок — для отладки.
var _db_line_label: Label

## Всплывающее окно «Базовые предметы» (выезжает слева).
var _base_items_popup

## Автолоады Api/Auth для запросов и заголовков авторизации.
var _api: Node
var _auth: Node

## «Меню действий» — кастомная всплывающая панель с действиями предмета
## (ПКМ на предмете в инвентаре). Без перехвата фокуса.
var _action_menu_overlay: ColorRect
var _action_menu_panel: PanelContainer
var _action_menu_item_label: Label
## Контейнер для кнопок (Надеть/Снять + действия из API), пересобирается при открытии меню.
var _action_menu_buttons_container: VBoxContainer
var _context_menu_item_meta: Dictionary = {}
## Подменю пресетов ношения (flyout при наведении на equip-кнопку).
var _preset_submenu_panel: PanelContainer
var _preset_submenu_container: VBoxContainer
var _preset_submenu_hover_btn: Button = null

## Предметы на земле в локации персонажа (ответ /api/items/ground/).
var _location_items: Array = []


func _ready() -> void:
	visible = false
	_overlay.visible = false
	_overlay.gui_input.connect(_on_overlay_gui_input)
	close_btn.pressed.connect(_on_close_pressed)
	base_items_btn.pressed.connect(_on_base_items_pressed)
	_api = get_node("/root/Api")
	_auth = get_node("/root/Auth")
	AppTheme.style_button_secondary(close_btn)
	AppTheme.style_button_secondary(base_items_btn)
	_init_base_items_popup()
	AppTheme.style_panel(_side_panel)
	_update_panel_offset_for_viewport()
	get_viewport().size_changed.connect(_update_panel_offset_for_viewport)
	var vbox: Control = $SidePanel/Margin/VBox
	_db_line_label = Label.new()
	_db_line_label.name = "DbLineLabel"
	_db_line_label.text = "С базы: —"
	_db_line_label.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
	vbox.add_child(_db_line_label)
	vbox.move_child(_db_line_label, 1)
	if _bag_btn_all and _bag_btn_hands and _bag_items_container:
		_bag_buttons = [_bag_btn_all, _bag_btn_hands]
		for i in _bag_buttons.size():
			AppTheme.style_button_secondary(_bag_buttons[i])
			_bag_buttons[i].add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
			_bag_buttons[i].pressed.connect(_on_bag_button_pressed.bind(i))
		_refresh_bag_items(_selected_bag_id)
	if _storage_btn_all and _storage_btn_location and _storage_items_container:
		_storage_buttons = [_storage_btn_all, _storage_btn_location]
		for i in _storage_buttons.size():
			AppTheme.style_button_secondary(_storage_buttons[i])
			_storage_buttons[i].add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
			_storage_buttons[i].pressed.connect(_on_storage_button_pressed.bind(i))
		_refresh_storage_items(_selected_storage_id)
	_build_zone_containers_refs()
	_refresh_bags_list()
	_setup_item_context_menu()
	set_process_input(true)
	_apply_popup_inventory_theme()


## Применяет тот же визуальный стиль, что и таб «Инвентарь» в сцене Game:
## карточки зон тела и блока «Сумки» выглядят как тёмные панели.
func _apply_popup_inventory_theme() -> void:
	# Блок сумок/хранилища сверху.
	var bags_block: PanelContainer = $SidePanel/Margin/VBox/BagsBlock
	var bag_items_panel: PanelContainer = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/BagItemsPanel
	var storage_items_panel: PanelContainer = $SidePanel/Margin/VBox/BagsBlock/BagsMargin/BagsHBox/StorageItemsPanel
	var bags_list_panel: PanelContainer = $SidePanel/Margin/VBox/ScrollContainer/ContentHBox/BagsListPanel

	var panels: Array[PanelContainer] = []
	for p in [bags_block, bag_items_panel, storage_items_panel, bags_list_panel]:
		if p:
			panels.append(p)

	# Зоны тела 1–8: внутренняя панель каждой зоны.
	if _grid:
		for zone_id in range(1, ZONE_COUNT + 1):
			var zone: Node = _grid.get_node_or_null("Zone%d" % zone_id)
			if not zone:
				continue
			var slot_panel: PanelContainer = zone.get_node_or_null("PanelContainer") as PanelContainer
			if slot_panel:
				panels.append(slot_panel)

	for p in panels:
		AppTheme.style_panel(p, 8, 2)



const ACTION_MENU_LABEL_FONT_SIZE := 10
const ACTION_MENU_BUTTON_FONT_SIZE := 10
const ACTION_MENU_BUTTON_MARGIN := 4

## Создаёт панель меню действий и оверлей для закрытия по клику снаружи.
func _setup_item_context_menu() -> void:
	_action_menu_overlay = ColorRect.new()
	_action_menu_overlay.name = "ActionMenuOverlay"
	_action_menu_overlay.anchors_preset = Control.PRESET_FULL_RECT
	_action_menu_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_action_menu_overlay.color = Color(0, 0, 0, 0)
	_action_menu_overlay.visible = false
	_action_menu_overlay.gui_input.connect(_on_action_menu_overlay_gui_input)
	add_child(_action_menu_overlay)

	_action_menu_panel = PanelContainer.new()
	_action_menu_panel.name = "ActionMenuPanel"
	_action_menu_panel.visible = false
	_action_menu_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	# Высота и ширина «как у контента»: минимум 0 — размер берётся из дочернего VBox (label + кнопки).
	_action_menu_panel.custom_minimum_size = Vector2(0, 0)
	AppTheme.style_panel(_action_menu_panel, 6, 2)
	add_child(_action_menu_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 5)
	margin.add_theme_constant_override("margin_right", 5)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	_action_menu_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	margin.add_child(vbox)

	_action_menu_item_label = Label.new()
	_action_menu_item_label.name = "ItemNameLabel"
	_action_menu_item_label.add_theme_font_size_override("font_size", ACTION_MENU_LABEL_FONT_SIZE)
	_action_menu_item_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	vbox.add_child(_action_menu_item_label)

	_action_menu_buttons_container = VBoxContainer.new()
	_action_menu_buttons_container.name = "ActionMenuButtons"
	_action_menu_buttons_container.add_theme_constant_override("separation", 2)
	vbox.add_child(_action_menu_buttons_container)

	# Подменю пресетов ношения (flyout справа от equip-кнопки).
	_preset_submenu_panel = PanelContainer.new()
	_preset_submenu_panel.name = "PresetSubmenuPanel"
	_preset_submenu_panel.visible = false
	_preset_submenu_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_preset_submenu_panel.custom_minimum_size = Vector2(0, 0)
	AppTheme.style_panel(_preset_submenu_panel, 6, 2)
	_preset_submenu_panel.mouse_exited.connect(_on_preset_submenu_mouse_exited)
	add_child(_preset_submenu_panel)

	var sub_margin := MarginContainer.new()
	sub_margin.add_theme_constant_override("margin_left", 5)
	sub_margin.add_theme_constant_override("margin_right", 5)
	sub_margin.add_theme_constant_override("margin_top", 4)
	sub_margin.add_theme_constant_override("margin_bottom", 4)
	_preset_submenu_panel.add_child(sub_margin)

	_preset_submenu_container = VBoxContainer.new()
	_preset_submenu_container.name = "PresetSubmenuButtons"
	_preset_submenu_container.add_theme_constant_override("separation", 2)
	sub_margin.add_child(_preset_submenu_container)


## Минимальная ширина кнопок по самой длинной надписи, уменьшена на 30%.
func _action_menu_button_min_width() -> int:
	var longest: String = "Надеть"
	var font: Font = ThemeDB.fallback_font
	var text_size: Vector2 = font.get_string_size(longest, HORIZONTAL_ALIGNMENT_LEFT, -1, ACTION_MENU_BUTTON_FONT_SIZE)
	var full_width: int = int(text_size.x) + ACTION_MENU_BUTTON_MARGIN * 2
	return int(full_width * 0.7)


## Имя предмета из контекста для сопоставления с действиями API (base_item.name).
func _get_context_item_name_for_actions() -> String:
	var t: String = _context_menu_item_meta.get("type", "")
	if t == "bag" or t == "storage":
		var row: Dictionary = _context_menu_item_meta.get("row", {})
		return str(row.get("name", row.get("base_item_name", "")))
	if t == "zone":
		var item: Resource = _context_menu_item_meta.get("item", null)
		if item != null and "display_name" in item:
			var v: Variant = item.get("display_name")
			return str(v) if v != null else ""
	return ""


## Извлекает массив available_actions из данных предмета в контексте меню действий.
func _get_context_item_available_actions() -> Array:
	var t: String = _context_menu_item_meta.get("type", "")
	if t == "bag" or t == "storage":
		var row: Dictionary = _context_menu_item_meta.get("row", {})
		var actions: Variant = row.get("available_actions", [])
		return actions if actions is Array else []
	if t == "zone":
		var raw: Variant = _context_menu_item_meta.get("raw", null)
		if raw is Dictionary:
			var actions: Variant = (raw as Dictionary).get("available_actions", [])
			return actions if actions is Array else []
	return []



## Вычисляет эффективную стоимость AP: ap_cost_override (если задан), иначе base_ap_cost.
func _get_action_effective_ap(action_entry: Dictionary) -> int:
	var override: Variant = action_entry.get("ap_cost_override", null)
	if override != null and override is int:
		return int(override)
	if override != null and override is float:
		return int(override)
	return int(action_entry.get("base_ap_cost", 0))


## Добавляет кнопку в меню действий и подключает callback при нажатии.
func _add_action_menu_button(text: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", ACTION_MENU_BUTTON_FONT_SIZE)
	_style_action_menu_button(btn)
	btn.custom_minimum_size.x = _action_menu_button_min_width()
	btn.pressed.connect(callback)
	_action_menu_buttons_container.add_child(btn)


## Стиль кнопок меню действий: компактные (малый отступ), как secondary.
func _style_action_menu_button(btn: Button) -> void:
	AppTheme.style_button_secondary(btn)
	for state in ["normal", "hover", "pressed"]:
		var sb: StyleBox = btn.get_theme_stylebox(state)
		if sb is StyleBoxFlat:
			var sb_small: StyleBoxFlat = (sb as StyleBoxFlat).duplicate()
			sb_small.set_content_margin_all(ACTION_MENU_BUTTON_MARGIN)
			btn.add_theme_stylebox_override(state, sb_small)


## Закрытие меню действий по ЛКМ вне панели (обработка на уровне ввода, не зависит от overlay).
func _input(event: InputEvent) -> void:
	if not _action_menu_panel.visible:
		return
	if not event is InputEventMouseButton:
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var panel_rect: Rect2 = _action_menu_panel.get_global_rect()
	var sub_rect: Rect2 = _preset_submenu_panel.get_global_rect()
	var in_main: bool = panel_rect.has_point(mb.global_position)
	var in_sub: bool = _preset_submenu_panel.visible and sub_rect.has_point(mb.global_position)
	if not in_main and not in_sub:
		_close_action_menu()


## Сдвигает панель за край экрана при скрытии; вызывается при resize и при инициализации.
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


func _build_zone_containers_refs() -> void:
	_zone_item_containers.clear()
	for zone_id in range(1, ZONE_COUNT + 1):
		var zone_node: Node = _grid.get_node("Zone%d" % zone_id)
		var zone_label: Label = zone_node.get_node("ZoneLabel") as Label
		if zone_label != null and zone_id in ZONE_NAMES:
			zone_label.text = ZONE_NAMES[zone_id]
			zone_label.add_theme_font_size_override("font_size", 12)
		var panel: PanelContainer = zone_node.get_node("PanelContainer") as PanelContainer
		var items_container: VBoxContainer = panel.get_node("ItemsContainer") as VBoxContainer
		# Оборачиваем ItemsContainer в MarginContainer для отступов внутри панели.
		var margin_wrap := MarginContainer.new()
		margin_wrap.name = "MarginWrap"
		margin_wrap.add_theme_constant_override("margin_left", 6)
		margin_wrap.add_theme_constant_override("margin_right", 6)
		margin_wrap.add_theme_constant_override("margin_top", 4)
		margin_wrap.add_theme_constant_override("margin_bottom", 4)
		margin_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		margin_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.remove_child(items_container)
		panel.add_child(margin_wrap)
		margin_wrap.add_child(items_container)
		_zone_item_containers.append(items_container)


## Заполняет список «Сумки» справа внизу: экипированные предметы с occupies_bag_slot.
func _refresh_bags_list() -> void:
	if not _bags_list_container:
		return
	for child in _bags_list_container.get_children():
		child.queue_free()
	var names: Array = []
	var meta_list: Array = []
	for idx in _inventory_items.size():
		var row: Dictionary = _inventory_items[idx] as Dictionary
		if not row.get("is_equipped", false):
			continue
		# Проверяем occupies_bag_slot у текущего пресета ношения.
		var preset_id: Variant = row.get("current_wear_preset_id", null)
		if preset_id == null:
			continue
		var base_item_data: Variant = row.get("base_item", {})
		if not (base_item_data is Dictionary):
			continue
		var all_presets: Variant = (base_item_data as Dictionary).get("wear_presets", [])
		var occupies_bag: bool = false
		if all_presets is Array:
			for p in all_presets:
				if p is Dictionary and int((p as Dictionary).get("id", 0)) == int(preset_id):
					occupies_bag = (p as Dictionary).get("occupies_bag_slot", false)
					break
		if occupies_bag:
			var item_name: String = str(row.get("name", "—"))
			names.append(item_name)
			meta_list.append({type = "bag", index = idx, row = row})
	if names.is_empty():
		names = ["— пусто —"]
	_add_stub_labels(_bags_list_container, names, meta_list)


## Включает на элементе контекстное меню по ПКМ (сохраняет meta и подключает gui_input).
func _attach_item_context(control: Control, meta_dict: Dictionary) -> void:
	control.set_meta("item_context", meta_dict)
	control.mouse_filter = Control.MOUSE_FILTER_STOP
	control.gui_input.connect(_on_item_gui_input.bind(control))


func _on_item_gui_input(event: InputEvent, item_control: Control) -> void:
	if not event is InputEventMouseButton:
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_RIGHT:
		return
	if not item_control.has_meta("item_context"):
		return
	item_control.accept_event()
	_context_menu_item_meta = item_control.get_meta("item_context")
	_rebuild_action_menu_panel()
	_action_menu_panel.position = mb.global_position
	_action_menu_overlay.visible = true
	_action_menu_panel.visible = true
	_apply_action_menu_size_and_clamp.call_deferred()


func _on_action_menu_overlay_gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	_close_action_menu()
	_action_menu_overlay.accept_event()


## Обновляет название предмета и кнопки меню действий (Надеть/Снять + available_actions).
func _rebuild_action_menu_panel() -> void:
	_action_menu_item_label.text = _get_context_item_display_name()
	for child in _action_menu_buttons_container.get_children():
		_action_menu_buttons_container.remove_child(child)
		child.queue_free()
	var actions: Array = _get_context_item_available_actions()
	for action_entry in actions:
		var action_name: String = str(action_entry.get("action_name", ""))
		var action_category: String = str(action_entry.get("action_category", ""))
		var ap: int = _get_action_effective_ap(action_entry)
		# Пресеты ношения: резолвим wear_preset_ids из base_item.wear_presets.
		var preset_ids: Variant = action_entry.get("wear_preset_ids", [])
		var presets: Array = []
		if preset_ids is Array:
			var all_presets: Variant = _context_menu_item_meta.get("row", {}).get("wear_presets", [])
			if all_presets is Array:
				for pid in preset_ids:
					for p in all_presets:
						if p is Dictionary and int((p as Dictionary).get("id", 0)) == int(pid):
							presets.append(p)
							break
		# Equip-действия с пресетами — кнопка со стрелкой, подменю при наведении.
		if action_category == "equip" and presets.size() > 0:
			var btn_text: String = "%s ▸ (%d AP)" % [action_name, ap] if ap > 0 else "%s ▸" % action_name
			var btn := Button.new()
			btn.text = btn_text
			btn.add_theme_font_size_override("font_size", ACTION_MENU_BUTTON_FONT_SIZE)
			_style_action_menu_button(btn)
			btn.custom_minimum_size.x = _action_menu_button_min_width()
			btn.mouse_entered.connect(_on_equip_btn_hover.bind(btn, action_entry, presets))
			btn.mouse_exited.connect(_on_equip_btn_unhover)
			_action_menu_buttons_container.add_child(btn)
		else:
			var btn_text: String = "%s (%d AP)" % [action_name, ap] if ap > 0 else action_name
			_add_action_menu_button(btn_text, _on_item_action_pressed.bind(action_entry))
	if _action_menu_buttons_container.get_child_count() == 0:
		_add_action_menu_button("— нет действий —", func() -> void: pass)


## Перерасчёт размера панели и ограничение позиции (вызов отложен, чтобы layout успел обновиться).
func _apply_action_menu_size_and_clamp() -> void:
	_action_menu_panel.reset_size()
	_clamp_action_menu_position()


## Ограничивает позицию панели меню границами экрана.
func _clamp_action_menu_position() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var size: Vector2 = _action_menu_panel.size
	if size.x <= 0 or size.y <= 0:
		size = _action_menu_panel.custom_minimum_size
	var pos: Vector2 = _action_menu_panel.position
	if pos.x + size.x > vp_size.x:
		pos.x = vp_size.x - size.x
	if pos.y + size.y > vp_size.y:
		pos.y = vp_size.y - size.y
	if pos.x < 0:
		pos.x = 0
	if pos.y < 0:
		pos.y = 0
	_action_menu_panel.position = pos


## Показывает подменю пресетов справа от equip-кнопки при наведении.
func _on_equip_btn_hover(btn: Button, action_entry: Dictionary, presets: Array) -> void:
	_preset_submenu_hover_btn = btn
	_show_preset_submenu(btn, action_entry, presets)


## Скрывает подменю при уходе мыши с equip-кнопки (с задержкой, чтобы мышь могла перейти на подменю).
func _on_equip_btn_unhover() -> void:
	_hide_preset_submenu_deferred.call_deferred()


## Скрывает подменю при уходе мыши с самой панели подменю.
func _on_preset_submenu_mouse_exited() -> void:
	_hide_preset_submenu_deferred.call_deferred()


## Отложенная проверка: скрывает подменю, если мышь не на панели, не на equip-кнопке, и не в зазоре между ними.
func _hide_preset_submenu_deferred() -> void:
	if not _preset_submenu_panel.visible:
		return
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var sub_rect: Rect2 = _preset_submenu_panel.get_global_rect()
	# Расширяем зону подменю на 8px во все стороны, чтобы мышь могла перейти через зазор.
	var expanded_sub := sub_rect.grow(8.0)
	if expanded_sub.has_point(mouse_pos):
		return
	if _preset_submenu_hover_btn != null:
		var btn_rect: Rect2 = _preset_submenu_hover_btn.get_global_rect()
		if btn_rect.grow(4.0).has_point(mouse_pos):
			return
	_hide_preset_submenu()


## Заполняет и показывает подменю пресетов рядом с equip-кнопкой.
func _show_preset_submenu(btn: Button, action_entry: Dictionary, presets: Array) -> void:
	for child in _preset_submenu_container.get_children():
		_preset_submenu_container.remove_child(child)
		child.queue_free()
	# Заголовок подменю: название предмета + «Варианты ношения.»
	var item_name_label := Label.new()
	item_name_label.text = _get_context_item_display_name()
	item_name_label.add_theme_font_size_override("font_size", ACTION_MENU_LABEL_FONT_SIZE)
	_preset_submenu_container.add_child(item_name_label)
	var header := Label.new()
	header.text = "Варианты ношения"
	header.add_theme_font_size_override("font_size", ACTION_MENU_LABEL_FONT_SIZE)
	header.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	_preset_submenu_container.add_child(header)
	for preset in presets:
		var preset_name: String = str(preset.get("name", ""))
		var preset_id: int = int(preset.get("id", 0))
		var sub_btn := Button.new()
		sub_btn.text = preset_name
		sub_btn.add_theme_font_size_override("font_size", ACTION_MENU_BUTTON_FONT_SIZE)
		_style_action_menu_button(sub_btn)
		var payload: Dictionary = action_entry.duplicate()
		payload["wear_preset_id"] = preset_id
		sub_btn.pressed.connect(_on_item_action_pressed.bind(payload))
		_preset_submenu_container.add_child(sub_btn)
	# Позиция: справа от основной панели, на уровне кнопки.
	_preset_submenu_panel.visible = true
	_preset_submenu_panel.reset_size()
	_position_preset_submenu.call_deferred(btn)


## Позиционирует подменю справа от основной панели, на уровне кнопки-триггера.
func _position_preset_submenu(btn: Button) -> void:
	var panel_rect: Rect2 = _action_menu_panel.get_global_rect()
	var btn_rect: Rect2 = btn.get_global_rect()
	var sub_size: Vector2 = _preset_submenu_panel.size
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	# Справа от основной панели, на уровне верхнего края кнопки.
	var x: float = panel_rect.position.x + panel_rect.size.x + 2
	var y: float = btn_rect.position.y
	# Если не помещается справа — слева.
	if x + sub_size.x > vp_size.x:
		x = panel_rect.position.x - sub_size.x - 2
	if y + sub_size.y > vp_size.y:
		y = vp_size.y - sub_size.y
	if y < 0:
		y = 0
	_preset_submenu_panel.position = Vector2(x, y)


## Скрывает подменю пресетов.
func _hide_preset_submenu() -> void:
	_preset_submenu_panel.visible = false
	_preset_submenu_hover_btn = null


func _close_action_menu() -> void:
	_action_menu_overlay.visible = false
	_action_menu_panel.visible = false
	_hide_preset_submenu()



## Вызывается при выборе действия предмета из API (нажатие кнопки с действием).
func _on_item_action_pressed(action_entry: Dictionary) -> void:
	_close_action_menu()
	_on_item_action_requested(action_entry)


## Обработка выбранного действия предмета — вызов API выполнения действия.
func _on_item_action_requested(action_entry: Dictionary) -> void:
	if not _api or not _auth:
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		return

	# item_instance_id из контекста предмета (row из ground items).
	var row: Dictionary = _context_menu_item_meta.get("row", {})
	var item_instance_id: int = int(row.get("id", 0))
	if item_instance_id <= 0:
		push_warning("Не удалось определить item_instance_id из контекста.")
		return

	# action_id — ID записи BaseItemAction (приходит как "id" в available_actions).
	var action_id: int = int(action_entry.get("id", 0))
	if action_id <= 0:
		push_warning("Не удалось определить action_id из action_entry.")
		return

	var world_id: int = Auth.current_world_id
	var wear_preset_id: int = int(action_entry.get("wear_preset_id", 0))
	_api.perform_item_action(
		item_instance_id,
		action_id,
		_character_id,
		world_id,
		headers,
		_on_perform_action_response,
		wear_preset_id,
	)


## Обработка ответа API при выполнении действия с предметом.
func _on_perform_action_response(
	result: int,
	response_code: int,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		return
	if response_code < 200 or response_code >= 300:
		push_warning(Api.error_from_body(body, response_code))
		return
	# Перезагружаем предметы на земле и инвентарь после успешного действия.
	_load_location_items_from_api()


func _get_context_item_display_name() -> String:
	var t: String = _context_menu_item_meta.get("type", "")
	if t == "zone":
		var item: Resource = _context_menu_item_meta.get("item", null)
		var raw: Variant = _context_menu_item_meta.get("raw", null)
		return _get_item_display_name(item, raw)
	if t == "bag" or t == "storage":
		var row: Dictionary = _context_menu_item_meta.get("row", {})
		var name_val: String = str(row.get("name", row.get("base_item_name", "—")))
		var q: int = row.get("quantity", 1)
		return "%s × %d" % [name_val, q] if q > 1 else name_val
	return "—"



func _init_base_items_popup() -> void:
	var scene: PackedScene = load(SCENE_BASE_ITEMS_POPUP) as PackedScene
	if scene:
		_base_items_popup = scene.instantiate()
		add_child(_base_items_popup)
	else:
		push_error("Не удалось загрузить сцену базовых предметов: %s" % SCENE_BASE_ITEMS_POPUP)


func _on_base_items_pressed() -> void:
	if _base_items_popup:
		_base_items_popup.open()


func _on_close_pressed() -> void:
	_close_panel()


## Закрывает боковое меню с анимацией выезда вправо.
func _close_panel() -> void:
	if _base_items_popup and _base_items_popup.visible:
		_base_items_popup.close()
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = vp_size.x * 0.5
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(_side_panel, "offset_left", panel_width, SLIDE_DURATION)
	tween.tween_callback(func() -> void:
		visible = false
		_overlay.visible = false
	)


func _on_bag_button_pressed(bag_id: int) -> void:
	_selected_bag_id = bag_id
	# Сбрасываем все кнопки, затем подсвечиваем нажатую.
	for btn in _bag_buttons:
		if btn:
			btn.button_pressed = false
	if bag_id == BagType.ALL and _bag_btn_all:
		_bag_btn_all.button_pressed = true
	elif bag_id == BagType.HANDS and _bag_btn_hands:
		_bag_btn_hands.button_pressed = true
	else:
		for btn in _bag_buttons:
			if btn and btn.has_meta("bag_id") and int(btn.get_meta("bag_id")) == bag_id:
				btn.button_pressed = true
				break
	_refresh_bag_items(bag_id)


## Показывает содержимое выбранной вкладки сумок.
## bag_id: BagType.ALL/HANDS — статические; >= 100 — индекс сумки в _inventory_items (bag_id - 100).
func _refresh_bag_items(bag_id: int) -> void:
	if not _bag_items_container:
		return
	for child in _bag_items_container.get_children():
		child.queue_free()
	# Вкладка «Руки» — заглушка (TODO: реализовать позже).
	if bag_id == BagType.HANDS:
		_add_stub_labels(_bag_items_container, ["— пусто —"])
		return
	# Динамическая вкладка сумки: показываем слоты контейнера и предметы внутри.
	if bag_id >= 100:
		var bag_idx: int = bag_id - 100
		if bag_idx < 0 or bag_idx >= _inventory_items.size():
			_add_stub_labels(_bag_items_container, ["— пусто —"])
			return
		var row: Dictionary = _inventory_items[bag_idx] as Dictionary
		var base_item_data: Variant = row.get("base_item", {})
		var slot_defs: Array = (base_item_data as Dictionary).get("container_slots", []) if base_item_data is Dictionary else []
		var instance_slots: Array = row.get("container_slots", []) as Array
		# Маппинг slot_id → items из экземпляра.
		var items_by_slot: Dictionary = {}
		for inst_slot in instance_slots:
			if inst_slot is Dictionary:
				var sid: Variant = (inst_slot as Dictionary).get("slot_id", null)
				if sid != null:
					items_by_slot[int(sid)] = (inst_slot as Dictionary).get("items", [])
		# Строим список: заголовок слота + предметы.
		var has_content: bool = false
		for slot_def in slot_defs:
			if not (slot_def is Dictionary):
				continue
			var slot_name: String = str((slot_def as Dictionary).get("name", "Слот"))
			var slot_id: int = int((slot_def as Dictionary).get("id", 0))
			# Заголовок слота (жирный/muted).
			var header := Label.new()
			header.text = slot_name
			header.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
			header.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
			_bag_items_container.add_child(header)
			# Предметы в слоте.
			var slot_items: Variant = items_by_slot.get(slot_id, [])
			if slot_items is Array and (slot_items as Array).size() > 0:
				for item in slot_items:
					if not (item is Dictionary):
						continue
					var item_name: String = str((item as Dictionary).get("name", "—"))
					var q: int = int((item as Dictionary).get("quantity", 1))
					var lbl := Label.new()
					lbl.text = "  %s × %d" % [item_name, q] if q > 1 else "  %s" % item_name
					lbl.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
					_bag_items_container.add_child(lbl)
					_attach_item_context(lbl, {type = "bag", index = bag_idx, row = item as Dictionary})
					has_content = true
			else:
				var empty_lbl := Label.new()
				empty_lbl.text = "  — пусто —"
				empty_lbl.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
				empty_lbl.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
				_bag_items_container.add_child(empty_lbl)
		if slot_defs.is_empty():
			_add_stub_labels(_bag_items_container, ["— нет отделений —"])
		return
	# Статические вкладки: Всё / Руки — показываем все предметы всех сумок.
	var names: Array = []
	var meta_list: Array = []
	for idx in _inventory_items.size():
		var row: Dictionary = _inventory_items[idx] as Dictionary
		if not row.get("is_equipped", false):
			continue
		if not _is_bag_item(row):
			continue
		var slots: Variant = row.get("container_slots", [])
		if not (slots is Array):
			continue
		for slot in slots:
			if not (slot is Dictionary):
				continue
			var slot_items: Variant = (slot as Dictionary).get("items", [])
			if not (slot_items is Array):
				continue
			for item in slot_items:
				if not (item is Dictionary):
					continue
				var item_name: String = str((item as Dictionary).get("name", "—"))
				var q: int = int((item as Dictionary).get("quantity", 1))
				names.append("%s × %d" % [item_name, q] if q > 1 else item_name)
				meta_list.append({type = "bag", index = idx, row = item as Dictionary})
	if names.is_empty():
		names = ["— пусто —"]
	_add_stub_labels(_bag_items_container, names, meta_list)


## Проверяет, является ли предмет сумкой (occupies_bag_slot у текущего пресета).
func _is_bag_item(row: Dictionary) -> bool:
	var preset_id: Variant = row.get("current_wear_preset_id", null)
	if preset_id == null:
		return false
	var base_item_data: Variant = row.get("base_item", {})
	if not (base_item_data is Dictionary):
		return false
	var all_presets: Variant = (base_item_data as Dictionary).get("wear_presets", [])
	if all_presets is Array:
		for p in all_presets:
			if p is Dictionary and int((p as Dictionary).get("id", 0)) == int(preset_id):
				return (p as Dictionary).get("occupies_bag_slot", false)
	return false


## Пересоздаёт кнопки вкладок сумок: статические (Всё, Руки) + динамические (экипированные сумки).
func _rebuild_bag_buttons() -> void:
	if not _bags_buttons_vbox:
		return
	# Удаляем старые динамические кнопки (оставляем только Всё и Руки).
	for child in _bags_buttons_vbox.get_children():
		if child != _bag_btn_all and child != _bag_btn_hands:
			child.queue_free()
	# Обновляем массив кнопок.
	_bag_buttons = [_bag_btn_all, _bag_btn_hands]
	# Добавляем кнопку для каждой экипированной сумки.
	for idx in _inventory_items.size():
		var row: Dictionary = _inventory_items[idx] as Dictionary
		if not row.get("is_equipped", false):
			continue
		if not _is_bag_item(row):
			continue
		var bag_name: String = str(row.get("name", "Сумка"))
		var btn := Button.new()
		btn.text = bag_name
		btn.toggle_mode = true
		btn.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
		AppTheme.style_button_secondary(btn)
		var bag_id: int = 100 + idx
		btn.set_meta("bag_id", bag_id)
		btn.pressed.connect(_on_bag_button_pressed.bind(bag_id))
		_bags_buttons_vbox.add_child(btn)
		_bag_buttons.append(btn)


## Добавляет подписи в контейнер. meta_list — опционально, для каждого элемента: Dict с полями для контекстного меню (type, zone_id/item/raw или type, index, row).
func _add_stub_labels(container: VBoxContainer, names: Array, meta_list: Array = []) -> void:
	for i in names.size():
		var name_text: Variant = names[i]
		var label: Label = Label.new()
		label.text = str(name_text)
		label.add_theme_font_size_override("font_size", BAG_PANEL_FONT_SIZE)
		container.add_child(label)
		if i < meta_list.size() and meta_list[i] is Dictionary:
			_attach_item_context(label, meta_list[i] as Dictionary)


func _on_storage_button_pressed(storage_id: int) -> void:
	_selected_storage_id = storage_id
	for i in _storage_buttons.size():
		if _storage_buttons[i]:
			_storage_buttons[i].button_pressed = (i == storage_id)
	_refresh_storage_items(storage_id)


func _refresh_storage_items(_storage_id: int) -> void:
	if not _storage_items_container:
		return
	for child in _storage_items_container.get_children():
		child.queue_free()
	var names: Array = []
	# Пока у нас реализовано только хранилище «Локация», поэтому режим «Всё»
	# показывает те же предметы, что и вкладка «Локация» (объединение всех источников позже).
	var meta_list: Array = []
	if _storage_id == StorageType.ALL or _storage_id == StorageType.LOCATION:
		if _location_items.size() == 0:
			names = ["— пусто —"]
		else:
			for idx in _location_items.size():
				var row: Variant = _location_items[idx]
				if not (row is Dictionary):
					continue
				var d: Dictionary = row
				var name_val: String = str(d.get("base_item_name", d.get("name", "—")))
				var q: int = int(d.get("quantity", 1))
				if q > 1:
					names.append("%s × %d" % [name_val, q])
				else:
					names.append(name_val)
				meta_list.append({type = "storage", index = idx, row = d})
	if names.is_empty():
		names = ["— пусто —"]
	_add_stub_labels(_storage_items_container, names, meta_list)


## Заполняет 8 списков экипировкой. items — массив Item (Resource с covered_parts) или ArmorItem.
## ArmorItem автоматически конвертируется в Item через InventoryManager.item_from_armor_item.
func set_equipped_items(items: Array) -> void:
	for container in _zone_item_containers:
		for child in container.get_children():
			child.queue_free()
	for raw in items:
		var item: Resource = _to_display_item(raw)
		if item == null:
			continue
		var zone_id: int = inventory_manager.get_item_display_category(item)
		if zone_id < 1 or zone_id > _zone_item_containers.size():
			continue
		var container: VBoxContainer = _zone_item_containers[zone_id - 1]
		var label: Label = Label.new()
		label.text = _get_item_display_name(item, raw)
		container.add_child(label)
		_attach_item_context(label, {type = "zone", zone_id = zone_id, item = item, raw = raw})


func _to_display_item(raw: Variant) -> Resource:
	if raw is Resource and "covered_parts" in raw:
		return raw as Resource
	if raw is ArmorBodySystem.ArmorItem:
		return InventoryManager.item_from_armor_item(raw as ArmorBodySystem.ArmorItem)
	return null


func _get_item_display_name(item: Resource, raw: Variant) -> String:
	if item != null and "display_name" in item:
		var name_val: Variant = item.get("display_name")
		if name_val is String and (name_val as String).length() > 0:
			return name_val as String
	if raw is ArmorBodySystem.ArmorItem:
		return (raw as ArmorBodySystem.ArmorItem).name
	return "—"


func open_for_character(character_id: int, character_name: String) -> void:
	_character_id = character_id
	title_label.text = "Инвентарь — %s" % character_name
	_inventory_items = []
	_item_actions = []
	_location_items = []
	set_equipped_items([])
	_refresh_storage_items(_selected_storage_id)
	_show_panel()
	_update_db_line_text()
	_load_character_items_from_api()
	_show_bag_loading(true)


## Показывает боковое меню с анимацией выезда справа (занимает полэкрана).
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


func _show_bag_loading(loading: bool) -> void:
	if not _bag_items_container:
		return
	for child in _bag_items_container.get_children():
		child.queue_free()
	if loading and (_selected_bag_id == BagType.ALL or _selected_bag_id == BagType.HANDS):
		_add_stub_labels(_bag_items_container, ["Загрузка..."])
	else:
		_refresh_bag_items(_selected_bag_id)


func _update_db_line_text() -> void:
	if not _db_line_label:
		return
	var parts: Array[String] = []
	for row in _inventory_items:
		var item_name: String = str(row.get("name", "?"))
		var q: int = row.get("quantity", 1)
		if q > 1:
			parts.append("%s × %d" % [item_name, q])
		else:
			parts.append(item_name)
	_db_line_label.text = "С базы: " + (", ".join(parts) if parts.size() > 0 else "пусто")


func _apply_inventory_from_api() -> void:
	var equipped: Array = []
	for row in _inventory_items:
		var parts: Variant = row.get("covered_parts", [])
		var linear_parts: Array[int] = _server_zone_ids_to_linear_parts(parts)
		var item: Resource = Item.new()
		item.set("display_name", str(row.get("name", "")))
		item.set("covered_parts", linear_parts)
		# Показываем в экипировке по зонам только если есть зоны; иначе только в «Руки»
		if linear_parts.size() > 0:
			equipped.append(item)
	set_equipped_items(equipped)
	_refresh_bag_items(_selected_bag_id)


## Загружает все предметы персонажа через GET /api/items/character/.
func _load_character_items_from_api() -> void:
	if not _api or not _auth:
		return
	if _character_id <= 0:
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		return
	_api.get_character_items(
		_character_id,
		headers,
		_on_character_items_response
	)


## Обработка ответа GET /api/items/character/.
func _on_character_items_response(
	result: int,
	response_code: int,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		return
	if response_code != 200:
		push_warning(Api.error_from_body(body, response_code))
		return
	var data = Api.parse_json(body)
	if not (data is Dictionary):
		return
	var results: Variant = (data as Dictionary).get("results", [])
	if not (results is Array):
		return

	# Разделяем на экипированные и неэкипированные.
	_inventory_items = []
	var equipped_rows: Array = []
	for row in results:
		if not (row is Dictionary):
			continue
		var d: Dictionary = row as Dictionary
		var normalized: Dictionary = _normalize_character_item(d)
		_inventory_items.append(normalized)
		if d.get("is_equipped", false):
			equipped_rows.append(normalized)

	# Обновляем зоны экипировки.
	_apply_equipped_from_character_items(equipped_rows)
	_rebuild_bag_buttons()
	_refresh_bag_items(_selected_bag_id)
	_refresh_bags_list()
	_update_db_line_text()
	# Загружаем предметы на земле после завершения (Api использует один HTTPRequest).
	_load_location_items_from_api()


## Нормализует запись предмета персонажа под формат, который понимает UI.
func _normalize_character_item(row: Dictionary) -> Dictionary:
	var out: Dictionary = row.duplicate(true)
	var base_item_data: Dictionary = row.get("base_item", {}) as Dictionary
	var base_item_name: String = str(base_item_data.get("name", ""))
	out["name"] = base_item_name
	out["base_item_name"] = base_item_name

	# Доступные действия.
	var actions: Variant = base_item_data.get("available_actions", [])
	out["available_actions"] = actions if actions is Array else []

	# Зоны покрытия: ищем пресет в base_item.wear_presets по current_wear_preset_id.
	var covered_parts: Array[int] = []
	var preset_id: Variant = row.get("current_wear_preset_id", null)
	if preset_id != null:
		var all_presets: Variant = base_item_data.get("wear_presets", [])
		if all_presets is Array:
			for p in all_presets:
				if p is Dictionary and int((p as Dictionary).get("id", 0)) == int(preset_id):
					var mappings: Variant = (p as Dictionary).get("zone_mappings", [])
					if mappings is Array:
						for m in mappings:
							if m is Dictionary:
								var zid: Variant = (m as Dictionary).get("target_body_zone_zone_id", null)
								if zid is int or zid is float:
									covered_parts.append(int(zid))
					break
	# Если нет пресета — берём из item_zones.
	if covered_parts.is_empty():
		var zones: Variant = base_item_data.get("item_zones", [])
		if zones is Array:
			for z in zones:
				if z is Dictionary:
					var zid: Variant = (z as Dictionary).get("body_zone_zone_id", null)
					if zid is int or zid is float:
						covered_parts.append(int(zid))
	out["covered_parts"] = covered_parts
	return out


## Заполняет зоны экипировки из предметов персонажа с is_equipped=true.
func _apply_equipped_from_character_items(equipped_rows: Array) -> void:
	for container in _zone_item_containers:
		for child in container.get_children():
			child.queue_free()
	for row in equipped_rows:
		var parts: Variant = row.get("covered_parts", [])
		var linear_parts: Array[int] = _server_zone_ids_to_linear_parts(parts)
		if linear_parts.is_empty():
			continue
		var item: Resource = Item.new()
		item.set("display_name", str(row.get("name", "")))
		item.set("covered_parts", linear_parts)
		var zone_id: int = inventory_manager.get_item_display_category(item)
		if zone_id < 1 or zone_id > _zone_item_containers.size():
			continue
		var container: VBoxContainer = _zone_item_containers[zone_id - 1]
		var label: Label = Label.new()
		label.text = str(row.get("name", "—"))
		label.add_theme_font_size_override("font_size", 11)
		label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
		container.add_child(label)
		_attach_item_context(label, {type = "zone", zone_id = zone_id, item = item, raw = row})


## Публичный метод для обновления предметов «Локация» из других окон (например, BaseItemsPopup).
func refresh_location_items_from_api() -> void:
	_load_location_items_from_api()


## Загружает предметы на земле в локации персонажа через /api/items/ground/.
func _load_location_items_from_api() -> void:
	if not _api or not _auth:
		return
	if _character_id <= 0:
		return
	var world_id: int = Auth.current_world_id
	if world_id <= 0:
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		return
	_location_items.clear()
	_api.get_ground_items(
		_character_id,
		world_id,
		headers,
		_on_ground_items_response
	)


func _on_ground_items_response(
	result: int,
	response_code: int,
	body: PackedByteArray
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		return
	if response_code != 200:
		push_warning(Api.error_from_body(body, response_code))
		return
	var data = Api.parse_json(body)
	if not (data is Dictionary):
		return
	var results: Variant = (data as Dictionary).get("results", [])
	if results is Array:
		var normalized: Array = []
		for row in results:
			if row is Dictionary:
				normalized.append(_normalize_ground_item_row(row as Dictionary))
		_location_items = normalized
	else:
		_location_items = []
	_refresh_storage_items(_selected_storage_id)


## Нормализует запись предмета с земли под клиентский формат
## и сохраняет расширенные данные из base_item (включая available_actions).
func _normalize_ground_item_row(row: Dictionary) -> Dictionary:
	var out: Dictionary = row.duplicate(true)
	var base_item_data: Dictionary = row.get("base_item", {}) as Dictionary
	var base_item_name: String = str(base_item_data.get("name", ""))
	out["name"] = base_item_name
	out["base_item_name"] = base_item_name

	# Доступные действия из base_item для меню действий.
	var actions: Variant = base_item_data.get("available_actions", [])
	out["available_actions"] = actions if actions is Array else []

	# Пресеты ношения из base_item для выбора варианта экипировки в меню действий.
	var presets: Variant = base_item_data.get("wear_presets", [])
	out["wear_presets"] = presets if presets is Array else []

	# Для обратной совместимости с UI-логикой: список покрываемых зон в server zone_id (11..88).
	var covered_parts: Array[int] = []
	var zones: Variant = base_item_data.get("item_zones", [])
	if zones is Array:
		for z in zones:
			if z is Dictionary:
				var zid: Variant = (z as Dictionary).get("body_zone_zone_id", null)
				if zid is int or zid is float:
					covered_parts.append(int(zid))
	out["covered_parts"] = covered_parts

	return out


## Конвертирует zone_id с бэка (11–88: десятки = зона 1–8, единицы = часть) в линейные id 1–64 для UI.
static func _server_zone_ids_to_linear_parts(arr: Variant) -> Array[int]:
	var out: Array[int] = []
	if arr is Array:
		for x in arr:
			if x is int or x is float:
				var z: int = int(x)
				if z >= 11 and z <= 88:
					var zone: int = int(z / 10)
					var part: int = z % 10
					if part == 0:
						part = 8
						zone -= 1
					var linear: int = (zone - 1) * 8 + part
					if linear >= 1 and linear <= 64:
						out.append(linear)
	return out

static func _int_array_from_variant(arr: Variant) -> Array[int]:
	var out: Array[int] = []
	if arr is Array:
		for x in arr:
			if x is int:
				out.append(x)
	return out
