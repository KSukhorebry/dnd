extends BaseScreen
## Сцена игры (заглушка): отображение мира и персонажа после входа в мир.

@onready var background: ColorRect = $Background
@onready var card: PanelContainer = $Margin/VBox/Card
@onready var info_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/SavingThrowsPanel/SavingThrowsMargin/SavingThrowsVBox/SavingThrowsTitle
@onready var info_line_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/SavingThrowsPanel/SavingThrowsMargin/SavingThrowsVBox/SavingThrowsList
@onready var extra_stats_weight_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/ExtraStatsPanel/ExtraStatsMargin/ExtraStatsVBox/ExtraStatsWeight
@onready var extra_stats_action_points_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/ExtraStatsPanel/ExtraStatsMargin/ExtraStatsVBox/ExtraStatsActionPoints
@onready var extra_stats_crit_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/ExtraStatsPanel/ExtraStatsMargin/ExtraStatsVBox/ExtraStatsCrit
@onready var abilities_grid: GridContainer = $Margin/VBox/Card/CardMargin/MainHBox/LeftColumn/AbilitiesPanel/AbilitiesMargin/AbilitiesVBox/AbilitiesGrid
@onready var skills_grid: GridContainer = $Margin/VBox/Card/CardMargin/MainHBox/SkillsColumn/SkillsPanel/SkillsMargin/SkillsVBox/SkillsScroll/SkillsGrid
@onready var skills_scroll: ScrollContainer = $Margin/VBox/Card/CardMargin/MainHBox/SkillsColumn/SkillsPanel/SkillsMargin/SkillsVBox/SkillsScroll
@onready var skills_settings_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/SkillsColumn/SkillsPanel/SkillsMargin/SkillsVBox/SkillsFooter/SkillsSettingsBtn
@onready var skills_sort_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/SkillsColumn/SkillsPanel/SkillsMargin/SkillsVBox/SkillsFooter/SkillsSortBtn
@onready var tab_actions: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/TabsHBox/TabActions
@onready var tab_perks: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/TabsHBox/TabPerks
@onready var tab_spells: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/TabsHBox/TabSpells
@onready var tab_notebook: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/TabsHBox/TabNotebook
@onready var actions_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/ActionsPanel
@onready var perks_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/PerksPanel
@onready var spells_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/SpellsPanel
@onready var notebook_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TabsVBox/NotebookPanel
@onready var character_btn: Button = $GameActions/VBox/ColumnVertical/CharacterBtn
@onready var map_btn: Button = $GameActions/VBox/RowHorizontal/MapBtn
@onready var inventory_btn: Button = $GameActions/VBox/ColumnVertical/InventoryBtn
@onready var d20_btn: Button = $GameActions/VBox/RowHorizontal/D20Btn
@onready var settings_btn: Button = $GameActionsLeft/RowLeft/SettingsBtn
@onready var settings_popup: PopupMenu = $SettingsPopup
@onready var health_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel
@onready var health_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthInfoVBox/HealthTitle
@onready var health_current_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthInfoVBox/HealthHeader/HealthCurrentTitle
@onready var health_max_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthInfoVBox/HealthHeader/HealthMaxTitle
@onready var health_value_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthInfoVBox/HealthValue
@onready var health_delta_input: LineEdit = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthControlsVBox/HealthDeltaInput
@onready var health_minus_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthControlsVBox/HealthMinusBtn
@onready var health_plus_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/HealthPanel/HealthMargin/HealthHBox/HealthControlsVBox/HealthPlusBtn
@onready var mana_panel: PanelContainer = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel
@onready var mana_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaInfoVBox/ManaTitle
@onready var mana_current_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaInfoVBox/ManaHeader/ManaCurrentTitle
@onready var mana_max_title_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaInfoVBox/ManaHeader/ManaMaxTitle
@onready var mana_value_label: Label = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaInfoVBox/ManaValue
@onready var mana_delta_input: LineEdit = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaControlsVBox/ManaDeltaInput
@onready var mana_minus_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaControlsVBox/ManaMinusBtn
@onready var mana_plus_btn: Button = $Margin/VBox/Card/CardMargin/MainHBox/CenterColumn/TopStatsHBox/ManaPanel/ManaMargin/ManaHBox/ManaControlsVBox/ManaPlusBtn

const SCENE_WORLD_SELECT := "res://scenes/world/WorldSelect.tscn"
const SCENE_CHARACTER_INVENTORY_POPUP := "res://scenes/character/CharacterInventoryPopup.tscn"
const SCENE_SKILLS_SETTINGS_POPUP := "res://scenes/character/SkillsSettingsPopup.tscn"
const _Stats := preload("res://data/stats.gd")
const _Skills := preload("res://data/skills.gd")
const _SkillFormulas := preload("res://data/skill_formulas.gd")
const _DerivedStats := preload("res://data/derived_stats.gd")
const GameStateCache := preload("res://scripts/GameStateCache.gd")
const ACTION_BUTTON_SIZE := 47  ## +10% от 43
const ICON_CHARACTER := "res://assets/icons/character.svg"
const ICON_INVENTORY := "res://assets/icons/inventory.svg"
const ICON_MAP := "res://assets/icons/map.svg"
const ICON_D20 := "res://assets/icons/d20.svg"
const ICON_SETTINGS := "res://assets/icons/settings.svg"

const _SKILLS_SCROLL_THRESHOLD := 25  ## Если отображаемых навыков больше — ограничиваем высоту и включаем прокрутку.
const _SKILLS_SCROLL_BASE_EXTRA_ROWS := 0.6  ## Запас по высоте в обычном режиме (в долях строки).


var _stat_value_labels: Dictionary = {}
var _inventory_popup: CharacterInventoryPopup
var _skills_popup
var _skills_for_settings: Array = []
var _skill_row_height: float = 0.0
var _is_skills_popup_open: bool = false  ## Флаг активности попапа настроек навыков для подсветки иконки.
var _is_skills_sort_mode: bool = false  ## Флаг режима сортировки навыков: показывает стрелки вверх/вниз в списке.
var _api: Node  ## Автолоад Api для сохранения порядка навыков.
var _auth: Node  ## Автолоад Auth для заголовков авторизации.
var _tab_buttons: Array[Button] = []  ## Кнопки табов в центре карточки.
var _tab_panels: Array[Control] = []  ## Панели содержимого, соответствующие табам.
var _is_switching_tab: bool = false  ## Защита от рекурсии при программном переключении button_pressed.
var _health_current: int = 20
var _health_max: int = 25
var _mana_current: int = 20
var _mana_max: int = 25


func _ready() -> void:
	_api = get_node("/root/Api")
	_auth = get_node("/root/Auth")
	_apply_theme()
	_fill_character_info()
	_build_stats_ui()
	_fill_stats_from_cache()
	_build_skills_ui()
	_init_inventory_popup()
	_init_skills_popup()
	_init_tabs()
	_init_resource_controls()
	AppTheme.style_round_icon_button(character_btn, ACTION_BUTTON_SIZE)
	AppTheme.style_round_icon_button(map_btn, ACTION_BUTTON_SIZE)
	AppTheme.style_round_icon_button(inventory_btn, ACTION_BUTTON_SIZE)
	AppTheme.style_round_icon_button(d20_btn, ACTION_BUTTON_SIZE)
	AppTheme.style_round_icon_button(settings_btn, ACTION_BUTTON_SIZE)
	character_btn.icon = load(ICON_CHARACTER) as Texture2D
	character_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	character_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	map_btn.icon = load(ICON_MAP) as Texture2D
	map_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	inventory_btn.icon = load(ICON_INVENTORY) as Texture2D
	inventory_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inventory_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	d20_btn.icon = load(ICON_D20) as Texture2D
	d20_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d20_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	settings_btn.icon = load(ICON_SETTINGS) as Texture2D
	settings_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	character_btn.tooltip_text = "Персонаж"
	map_btn.tooltip_text = "Карта"
	inventory_btn.tooltip_text = "Инвентарь"
	d20_btn.tooltip_text = "Бросок D20"
	settings_btn.tooltip_text = "Настройки"
	character_btn.pressed.connect(_on_character_pressed)
	map_btn.pressed.connect(_on_map_pressed)
	inventory_btn.pressed.connect(_on_inventory_pressed)
	d20_btn.pressed.connect(_on_d20_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	skills_settings_btn.pressed.connect(_on_skills_settings_pressed)
	skills_sort_btn.pressed.connect(_on_skills_sort_pressed)
	skills_settings_btn.mouse_entered.connect(_on_skill_icon_hover.bind(skills_settings_btn, true))
	skills_settings_btn.mouse_exited.connect(_on_skill_icon_hover.bind(skills_settings_btn, false))
	skills_sort_btn.mouse_entered.connect(_on_skill_icon_hover.bind(skills_sort_btn, true))
	skills_sort_btn.mouse_exited.connect(_on_skill_icon_hover.bind(skills_sort_btn, false))
	settings_popup.add_item("Выход", 0)
	settings_popup.id_pressed.connect(_on_settings_popup_id_pressed)


func _init_resource_controls() -> void:
	# Базовая стилизация и подключение обработчиков управления здоровьем/маной.
	_configure_resource_block(
		health_panel,
		health_title_label,
		health_current_title_label,
		health_max_title_label,
		health_value_label,
		health_delta_input,
		health_minus_btn,
		health_plus_btn,
		AppTheme.COLOR_SUCCESS,
		AppTheme.COLOR_ERROR
	)
	_configure_resource_block(
		mana_panel,
		mana_title_label,
		mana_current_title_label,
		mana_max_title_label,
		mana_value_label,
		mana_delta_input,
		mana_minus_btn,
		mana_plus_btn,
		Color("#60a5fa"),
		Color("#f59e0b")
	)
	health_minus_btn.pressed.connect(_on_health_minus_pressed)
	health_plus_btn.pressed.connect(_on_health_plus_pressed)
	mana_minus_btn.pressed.connect(_on_mana_minus_pressed)
	mana_plus_btn.pressed.connect(_on_mana_plus_pressed)
	_update_resource_labels()


func _configure_resource_block(
	panel: PanelContainer,
	title_label: Label,
	current_title_label: Label,
	max_title_label: Label,
	value_label: Label,
	delta_input: LineEdit,
	minus_btn: Button,
	plus_btn: Button,
	plus_color: Color,
	minus_color: Color
) -> void:
	if panel:
		AppTheme.style_panel(panel, 8, 2)
	if title_label:
		title_label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
		title_label.add_theme_font_size_override("font_size", 14)
	if current_title_label:
		current_title_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
		current_title_label.add_theme_font_size_override("font_size", 10)
	if max_title_label:
		max_title_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
		max_title_label.add_theme_font_size_override("font_size", 10)
	if value_label:
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		value_label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	if delta_input:
		AppTheme.style_input(delta_input, 4, 3)
		delta_input.max_length = 3
		delta_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
		delta_input.select_all_on_focus = true
		delta_input.caret_blink = true
		delta_input.add_theme_font_size_override("font_size", 11)
	if minus_btn:
		_apply_compact_secondary_button_style(minus_btn)
		minus_btn.focus_mode = Control.FOCUS_NONE
		minus_btn.add_theme_color_override("font_color", minus_color)
		minus_btn.add_theme_color_override("font_hover_color", minus_color)
		minus_btn.add_theme_font_size_override("font_size", 8)
	if plus_btn:
		_apply_compact_secondary_button_style(plus_btn)
		plus_btn.focus_mode = Control.FOCUS_NONE
		plus_btn.add_theme_color_override("font_color", plus_color)
		plus_btn.add_theme_color_override("font_hover_color", plus_color)
		plus_btn.add_theme_font_size_override("font_size", 8)


func _apply_compact_secondary_button_style(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.08)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(5)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = Color(1, 1, 1, 0.12)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb.duplicate())
	btn.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	btn.add_theme_color_override("font_hover_color", AppTheme.COLOR_TEXT)


func _parse_delta(input: LineEdit) -> int:
	if not input:
		return 1
	var raw := input.text.strip_edges()
	if raw.is_empty():
		input.text = "1"
		return 1
	var n := int(raw)
	if n <= 0:
		input.text = "1"
		return 1
	return n


func _update_resource_labels() -> void:
	if health_value_label:
		health_value_label.text = "%d/%d" % [_health_current, _health_max]
	if mana_value_label:
		mana_value_label.text = "%d/%d" % [_mana_current, _mana_max]


func _change_health(delta: int) -> void:
	_health_current = clampi(_health_current + delta, 0, _health_max)
	_update_resource_labels()


func _change_mana(delta: int) -> void:
	_mana_current = clampi(_mana_current + delta, 0, _mana_max)
	_update_resource_labels()


func _sync_world_resources(send_health: bool, send_mana: bool) -> void:
	var world_id: int = Auth.current_world_id
	var character_id: int = Auth.current_character_id
	if world_id <= 0 or character_id <= 0:
		return
	if not _auth:
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		return
	var health_payload: Variant = _health_current if send_health else null
	var mana_payload: Variant = _mana_current if send_mana else null
	Api.update_world_resources(
		world_id,
		character_id,
		health_payload,
		mana_payload,
		headers,
		_on_update_world_resources_response
	)


func _on_update_world_resources_response(result: int, response_code: int, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var data = Api.parse_json(body)
	if data is not Dictionary:
		return
	if data.has("current_health"):
		_health_current = clampi(int(data.get("current_health", _health_current)), 0, _health_max)
	if data.has("current_mana"):
		_mana_current = clampi(int(data.get("current_mana", _mana_current)), 0, _mana_max)
	_update_resource_labels()


func _on_health_minus_pressed() -> void:
	_change_health(-_parse_delta(health_delta_input))
	_sync_world_resources(true, false)


func _on_health_plus_pressed() -> void:
	_change_health(_parse_delta(health_delta_input))
	_sync_world_resources(true, false)


func _on_mana_minus_pressed() -> void:
	_change_mana(-_parse_delta(mana_delta_input))
	_sync_world_resources(false, true)


func _on_mana_plus_pressed() -> void:
	_change_mana(_parse_delta(mana_delta_input))
	_sync_world_resources(false, true)


func _apply_theme() -> void:
	AppTheme.apply_screen_background(background)
	AppTheme.style_panel(card, 12)
	AppTheme.apply_screen_title(info_title_label)
	AppTheme.apply_screen_label_muted(info_line_label)
	# Кнопки настроек/сортировки навыков — маленькие иконки без фоновой плашки.
	skills_settings_btn.flat = true
	skills_sort_btn.flat = true
	skills_settings_btn.icon = load(ICON_SETTINGS) as Texture2D
	skills_settings_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skills_settings_btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	skills_settings_btn.tooltip_text = "Настройки отображения навыков"
	# Базовый цвет иконок — белый; при наведении подсвечиваем акцентным цветом.
	skills_settings_btn.modulate = Color.WHITE
	skills_sort_btn.modulate = Color.WHITE
	# TODO: при необходимости уменьшить размер иконок через импорт или тему,
	# а не через несуществующее свойство icon_scale.




## Настраивает табы сцены игры и активирует таб "Действия" по умолчанию.
func _init_tabs() -> void:
	_tab_buttons = [
		tab_actions,
		tab_perks,
		tab_spells,
		tab_notebook,
	]
	_tab_panels = [
		actions_panel,
		perks_panel,
		spells_panel,
		notebook_panel,
	]
	for i in range(_tab_buttons.size()):
		var btn := _tab_buttons[i]
		if btn:
			btn.toggled.connect(_on_tab_toggled.bind(i))
	# Гарантируем, что изначально выбран таб "Действия".
	_set_active_tab(0)


## Переключает активный таб по индексу: включает одну панель и выключает остальные.
func _set_active_tab(index: int) -> void:
	if _is_switching_tab:
		return
	_is_switching_tab = true
	for i in range(_tab_buttons.size()):
		var is_active := i == index
		var btn := _tab_buttons[i]
		var panel := _tab_panels[i] if i < _tab_panels.size() else null
		if btn and btn.button_pressed != is_active:
			btn.button_pressed = is_active
		if panel:
			panel.visible = is_active
	_is_switching_tab = false


## Обработчик переключения таба: не даёт снять последний активный и включает выбранную панель.
func _on_tab_toggled(pressed: bool, index: int) -> void:
	if _is_switching_tab:
		return
	if not pressed:
		# Не даём пользователю отключить активный таб без выбора другого.
		if index >= 0 and index < _tab_buttons.size():
			var btn := _tab_buttons[index]
			if btn:
				_is_switching_tab = true
				btn.button_pressed = true
				_is_switching_tab = false
		return
	_set_active_tab(index)


## Инициализирует всплывающее окно инвентаря, как на экране выбора персонажа.
func _init_inventory_popup() -> void:
	var inventory_scene: PackedScene = load(SCENE_CHARACTER_INVENTORY_POPUP) as PackedScene
	if inventory_scene:
		_inventory_popup = inventory_scene.instantiate() as CharacterInventoryPopup
		add_child(_inventory_popup)
	else:
		push_error("Не удалось загрузить сцену инвентаря: %s" % SCENE_CHARACTER_INVENTORY_POPUP)


## Инициализирует отдельное всплывающее окно настроек навыков.
func _init_skills_popup() -> void:
	var skills_scene: PackedScene = load(SCENE_SKILLS_SETTINGS_POPUP) as PackedScene
	if skills_scene:
		_skills_popup = skills_scene.instantiate()
		# Подписываемся на событие закрытия, чтобы снять подсветку шестерёнки.
		if _skills_popup.has_signal("closed"):
			_skills_popup.closed.connect(_on_skills_popup_closed)
		add_child(_skills_popup)
	else:
		push_error("Не удалось загрузить сцену настроек навыков: %s" % SCENE_SKILLS_SETTINGS_POPUP)


func _build_stats_ui() -> void:
	if not abilities_grid:
		return
	for child in abilities_grid.get_children():
		child.queue_free()
	_stat_value_labels.clear()
	for key in _Stats.STAT_KEYS:
		var name_ru: String = _Stats.STAT_NAMES.get(key, key)
		var name_lbl := Label.new()
		name_lbl.text = name_ru
		name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
		name_lbl.add_theme_font_size_override("font_size", 13)
		abilities_grid.add_child(name_lbl)
		var value_lbl := Label.new()
		value_lbl.text = str(_Stats.DEFAULT_STAT_VALUE)
		value_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
		value_lbl.add_theme_font_size_override("font_size", 16)
		abilities_grid.add_child(value_lbl)
		_stat_value_labels[key] = value_lbl


func _fill_stats_from_cache() -> void:
	var stats: Dictionary = _Stats.get_default_stats()
	var world_id: int = Auth.current_world_id
	if world_id > 0:
		var data = GameStateCache.load_enter_data(world_id)
		var ch: Dictionary = data.get("character", {})
		for key in _Stats.STAT_KEYS:
			if ch.has(key):
				stats[key] = int(ch.get(key, stats[key]))
		_apply_derived_resource_max_from_cache(data, ch, stats)
		# Текущие ресурсы берём напрямую из character, даже если формулы не пришли.
		if ch.has("current_health"):
			_health_current = int(ch.get("current_health", _health_current))
		if ch.has("current_mana"):
			_mana_current = int(ch.get("current_mana", _mana_current))
		_health_current = clampi(_health_current, 0, _health_max)
		_mana_current = clampi(_mana_current, 0, _mana_max)
	for key in _Stats.STAT_KEYS:
		var lbl: Label = _stat_value_labels.get(key)
		if lbl:
			lbl.text = str(stats.get(key, _Stats.DEFAULT_STAT_VALUE))


func _apply_derived_resource_max_from_cache(data: Dictionary, ch: Dictionary, stats: Dictionary) -> void:
	if not (data is Dictionary):
		return
	var formulas_raw: Variant = data.get("character_formulas", [])
	if not (formulas_raw is Array):
		return
	var derived_dict: Dictionary = {}
	for f in formulas_raw:
		if not (f is Dictionary) or not (f as Dictionary).has("key"):
			continue
		var key_str: String = str((f as Dictionary).get("key", ""))
		if key_str in _DerivedStats.FORMULA_KEYS:
			derived_dict[key_str] = (f as Dictionary).get("terms", [])
	if derived_dict.is_empty():
		return
	_DerivedStats.set_formulas_from_api(derived_dict)
	var hp_max_calc: int = maxi(1, _DerivedStats.calc_hp(stats))
	var mana_max_calc: int = maxi(1, _DerivedStats.calc_mana(stats))
	var carry_weight_max_kg: int = maxi(0, _DerivedStats.calc_carry_weight(stats))
	var action_points_calc: int = maxi(0, _DerivedStats.calc_action_points(stats))
	var crit_hit_percent: int = clampi(_DerivedStats.calc_crit_hit_percent(stats), 0, 100)
	var crit_miss_percent_raw: int = clampi(_DerivedStats.calc_crit_miss_percent(stats), 0, 100)
	var crit_miss_percent: int = 100 - crit_miss_percent_raw
	_health_max = hp_max_calc
	_mana_max = mana_max_calc

	# Текущие значения приходят с backend в POST /api/worlds/<id>/enter/ внутри character.
	# Если полей нет (старый кэш/ответ), сохраняем текущие значения по умолчанию.
	if ch is Dictionary:
		if ch.has("current_health"):
			_health_current = int(ch.get("current_health", _health_current))
		if ch.has("current_mana"):
			_mana_current = int(ch.get("current_mana", _mana_current))

	_health_current = clampi(_health_current, 0, _health_max)
	_mana_current = clampi(_mana_current, 0, _mana_max)

	# Текущий вес берём из character.current_carry_weight_kg (если есть), иначе 0.
	var current_weight_val: float = 0.0
	if ch is Dictionary and ch.has("current_carry_weight_kg"):
		var cw: Variant = ch.get("current_carry_weight_kg", 0.0)
		if cw is float or cw is int:
			current_weight_val = float(cw)
	extra_stats_weight_label.text = "Вес: %.1f кг / %d кг" % [current_weight_val, carry_weight_max_kg]
	extra_stats_action_points_label.text = "Очки действий: %d" % action_points_calc
	extra_stats_crit_label.text = "Крит: %02d / %02d" % [crit_hit_percent, crit_miss_percent]


func _fill_character_info() -> void:
	var dash := "—"
	var world_id: int = Auth.current_world_id
	var name_str: String = Auth.current_character_name if Auth.current_character_name else dash
	var age_str: String = dash
	var gender_ru: String = dash
	if world_id > 0:
		var data = GameStateCache.load_enter_data(world_id)
		var ch: Dictionary = data.get("character", {})
		if ch.get("name"):
			name_str = str(ch.get("name", name_str))
		var age_val = ch.get("age", null)
		if age_val != null and (age_val is int or age_val is float):
			age_str = str(int(age_val))
		gender_ru = _gender_to_ru(ch.get("gender", ""))
	info_line_label.text = "%s, %s, %s" % [name_str, age_str, gender_ru]


## Подсветка иконок навыков при наведении: меняем цвет SVG через модификатор узла.
func _on_skill_icon_hover(btn: Button, is_hovered: bool) -> void:
	# Если попап настроек навыков активен, шестерёнка всегда подсвечена,
	# поэтому игнорируем hover для этой кнопки.
	if btn == skills_settings_btn and _is_skills_popup_open:
		return
	# Если активен режим сортировки, иконка сортировки всегда подсвечена,
	# поэтому hover для неё тоже игнорируем.
	if btn == skills_sort_btn and _is_skills_sort_mode:
		return
	btn.modulate = AppTheme.COLOR_ACCENT_HOVER if is_hovered else Color.WHITE


func _gender_to_ru(gender: Variant) -> String:
	var g := str(gender).to_lower()
	if g == "male" or g == "м" or g == "муж":
		return "М"
	if g == "female" or g == "ж" or g == "жен":
		return "Ж"
	return "—" if g.is_empty() else g


## Возвращает значение order с учётом того, что 0 трактуем как "не задан" и
## хотим показывать такие навыки после отсортированных. Чем больше число — тем выше.
func _effective_skill_order(raw_order: int) -> int:
	return raw_order if raw_order != 0 else -1


## Обновляет высоту области прокрутки навыков с небольшим запасом по высоте,
## чтобы не появлялся скролл из‑за округлений и стрелок сортировки.
func _update_skills_scroll_height(row_count: int, row_height: float) -> void:
	if not skills_scroll or row_height <= 0.0:
		return
	var count: int = max(1, row_count)
	var base_rows: int = count if count <= _SKILLS_SCROLL_THRESHOLD else _SKILLS_SCROLL_THRESHOLD
	var extra := _SKILLS_SCROLL_BASE_EXTRA_ROWS
	var effective_rows := float(base_rows) + extra
	skills_scroll.custom_minimum_size.y = row_height * effective_rows


func _build_skills_ui() -> void:
	if not skills_grid:
		return
	skills_grid.columns = 5 if _is_skills_sort_mode else 3
	for child in skills_grid.get_children():
		child.queue_free()
	_skills_for_settings.clear()
	var world_id: int = Auth.current_world_id
	if world_id <= 0:
		return
	var data := GameStateCache.load_enter_data(world_id)
	var ch: Dictionary = data.get("character", {})
	var skills_raw = ch.get("skills", [])
	if not (skills_raw is Array):
		return

	# Подготовка данных для формул: статы персонажа, формулы и владение по кодам навыков.
	var stats: Dictionary = {}
	for key in _Stats.STAT_KEYS:
		stats[key] = int(ch.get(key, _Stats.DEFAULT_STAT_VALUE))

	var formulas_raw = data.get("character_formulas", [])
	var formulas_dict: Dictionary = {}
	if formulas_raw is Array:
		for f in formulas_raw:
			if f is Dictionary and f.has("key"):
				var key_str: String = str(f["key"])
				var terms = f.get("terms", [])
				formulas_dict[key_str] = terms
	if formulas_dict.size() > 0:
		_SkillFormulas.set_formulas_from_api(formulas_dict)
	else:
		_SkillFormulas.formulas_from_api.clear()

	var profs_by_code: Dictionary = {}
	for entry in skills_raw:
		if not (entry is Dictionary):
			continue
		var skill_info_for_prof = entry.get("skill", {})
		if not (skill_info_for_prof is Dictionary):
			continue
		var code_for_prof: String = str(skill_info_for_prof.get("code", ""))
		if code_for_prof.is_empty():
			continue
		var prof_level: String = _Skills.parse_level(entry.get("level", _Skills.PROF_NOVICE))
		profs_by_code[code_for_prof] = prof_level

	# Готовим данные для попапа настроек: сохраняем все навыки (независимо от visible) с рассчитанным percent.
	var settings_skills: Array = []
	for entry in skills_raw:
		if not (entry is Dictionary):
			continue
		var skill_info_all = entry.get("skill", {})
		if not (skill_info_all is Dictionary):
			continue
		var code_all: String = str(skill_info_all.get("code", ""))
		if code_all.is_empty():
			continue
		var prof_all: String = _Skills.parse_level(entry.get("level", _Skills.PROF_NOVICE))
		var visible_all := bool(entry.get("visible", false)) if entry.has("visible") else false
		var percent_all: int = _calc_skill_percent(stats, code_all, prof_all, formulas_dict, profs_by_code)
		var copy: Dictionary = entry.duplicate()
		copy["percent"] = percent_all
		copy["visible"] = visible_all
		settings_skills.append(copy)
	_skills_for_settings = settings_skills

	# Строим UI только для отображаемых (visible == true) навыков.
	var skills: Array = []
	for entry in settings_skills:
		if not (entry is Dictionary):
			continue
		if not bool(entry.get("visible", false)):
			continue
		skills.append(entry)
	skills.sort_custom(func(a, b):
		var ao := _effective_skill_order(int(a.get("order", 0)))
		var bo := _effective_skill_order(int(b.get("order", 0)))
		return ao > bo
	)
	for idx in range(skills.size()):
		var entry_any: Variant = skills[idx]
		if not (entry_any is Dictionary):
			continue
		var entry: Dictionary = entry_any
		_add_skill_row_to_grid(entry, stats, formulas_dict, profs_by_code, idx, skills.size())

	# Скролл включаем только при большом количестве отображаемых навыков: ограничиваем высоту контейнера.
	# При меньшем количестве контейнер растягивается под контент и прокрутка не нужна.
	if skills_scroll:
		var combined_y := float(skills_grid.get_combined_minimum_size().y)
		var count: int = max(1, skills.size())
		_skill_row_height = combined_y / float(count)
		_update_skills_scroll_height(count, _skill_row_height)


## Вычисляет процент навыка по формулам персонажа.
## stats — словарь характеристик персонажа (strength, dexterity и т.п.).
## skill_code — code навыка из API (sword, unarmed и т.п.).
## prof_level — степень владения (novice/veteran/master).
## formulas_dict — словарь code -> terms из CharacterFormula.
## profs_by_code — словарь code -> степень владения для всех навыков (для ссылок skill_base).
func _calc_skill_percent(
	stats: Dictionary,
	skill_code: String,
	prof_level: String,
	formulas_dict: Dictionary,
	profs_by_code: Dictionary
) -> int:
	var prof_mod: int = _Skills.PROFICIENCY_MODS.get(prof_level, -5)
	var formula: Variant = formulas_dict.get(skill_code)
	if formula == null or (formula is Array and formula.is_empty()):
		return clampi(_Skills.DEFAULT_SKILL_BASE + prof_mod, 0, 100)
	if not (formula is Array):
		return clampi(_Skills.DEFAULT_SKILL_BASE + prof_mod, 0, 100)
	var base: float = _SkillFormulas.eval_formula(stats, formula, profs_by_code)
	return clampi(int(roundf(base)) + prof_mod, 0, 100)


## Открывает всплывающее окно инвентаря для текущего персонажа.
func _open_inventory_popup() -> void:
	if not _inventory_popup:
		return
	var char_id: int = Auth.current_character_id
	if char_id <= 0:
		return
	var char_name: String = Auth.current_character_name if Auth.current_character_name else "?"
	_inventory_popup.open_for_character(char_id, char_name)


func _on_back_pressed() -> void:
	Auth.current_world_id = 0
	get_tree().change_scene_to_file(SCENE_WORLD_SELECT)


func _on_character_pressed() -> void:
	# TODO: открыть персонажа
	pass


func _on_map_pressed() -> void:
	# TODO: открыть карту
	pass


func _on_inventory_pressed() -> void:
	_open_inventory_popup()


func _on_d20_pressed() -> void:
	# TODO: бросок D20
	pass


func _on_settings_pressed() -> void:
	var rect: Rect2 = settings_btn.get_global_rect()
	var pos := Vector2i(int(rect.position.x), int(rect.position.y) - 40)
	settings_popup.popup(Rect2i(pos, Vector2i(140, 0)))


func _on_settings_popup_id_pressed(id: int) -> void:
	if id == 0:
		_on_back_pressed()


## Обработчик кнопки настроек навыков: отдельное боковое окно с категориями навыков.
func _on_skills_settings_pressed() -> void:
	if not _skills_popup:
		return
	var world_id: int = Auth.current_world_id
	if world_id <= 0:
		return
	var skills: Array = []
	if _skills_for_settings.size() > 0:
		skills = _skills_for_settings.duplicate()
	else:
		var data = GameStateCache.load_enter_data(world_id)
		var ch: Dictionary = data.get("character", {})
		var raw = ch.get("skills", [])
		if raw is Array:
			skills = raw
	var char_name: String = Auth.current_character_name if Auth.current_character_name else "?"
	_skills_popup.open_with_skills(skills, char_name)
	# Помечаем попап как активный и подсвечиваем иконку шестерёнки.
	_is_skills_popup_open = true
	skills_settings_btn.modulate = AppTheme.COLOR_ACCENT


## Вызывается попапом настроек навыков при закрытии: снимаем подсветку с иконки шестерёнки.
func _on_skills_popup_closed() -> void:
	_is_skills_popup_open = false
	# Возвращаем базовый цвет иконки; hover при необходимости восстановит подсветку.
	skills_settings_btn.modulate = Color.WHITE


## Перестраивает список навыков из кэша enter-data (используется после изменения visible через API).
func refresh_skills_from_cache() -> void:
	_build_skills_ui()


## Мягкое обновление: применяет изменение visible для одного навыка в кэше навыков и перестраивает UI.
## Используется попапом настроек после успешного ответа API.
func on_skill_visibility_changed(skill_code: String, visible: bool) -> void:
	if skill_code.is_empty():
		return
	# Обновляем массив для попапа настроек (в нём уже есть percent/order/etc).
	for i in range(_skills_for_settings.size()):
		var entry: Variant = _skills_for_settings[i]
		if not (entry is Dictionary):
			continue
		var skill_info: Variant = (entry as Dictionary).get("skill", {})
		if not (skill_info is Dictionary):
			continue
		if str((skill_info as Dictionary).get("code", "")) != skill_code:
			continue
		var copy_entry: Dictionary = (entry as Dictionary).duplicate(true)
		copy_entry["visible"] = visible
		_skills_for_settings[i] = copy_entry
		break
	# Перестраиваем UI из кэша (быстро: без пересчёта формул — percent уже в _skills_for_settings).
	_rebuild_skills_grid_from_settings_cache()


## Обработчик кнопки сортировки навыков: включает/выключает режим сортировки и перерисовывает список.
func _on_skills_sort_pressed() -> void:
	var was_sort_mode := _is_skills_sort_mode
	_is_skills_sort_mode = not _is_skills_sort_mode
	# Важно: при входе в режим сортировки НЕ переопределяем order,
	# чтобы учитывать уже сохранённый порядок навыков.
	if was_sort_mode and not _is_skills_sort_mode:
		# Пользователь закончил сортировку — собираем текущий порядок и отправляем на сервер.
		_submit_skills_order_changes()
	# Подсветка иконки сортировки, пока режим активен.
	skills_sort_btn.modulate = AppTheme.COLOR_ACCENT if _is_skills_sort_mode else Color.WHITE
	if skills_grid:
		skills_grid.columns = 5 if _is_skills_sort_mode else 3
	_rebuild_skills_grid_from_settings_cache()


## Собирает текущий порядок навыков и отправляет его в backend.
func _submit_skills_order_changes() -> void:
	var char_id: int = Auth.current_character_id
	if char_id <= 0:
		return
	if not _api or not _auth:
		return
	var headers: PackedStringArray = _auth.auth_header()
	if headers.is_empty():
		return

	var items: Array = []
	for entry in _skills_for_settings:
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		# Сортируем и сохраняем только видимые навыки.
		if not bool(d.get("visible", false)):
			continue
		var info: Variant = d.get("skill", {})
		if not (info is Dictionary):
			continue
		var code: String = str((info as Dictionary).get("code", ""))
		if code.is_empty():
			continue
		var order: int = int(d.get("order", 0))
		items.append({"code": code, "order": order})
	if items.is_empty():
		return

	_api.set_character_skills_order(
		char_id,
		items,
		headers,
		_on_set_skills_order_response.bind(items)
	)


## callback сохранения порядка навыков; при ошибке показывает предупреждение.
func _on_set_skills_order_response(
	result: int,
	response_code: int,
	body: PackedByteArray,
	items: Array
) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		push_warning(Api.network_error_message(result))
		return
	if response_code != 200:
		push_warning(Api.error_from_body(body, response_code))


## Задаёт последовательный order всем видимым навыкам по их текущему порядку в массиве,
## чтобы локальная сортировка и перемещение работали предсказуемо.
func _normalize_visible_skills_order() -> void:
	var visible_indices: Array = []
	for i in range(_skills_for_settings.size()):
		var entry: Variant = _skills_for_settings[i]
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		if not bool(d.get("visible", false)):
			continue
		visible_indices.append(i)
	# Присваиваем order так, чтобы верхний навык имел наибольшее значение.
	var order_value: int = visible_indices.size()
	for idx in visible_indices:
		var e: Variant = _skills_for_settings[int(idx)]
		if not (e is Dictionary):
			continue
		var d2: Dictionary = e
		d2["order"] = order_value
		order_value -= 1
		_skills_for_settings[int(idx)] = d2


## Перемещает один навык вверх или вниз в списке отображаемых навыков.
func _on_skill_move_pressed(skill_code: String, direction: int) -> void:
	if skill_code.is_empty() or direction == 0:
		return
	var visible_codes: Array[String] = _get_visible_skill_codes_sorted()
	var current_pos: int = visible_codes.find(skill_code)
	if current_pos == -1:
		return
	var target_pos: int = current_pos + direction
	if target_pos < 0 or target_pos >= visible_codes.size():
		return
	visible_codes.remove_at(current_pos)
	visible_codes.insert(target_pos, skill_code)
	_apply_visible_skill_codes_order(visible_codes)
	_rebuild_skills_grid_from_settings_cache()


func _get_visible_skill_codes_sorted() -> Array[String]:
	var rows: Array = []
	for entry in _skills_for_settings:
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry
		if not bool(d.get("visible", false)):
			continue
		var info: Variant = d.get("skill", {})
		if not (info is Dictionary):
			continue
		var code: String = str((info as Dictionary).get("code", ""))
		if code.is_empty():
			continue
		rows.append({"code": code, "order": _effective_skill_order(int(d.get("order", 0)))})
	rows.sort_custom(func(a, b):
		return int(a.get("order", -1)) > int(b.get("order", -1))
	)
	var codes: Array[String] = []
	for r in rows:
		codes.append(str((r as Dictionary).get("code", "")))
	return codes


func _apply_visible_skill_codes_order(codes: Array[String]) -> void:
	var order_value: int = codes.size()
	for code in codes:
		for i in range(_skills_for_settings.size()):
			var entry: Variant = _skills_for_settings[i]
			if not (entry is Dictionary):
				continue
			var d: Dictionary = entry
			var info: Variant = d.get("skill", {})
			if not (info is Dictionary):
				continue
			if str((info as Dictionary).get("code", "")) != code:
				continue
			d["order"] = order_value
			_skills_for_settings[i] = d
			order_value -= 1
			break


func _skill_row_get_drag_data(_position: Vector2, skill_code: String) -> Variant:
	if not _is_skills_sort_mode or skill_code.is_empty():
		return null
	var preview := Label.new()
	preview.text = "Перемещение"
	preview.add_theme_color_override("font_color", AppTheme.COLOR_ACCENT)
	set_drag_preview(preview)
	return {"type": "skill_order", "skill_code": skill_code}


func _skill_row_can_drop_data(_position: Vector2, data: Variant, target_skill_code: String) -> bool:
	if not _is_skills_sort_mode:
		return false
	if not (data is Dictionary):
		return false
	if str((data as Dictionary).get("type", "")) != "skill_order":
		return false
	var dragged_code: String = str((data as Dictionary).get("skill_code", ""))
	return not dragged_code.is_empty() and dragged_code != target_skill_code


func _skill_row_drop_data(_position: Vector2, data: Variant, target_skill_code: String) -> void:
	if not _skill_row_can_drop_data(_position, data, target_skill_code):
		return
	var dragged_code: String = str((data as Dictionary).get("skill_code", ""))
	var visible_codes: Array[String] = _get_visible_skill_codes_sorted()
	var from_idx: int = visible_codes.find(dragged_code)
	var to_idx: int = visible_codes.find(target_skill_code)
	if from_idx == -1 or to_idx == -1:
		return
	visible_codes.remove_at(from_idx)
	to_idx = visible_codes.find(target_skill_code)
	if to_idx == -1:
		visible_codes.append(dragged_code)
	else:
		visible_codes.insert(to_idx, dragged_code)
	_apply_visible_skill_codes_order(visible_codes)
	_rebuild_skills_grid_from_settings_cache()


## Создаёт одну строку навыка в сетке, с учётом текущего режима (обычный/сортировка).
func _add_skill_row_to_grid(
	entry: Dictionary,
	stats: Dictionary,
	formulas_dict: Dictionary,
	profs_by_code: Dictionary,
	index: int,
	total: int
) -> void:
	var skill_info: Variant = entry.get("skill", {})
	var name_ru: String = "?"
	var skill_code: String = ""
	if skill_info is Dictionary:
		skill_code = str((skill_info as Dictionary).get("code", ""))
		name_ru = str((skill_info as Dictionary).get("name_ru", ""))
		if name_ru.is_empty():
			name_ru = str((skill_info as Dictionary).get("code", "?"))
	var prof_level: String = str(entry.get("level", _Skills.PROF_NOVICE))
	var percent: int = 0
	if entry.has("percent"):
		percent = int(entry.get("percent", 0))
	else:
		percent = _calc_skill_percent(stats, skill_code, prof_level, formulas_dict, profs_by_code)

	# В режиме сортировки сначала рисуем стрелки (вверх/вниз), затем остальное содержимое строки.
	if _is_skills_sort_mode:
		var can_move_up: bool = index > 0
		var can_move_down: bool = index < total - 1

		if can_move_up:
			var up_btn := Button.new()
			up_btn.text = "▲"
			up_btn.flat = true
			up_btn.focus_mode = Control.FOCUS_NONE
			up_btn.custom_minimum_size = Vector2.ZERO
			up_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			up_btn.add_theme_font_size_override("font_size", 7)
			var up_empty := StyleBoxEmpty.new()
			up_btn.add_theme_stylebox_override("normal", up_empty)
			up_btn.add_theme_stylebox_override("hover", up_empty)
			up_btn.add_theme_stylebox_override("pressed", up_empty)
			up_btn.add_theme_stylebox_override("focus", up_empty)
			# Стрелка вверх двигает навык к началу списка (на одну позицию вверх).
			up_btn.pressed.connect(_on_skill_move_pressed.bind(skill_code, -1))
			skills_grid.add_child(up_btn)
		else:
			# У самого верхнего навыка нет кнопки «вверх».
			skills_grid.add_child(Control.new())

		if can_move_down:
			var down_btn := Button.new()
			down_btn.text = "▼"
			down_btn.flat = true
			down_btn.focus_mode = Control.FOCUS_NONE
			down_btn.custom_minimum_size = Vector2.ZERO
			down_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			down_btn.add_theme_font_size_override("font_size", 7)
			var down_empty := StyleBoxEmpty.new()
			down_btn.add_theme_stylebox_override("normal", down_empty)
			down_btn.add_theme_stylebox_override("hover", down_empty)
			down_btn.add_theme_stylebox_override("pressed", down_empty)
			down_btn.add_theme_stylebox_override("focus", down_empty)
			# Стрелка вниз двигает навык к концу списка (на одну позицию вниз).
			down_btn.pressed.connect(_on_skill_move_pressed.bind(skill_code, 1))
			skills_grid.add_child(down_btn)
		else:
			# У самого нижнего навыка нет кнопки «вниз».
			skills_grid.add_child(Control.new())

	var name_lbl := Label.new()
	name_lbl.text = name_ru
	name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	name_lbl.add_theme_font_size_override("font_size", 11)
	if _is_skills_sort_mode and not skill_code.is_empty():
		name_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		name_lbl.set_drag_forwarding(
			_skill_row_get_drag_data.bind(skill_code),
			_skill_row_can_drop_data.bind(skill_code),
			_skill_row_drop_data.bind(skill_code)
		)
	skills_grid.add_child(name_lbl)

	var level_lbl := Label.new()
	level_lbl.text = str(percent)
	level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	level_lbl.add_theme_font_size_override("font_size", 13)
	skills_grid.add_child(level_lbl)

	var prof_lbl := Label.new()
	prof_lbl.text = _format_prof_suffix(prof_level)
	prof_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_apply_prof_level_color(prof_lbl, prof_level)
	prof_lbl.add_theme_font_size_override("font_size", 13)
	skills_grid.add_child(prof_lbl)


## Строит видимый список навыков (skills_grid) из _skills_for_settings, используя percent из кэша.
func _rebuild_skills_grid_from_settings_cache() -> void:
	if not skills_grid:
		return
	skills_grid.columns = 5 if _is_skills_sort_mode else 3
	for child in skills_grid.get_children():
		child.queue_free()
	var visible_skills: Array = []
	for entry in _skills_for_settings:
		if not (entry is Dictionary):
			continue
		if not bool((entry as Dictionary).get("visible", false)):
			continue
		visible_skills.append(entry)
	visible_skills.sort_custom(func(a, b):
		if not (a is Dictionary) or not (b is Dictionary):
			return false
		var ao := _effective_skill_order(int((a as Dictionary).get("order", 0)))
		var bo := _effective_skill_order(int((b as Dictionary).get("order", 0)))
		return ao > bo
	)
	for idx in range(visible_skills.size()):
		var entry_any: Variant = visible_skills[idx]
		var d := entry_any as Dictionary
		_add_skill_row_to_grid(d, {}, {}, {}, idx, visible_skills.size())  ## В кэше percent уже готов, формулы не нужны.


	# Пересчитываем высоту/прокрутку по текущему набору отображаемых навыков,
	# используя сохранённую высоту строки, чтобы не было скачка при первом клике.
	if skills_scroll:
		var count: int = max(1, visible_skills.size())
		# Используем сохранённую высоту строки, чтобы высота блока не "прыгала"
		# при переключении режима сортировки (смене количества колонок).
		var row_h := _skill_row_height
		if row_h <= 0.0:
			# Fallback: если по какой-то причине ещё не успели сохранить высоту строки.
			var combined_y := float(skills_grid.get_combined_minimum_size().y)
			row_h = combined_y / float(count)
			_skill_row_height = row_h
		_update_skills_scroll_height(count, row_h)


## Даёт краткий суффикс уровня владения для отображения рядом с числом.
## Примеры: (б), (м); для новичка пустая строка.
func _format_prof_suffix(prof_level: String) -> String:
	if prof_level == _Skills.PROF_VETERAN:
		return "(б)"
	if prof_level == _Skills.PROF_MASTER:
		return "(м)"
	return ""


## Подбирает цвет текста для уровня владения (подсвечиваем только текст).
func _apply_prof_level_color(lbl: Label, prof_level: String) -> void:
	var color := AppTheme.COLOR_TEXT
	if prof_level == _Skills.PROF_VETERAN:
		color = AppTheme.COLOR_VETERAN
	elif prof_level == _Skills.PROF_MASTER:
		color = AppTheme.COLOR_MASTER
	lbl.add_theme_color_override("font_color", color)
