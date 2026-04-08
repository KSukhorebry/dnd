extends BaseScreen
## Сцена создания нового персонажа: выбор расы, характеристики, навыки.

const _Stats := preload("res://data/stats.gd")
const _Races := preload("res://data/races.gd")
const _Skills := preload("res://data/skills.gd")
const _Feats := preload("res://data/feats.gd")
const _DerivedStats := preload("res://data/derived_stats.gd")
const _SkillFormulas := preload("res://data/skill_formulas.gd")
const _SkillHintCircle := preload("res://scripts/SkillHintCircle.gd")

const SCENE_CHARACTER_SELECT := "res://scenes/character/CharacterSelect.tscn"
const SKILL_ROW_NAME_MIN_WIDTH := 58
const SKILL_ROW_PERCENT_WIDTH := 24
const SKILL_ROW_PROF_OPT_WIDTH := 80
const RETRY_COOLDOWN_SEC := 3.0
const GENDER_MALE := "male"
const GENDER_FEMALE := "female"

@onready var background: ColorRect = $Background
@onready var margin: MarginContainer = $Margin
@onready var scroll: ScrollContainer = $Margin/Scroll
@onready var scroll_vbox: VBoxContainer = $Margin/Scroll/VBox
@onready var title_label: Label = $Margin/Scroll/VBox/Header/Title
@onready var back_btn: Button = $Margin/Scroll/VBox/Header/BackButton
@onready var race_card: PanelContainer = $Margin/Scroll/VBox/RaceCard
@onready var race_btn_human: Button = $Margin/Scroll/VBox/RaceCard/RaceMargin/RaceVBox/RaceHBox/RaceBtnHuman
@onready var race_btn_dwarf: Button = $Margin/Scroll/VBox/RaceCard/RaceMargin/RaceVBox/RaceHBox/RaceBtnDwarf
@onready var info_card: PanelContainer = $Margin/Scroll/VBox/InfoCard
@onready var name_edit: LineEdit = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/InfoInputRow/NameEdit
@onready var age_spin: SpinBox = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/InfoInputRow/AgeSpin
@onready var gender_btn_male: Button = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/InfoGenderRow/GenderHBox/GenderBtnMale
@onready var gender_btn_female: Button = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/InfoGenderRow/GenderHBox/GenderBtnFemale
@onready var lbl_hp_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblHpValue
@onready var lbl_od_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblOdValue
@onready var lbl_mana_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblManaValue
@onready var lbl_weight_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblWeightValue
@onready var lbl_crit_hit_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblCritHitValue
@onready var lbl_crit_miss_value: Label = $Margin/Scroll/VBox/InfoCard/InfoMargin/InfoVBox/DerivedGrid/LblCritMissValue
@onready var stats_skills_card: PanelContainer = $Margin/Scroll/VBox/StatsSkillsCard
@onready var stats_grid: GridContainer = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/StatsPanel/StatsGrid
@onready var stats_points_label: Label = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/StatsPanel/StatsHeader/StatsPointsLabel
@onready var skills_points_label: Label = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/SkillsHeader/SkillsPointsLabel
@onready var cat_combat_list: VBoxContainer = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/CategoriesHBox/CatCombat/CatCombatList
@onready var cat_social_list: VBoxContainer = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/CategoriesHBox/CatSocial/CatSocialList
@onready var cat_crafts_list: VBoxContainer = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/CategoriesHBox/CatCrafts/CatCraftsList
@onready var cat_magic_list: VBoxContainer = $Margin/Scroll/VBox/StatsSkillsCard/StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/CategoriesHBox/CatMagic/CatMagicList
@onready var feats_card: PanelContainer = $Margin/Scroll/VBox/FeatsCard
@onready var feats_grid: GridContainer = $Margin/Scroll/VBox/FeatsCard/FeatsMargin/FeatsVBox/FeatsGrid
@onready var create_btn: Button = $Margin/Scroll/VBox/Buttons/CreateButton
@onready var back_btn2: Button = $Margin/Scroll/VBox/Buttons/BackButton2

var _race: String = ""  # UUID расы (заполняется после загрузки данных)
var _gender: String = GENDER_MALE
var _spin_boxes: Dictionary = {}
var _skill_proficiency: Dictionary = {}
var _skill_rows: Dictionary = {}
var _skill_order: Array = []  # порядок навыков в UI (для снятия с конца при нехватке очков)
var _skill_tooltip_layer: CanvasLayer = null
var _skill_tooltip_panel: PanelContainer = null
var _skill_tooltip_label: Label = null
var _selected_feat_ids: Array = []  # Array of perk id (string), для отправки на API
var _feat_cards: Dictionary = {}
var _error_label: Label = null
var _loader: CanvasLayer = null
# Повтор загрузки при ошибке (кнопка «Повторить» + автоповтор по таймеру)
var _retry_btn: Button = null
var _retry_timer: SceneTreeTimer = null


func _ready() -> void:
	margin.visible = false
	_init_loader()
	_init_spin_boxes()
	_init_skill_tooltip_popup()
	_apply_theme()
	_connect_signals()
	_update_scroll_content_width()
	scroll.resized.connect(_update_scroll_content_width)
	_apply_race_ui()
	_update_race_limits()
	_update_total()
	_update_derived_labels()
	_build_feats_ui()
	_init_error_label()
	_start_fetch_chain()


const _LoaderOverlay := preload("res://scripts/LoaderOverlay.gd")

func _init_loader() -> void:
	_loader = _LoaderOverlay.new()
	add_child(_loader)


func _show_content() -> void:
	if _loader:
		_loader.dismiss()
		_loader = null
	margin.visible = true
	create_btn.disabled = false


func _init_error_label() -> void:
	_error_label = Label.new()
	_error_label.visible = false
	_error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_error_label.custom_minimum_size.x = 400
	var buttons_node: Node = create_btn.get_parent()
	scroll_vbox.add_child(_error_label)
	scroll_vbox.move_child(_error_label, buttons_node.get_index())
	_error_label.add_theme_color_override("font_color", AppTheme.COLOR_ERROR)
	_error_label.add_theme_font_size_override("font_size", 12)


func _show_error(msg: String) -> void:
	_error_label.text = msg
	_error_label.visible = not msg.is_empty()


func _show_data_load_error(what: String) -> void:
	_show_error("%s не загружены." % what)
	_show_retry_button()
	_start_retry_cooldown()


func _show_retry_button() -> void:
	if not _retry_btn:
		_init_retry_button()
	_retry_btn.visible = true


func _hide_retry_button() -> void:
	if _retry_btn:
		_retry_btn.visible = false


func _init_retry_button() -> void:
	_retry_btn = Button.new()
	_retry_btn.text = "Повторить"
	_retry_btn.pressed.connect(_on_retry_pressed)
	var buttons_node: Node = create_btn.get_parent()
	scroll_vbox.add_child(_retry_btn)
	scroll_vbox.move_child(_retry_btn, buttons_node.get_index() + 1)
	AppTheme.style_button_secondary(_retry_btn)


func _start_retry_cooldown() -> void:
	_cancel_retry_timer()
	_retry_timer = get_tree().create_timer(RETRY_COOLDOWN_SEC)
	_retry_timer.timeout.connect(_on_retry_cooldown_fired, CONNECT_ONE_SHOT)


func _cancel_retry_timer() -> void:
	_retry_timer = null


func _on_retry_cooldown_fired() -> void:
	_retry_timer = null
	# Автоповтор только если пользователь ещё не нажал «Повторить»
	if _retry_btn and _retry_btn.visible:
		_do_retry()


func _on_retry_pressed() -> void:
	_cancel_retry_timer()
	_do_retry()


func _do_retry() -> void:
	_show_error("")
	_hide_retry_button()
	margin.visible = false
	_init_loader()
	_fetch_character_creation_data()


func _start_fetch_chain() -> void:
	# Короткая задержка: при переходе с CharacterSelect в полёте мог остаться запрос characters.
	var t := get_tree().create_timer(0.15)
	t.timeout.connect(_fetch_character_creation_data, CONNECT_ONE_SHOT)


func _fetch_character_creation_data() -> void:
	var headers: PackedStringArray = Auth.auth_header()
	Api.get_character_creation_data(headers, _on_character_creation_data)


func _on_character_creation_data(result: int, response_code: int, body: PackedByteArray) -> void:
	if not _is_http_ok(result, response_code):
		_show_data_load_error("Данные")
		_show_content()
		return
	var data = Api.parse_json(body)
	if data is not Dictionary:
		_show_data_load_error("Данные")
		_show_content()
		return
	var load_ok: bool = true
	if data.get("races") is Array and data["races"].size() > 0:
		_Races.load_from_api(data["races"])
		if _race.is_empty():
			_race = _Races.get_race_id_by_code(_Races.RACE_HUMAN)
		_apply_race_ui()
		_update_race_limits()
	if data.get("skills") is Array and data["skills"].size() > 0:
		_Skills.load_from_api(data["skills"])
		_init_skill_data()
		_build_skills_ui()
		_update_skill_points_label()
		_update_all_skill_displays()
	else:
		_show_data_load_error("Навыки")
		load_ok = false
	# skill_formulas: бэкенд отдаёт массив [{key, terms}, ...] (навыки + производные hp, mana и т.д. из CharacterFormula)
	var formulas_raw = data.get("skill_formulas")
	if formulas_raw is Array and formulas_raw.size() > 0:
		var formulas_dict: Dictionary = {}
		var derived_dict: Dictionary = {}
		for f in formulas_raw:
			if f is Dictionary and f.has("key"):
				var key_str: String = str(f["key"])
				var terms = f.get("terms", [])
				formulas_dict[key_str] = terms
				if key_str in _DerivedStats.FORMULA_KEYS:
					derived_dict[key_str] = terms
		if formulas_dict.size() > 0:
			_SkillFormulas.set_formulas_from_api(formulas_dict)
			_update_all_skill_displays()
		if derived_dict.size() > 0:
			_DerivedStats.set_formulas_from_api(derived_dict)
			_update_derived_labels()
	elif formulas_raw is Dictionary and formulas_raw.size() > 0:
		_SkillFormulas.set_formulas_from_api(formulas_raw)
		_update_all_skill_displays()
	var perks_data: Variant = data.get("perks")
	if perks_data is Array and perks_data.size() > 0:
		_Feats.set_feats_from_api(perks_data)
		_build_feats_ui()
		_refresh_points_ui()
	else:
		_show_data_load_error("Перки")
		load_ok = false
	if load_ok:
		_cancel_retry_timer()
		_hide_retry_button()
	_show_content()


func _is_http_ok(result: int, response_code: int) -> bool:
	return result == HTTPRequest.RESULT_SUCCESS and response_code == 200


func _refresh_points_ui() -> void:
	_update_skill_points_label()
	_update_all_skill_displays()
	_update_feats_style()


func _init_spin_boxes() -> void:
	for key in _Stats.STAT_KEYS:
		var node_name: String = _Stats.STAT_NODE_NAMES[key]
		var spin: SpinBox = stats_grid.get_node(node_name)
		_spin_boxes[key] = spin


func _init_skill_data() -> void:
	var by_cat: Dictionary = _Skills.get_skills_by_category()
	for cat in by_cat:
		for skill_id in by_cat[cat]:
			_skill_proficiency[skill_id] = _Skills.PROF_NOVICE


func _init_skill_tooltip_popup() -> void:
	_skill_tooltip_layer = CanvasLayer.new()
	_skill_tooltip_layer.layer = 100
	_skill_tooltip_panel = PanelContainer.new()
	_skill_tooltip_panel.visible = false
	_skill_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	AppTheme.style_tooltip_panel(_skill_tooltip_panel, 8)
	var inner := MarginContainer.new()
	inner.add_theme_constant_override("margin_left", 6)
	inner.add_theme_constant_override("margin_right", 6)
	inner.add_theme_constant_override("margin_top", 6)
	inner.add_theme_constant_override("margin_bottom", 6)
	_skill_tooltip_panel.add_child(inner)
	_skill_tooltip_label = Label.new()
	_skill_tooltip_label.add_theme_font_size_override("font_size", 10)
	_skill_tooltip_label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	_skill_tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skill_tooltip_label.custom_minimum_size.x = 200
	inner.add_child(_skill_tooltip_label)
	_skill_tooltip_layer.add_child(_skill_tooltip_panel)
	add_child(_skill_tooltip_layer)


func _on_skill_hint_entered(skill_id: String, hint_control: Control) -> void:
	_skill_tooltip_label.text = _SkillFormulas.get_formula_tooltip(_Skills.get_skill_code(skill_id))
	_skill_tooltip_panel.position = hint_control.get_global_position() + Vector2(0, hint_control.size.y + 4)
	_skill_tooltip_panel.visible = true


func _on_skill_hint_exited() -> void:
	_skill_tooltip_panel.visible = false


func _get_skill_points_total() -> int:
	return int(_spin_boxes["intelligence"].value / 2.0)


func _get_skill_points_spent() -> int:
	var spent: int = 0
	for skill_id in _skill_proficiency:
		spent += _Skills.PROFICIENCY_COSTS.get(_skill_proficiency[skill_id], 0)
	return spent


func _get_feats_points_spent() -> int:
	return _Feats.get_total_cost(_selected_feat_ids)


func _get_skill_points_available() -> int:
	return _get_skill_points_total() - _get_skill_points_spent() - _get_feats_points_spent()


## Текущие уровни владения по коду навыка (для формул и API).
func _proficiencies_by_code() -> Dictionary:
	var out: Dictionary = {}
	for skill_id in _skill_proficiency:
		var code: String = _Skills.get_skill_code(skill_id)
		if code.is_empty():
			continue
		out[code] = _skill_proficiency[skill_id]
	return out


func _get_skill_percent(skill_id: String) -> int:
	var stats: Dictionary = _get_stat_values()
	var prof: String = _skill_proficiency.get(skill_id, _Skills.PROF_NOVICE)
	var skill_code: String = _Skills.get_skill_code(skill_id)
	return _SkillFormulas.get_skill_percent(stats, skill_code, prof, _proficiencies_by_code())


func _build_skills_ui() -> void:
	_clear_skill_lists()
	_skill_rows.clear()
	_skill_order.clear()
	var name_min_width := _get_skill_name_min_width()
	var cat_lists := {
		_Skills.SKILL_CAT_COMBAT: cat_combat_list,
		_Skills.SKILL_CAT_SOCIAL: cat_social_list,
		_Skills.SKILL_CAT_CRAFTS: cat_crafts_list,
		_Skills.SKILL_CAT_MAGIC: cat_magic_list
	}
	var by_cat: Dictionary = _Skills.get_skills_by_category()
	for cat in by_cat:
		var list: VBoxContainer = cat_lists.get(cat)
		if not list:
			continue
		for skill_id in by_cat[cat]:
			_skill_order.append(skill_id)
			var row := _make_skill_row(skill_id, name_min_width)
			list.add_child(row)


func _clear_skill_lists() -> void:
	for c in [cat_combat_list, cat_social_list, cat_crafts_list, cat_magic_list]:
		for child in c.get_children():
			child.queue_free()


func _get_skill_name_min_width() -> int:
	var measure_lbl := Label.new()
	measure_lbl.add_theme_font_size_override("font_size", 9)
	add_child(measure_lbl)
	var max_w := 0
	var by_cat: Dictionary = _Skills.get_skills_by_category()
	for cat in by_cat:
		for skill_id in by_cat[cat]:
			measure_lbl.text = _Skills.get_skill_name(skill_id)
			var w := int(measure_lbl.get_combined_minimum_size().x)
			if w > max_w:
				max_w = w
	measure_lbl.queue_free()
	return max_w + 4 if max_w > 0 else SKILL_ROW_NAME_MIN_WIDTH


func _make_skill_row(skill_id: String, name_min_width: int = SKILL_ROW_NAME_MIN_WIDTH) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size.y = 14

	var name_lbl := Label.new()
	name_lbl.text = _Skills.get_skill_name(skill_id)
	name_lbl.add_theme_font_size_override("font_size", 9)
	name_lbl.custom_minimum_size.x = name_min_width
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	row.add_child(name_lbl)

	var hint_circle: Control = _SkillHintCircle.new()
	hint_circle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hint_circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint_circle.mouse_entered.connect(_on_skill_hint_entered.bind(skill_id, hint_circle))
	hint_circle.mouse_exited.connect(_on_skill_hint_exited)
	row.add_child(hint_circle)

	var percent_lbl := Label.new()
	percent_lbl.add_theme_font_size_override("font_size", 9)
	percent_lbl.custom_minimum_size.x = SKILL_ROW_PERCENT_WIDTH
	percent_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	row.add_child(percent_lbl)

	var prof_opt := OptionButton.new()
	prof_opt.add_theme_font_size_override("font_size", 9)
	prof_opt.custom_minimum_size.x = SKILL_ROW_PROF_OPT_WIDTH
	prof_opt.add_item(_Skills.PROFICIENCY_NAMES[_Skills.PROF_NOVICE], 0)
	prof_opt.add_item(_Skills.PROFICIENCY_NAMES[_Skills.PROF_VETERAN], 1)
	prof_opt.add_item(_Skills.PROFICIENCY_NAMES[_Skills.PROF_MASTER], 2)
	prof_opt.selected = 0
	AppTheme.style_proficiency_option_button(prof_opt, _Skills.PROF_NOVICE)
	prof_opt.item_selected.connect(_on_proficiency_changed.bind(skill_id))
	row.add_child(prof_opt)

	_skill_rows[skill_id] = {"percent_lbl": percent_lbl, "prof_opt": prof_opt}
	return row


func _build_feats_ui() -> void:
	for child in feats_grid.get_children():
		child.queue_free()
	_feat_cards.clear()
	for feat in _Feats.get_list():
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.gui_input.connect(_on_feat_card_gui_input.bind(feat["id"]))
		var inner := MarginContainer.new()
		inner.add_theme_constant_override("margin_left", 6)
		inner.add_theme_constant_override("margin_right", 6)
		inner.add_theme_constant_override("margin_top", 4)
		inner.add_theme_constant_override("margin_bottom", 4)
		card.add_child(inner)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)
		inner.add_child(hbox)
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 2)
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var title_hbox := HBoxContainer.new()
		title_hbox.add_theme_constant_override("separation", 6)
		var name_lbl := Label.new()
		name_lbl.text = feat["name_ru"]
		name_lbl.add_theme_font_size_override("font_size", 10)
		name_lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_hbox.add_child(name_lbl)
		var cost_lbl := Label.new()
		cost_lbl.text = "%d оч." % feat.get("cost", 1)
		cost_lbl.add_theme_font_size_override("font_size", 9)
		cost_lbl.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
		title_hbox.add_child(cost_lbl)
		vbox.add_child(title_hbox)
		var desc_lbl := Label.new()
		desc_lbl.text = feat["description"]
		desc_lbl.add_theme_font_size_override("font_size", 9)
		desc_lbl.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size.x = 120
		vbox.add_child(desc_lbl)
		hbox.add_child(vbox)
		AppTheme.style_feat_card(card, false)
		feats_grid.add_child(card)
		_feat_cards[feat["id"]] = {"panel": card}
	_refresh_points_ui()


func _update_feats_style() -> void:
	var available: int = _get_skill_points_available()
	for feat_id in _feat_cards:
		var data: Dictionary = _feat_cards[feat_id]
		var panel: PanelContainer = data["panel"]
		var selected: bool = feat_id in _selected_feat_ids
		var can_afford: bool = available >= _Feats.get_cost(feat_id)
		AppTheme.style_feat_card(panel, selected)
		var interactive: bool = selected or can_afford
		panel.mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
		panel.modulate = Color.WHITE if interactive else AppTheme.COLOR_FEAT_DISABLED_MODULATE


func _on_feat_card_gui_input(event: InputEvent, feat_id: String) -> void:
	if not event is InputEventMouseButton:
		return
	var e: InputEventMouseButton = event as InputEventMouseButton
	if e.button_index != MOUSE_BUTTON_LEFT or not e.pressed:
		return
	var idx: int = _selected_feat_ids.find(feat_id)
	if idx >= 0:
		_selected_feat_ids.remove_at(idx)
	else:
		var cost: int = _Feats.get_cost(feat_id)
		if _get_skill_points_available() < cost:
			return
		_selected_feat_ids.append(feat_id)
	_refresh_points_ui()
	get_viewport().set_input_as_handled()


func _on_proficiency_changed(index: int, skill_id: String) -> void:
	var prof_keys := [_Skills.PROF_NOVICE, _Skills.PROF_VETERAN, _Skills.PROF_MASTER]
	var new_prof: String = prof_keys[index]
	var old_prof: String = _skill_proficiency.get(skill_id, _Skills.PROF_NOVICE)
	var old_cost: int = _Skills.PROFICIENCY_COSTS.get(old_prof, 0)
	var new_cost: int = _Skills.PROFICIENCY_COSTS.get(new_prof, 0)
	var delta: int = new_cost - old_cost
	var available: int = _get_skill_points_total() - _get_skill_points_spent() - _get_feats_points_spent() + old_cost
	if delta > 0 and available < delta:
		var prof_opt: OptionButton = _skill_rows[skill_id]["prof_opt"]
		prof_opt.item_selected.disconnect(_on_proficiency_changed.bind(skill_id))
		prof_opt.selected = prof_keys.find(old_prof)
		prof_opt.item_selected.connect(_on_proficiency_changed.bind(skill_id))
		return
	_skill_proficiency[skill_id] = new_prof
	_refresh_points_ui()


func _update_skill_points_label() -> void:
	var available: int = _get_skill_points_available()
	var total: int = _get_skill_points_total()
	skills_points_label.text = "Очки: %d / %d" % [available, total]


func _update_skill_display(skill_id: String) -> void:
	var row_data = _skill_rows.get(skill_id)
	if not row_data:
		return
	var percent_lbl: Label = row_data["percent_lbl"]
	var prof_opt: OptionButton = row_data["prof_opt"]
	percent_lbl.text = "%d%%" % _get_skill_percent(skill_id)
	var available: int = _get_skill_points_available()
	var current_prof: String = _skill_proficiency.get(skill_id, _Skills.PROF_NOVICE)
	var current_cost: int = _Skills.PROFICIENCY_COSTS.get(current_prof, 0)
	prof_opt.disabled = (available == 0 and current_cost == 0)
	AppTheme.style_proficiency_option_button(prof_opt, current_prof)
	var popup: PopupMenu = prof_opt.get_popup()
	var prof_keys := [_Skills.PROF_NOVICE, _Skills.PROF_VETERAN, _Skills.PROF_MASTER]
	for i in range(3):
		var target_cost: int = _Skills.PROFICIENCY_COSTS.get(prof_keys[i], 0)
		var delta: int = target_cost - current_cost
		popup.set_item_disabled(i, delta > 0 and available < delta)


func _update_all_skill_displays() -> void:
	for skill_id in _skill_rows:
		_update_skill_display(skill_id)


func _update_scroll_content_width() -> void:
	scroll_vbox.custom_minimum_size.x = scroll.size.x


func _connect_signals() -> void:
	back_btn.pressed.connect(_on_back_pressed)
	back_btn2.pressed.connect(_on_back_pressed)
	create_btn.pressed.connect(_on_create_pressed)
	race_btn_human.pressed.connect(_on_race_human_pressed)
	race_btn_dwarf.pressed.connect(_on_race_dwarf_pressed)
	gender_btn_male.pressed.connect(_on_gender_male_pressed)
	gender_btn_female.pressed.connect(_on_gender_female_pressed)
	for key in _spin_boxes:
		_spin_boxes[key].value_changed.connect(_on_stat_changed)
	name_edit.text_changed.connect(_on_name_or_age_changed)
	age_spin.value_changed.connect(_on_name_or_age_changed)


func _apply_race_limits() -> void:
	for key in _Stats.STAT_KEYS:
		var spin: SpinBox = _spin_boxes[key]
		var max_val: int = _Races.get_stat_max(key, _race)
		spin.max_value = max_val
		if int(spin.value) > max_val:
			spin.value = max_val


func _update_race_limits() -> void:
	_apply_race_limits()
	_update_total()


func _apply_race_ui() -> void:
	AppTheme.style_race_button(race_btn_human, _race == _Races.get_race_id_by_code(_Races.RACE_HUMAN))
	AppTheme.style_race_button(race_btn_dwarf, _race == _Races.get_race_id_by_code(_Races.RACE_DWARF))


func _apply_gender_ui() -> void:
	AppTheme.style_race_button(gender_btn_male, _gender == GENDER_MALE)
	AppTheme.style_race_button(gender_btn_female, _gender == GENDER_FEMALE)


func _on_race_human_pressed() -> void:
	_race = _Races.get_race_id_by_code(_Races.RACE_HUMAN)
	_apply_race_ui()
	_update_race_limits()


func _on_race_dwarf_pressed() -> void:
	_race = _Races.get_race_id_by_code(_Races.RACE_DWARF)
	_apply_race_ui()
	_update_race_limits()


func _on_gender_male_pressed() -> void:
	_gender = GENDER_MALE
	_apply_gender_ui()


func _on_gender_female_pressed() -> void:
	_gender = GENDER_FEMALE
	_apply_gender_ui()


func _on_name_or_age_changed(_arg: Variant = null) -> void:
	_update_total()


func _on_stat_changed(_value: float) -> void:
	_ensure_skill_points_valid()
	_ensure_feats_valid()
	_update_total()
	_update_derived_labels()
	_refresh_points_ui()


func _ensure_feats_valid() -> void:
	while _get_skill_points_available() < 0 and _selected_feat_ids.size() > 0:
		_selected_feat_ids.pop_back()


func _ensure_skill_points_valid() -> void:
	while _get_skill_points_available() < 0 and _skill_order.size() > 0:
		var downgraded := false
		for i in range(_skill_order.size() - 1, -1, -1):
			var skill_id: String = _skill_order[i]
			var prof: String = _skill_proficiency.get(skill_id, _Skills.PROF_NOVICE)
			var cost: int = _Skills.PROFICIENCY_COSTS.get(prof, 0)
			if cost <= 0:
				continue
			_skill_proficiency[skill_id] = _Skills.PROF_NOVICE
			var row = _skill_rows.get(skill_id)
			if row:
				var prof_opt: OptionButton = row["prof_opt"]
				prof_opt.item_selected.disconnect(_on_proficiency_changed.bind(skill_id))
				prof_opt.selected = 0
				prof_opt.item_selected.connect(_on_proficiency_changed.bind(skill_id))
			downgraded = true
			break
		if not downgraded:
			break


func _get_stat_values() -> Dictionary:
	var values: Dictionary = {}
	for key in _Stats.STAT_KEYS:
		values[key] = int(_spin_boxes[key].value)
	return values


func _update_derived_labels() -> void:
	var stats: Dictionary = _get_stat_values()
	lbl_hp_value.text = str(_DerivedStats.calc_hp(stats))
	lbl_od_value.text = str(_DerivedStats.calc_action_points(stats))
	lbl_mana_value.text = str(_DerivedStats.calc_mana(stats))
	lbl_weight_value.text = str(_DerivedStats.calc_carry_weight(stats)) + " кг"
	lbl_crit_hit_value.text = str(_DerivedStats.calc_crit_hit_percent(stats))
	var crit_miss_raw: int = clampi(_DerivedStats.calc_crit_miss_percent(stats), 0, 100)
	lbl_crit_miss_value.text = str(100 - crit_miss_raw)


func _get_stats_remaining() -> int:
	var total: int = 0
	for key in _spin_boxes:
		total += int(_spin_boxes[key].value)
	return _Stats.TOTAL_MAX - total


func _update_total() -> void:
	var remaining: int = _get_stats_remaining()
	_clamp_stats_if_overflow()
	_update_stat_spin_limits()
	remaining = _get_stats_remaining()
	stats_points_label.text = "Осталось: %d" % remaining
	stats_points_label.add_theme_color_override("font_color", AppTheme.COLOR_SUCCESS if remaining >= 0 else AppTheme.COLOR_ERROR)


func _clamp_stats_if_overflow() -> void:
	var remaining: int = _get_stats_remaining()
	if remaining >= 0:
		return
	for _i in range(-remaining):
		var best_key: String = ""
		var best_val: int = 0
		for key in _Stats.STAT_KEYS:
			var v: int = int(_spin_boxes[key].value)
			if v > _Stats.STAT_MIN and (best_key.is_empty() or v > best_val):
				best_key = key
				best_val = v
		if best_key.is_empty():
			break
		var spin: SpinBox = _spin_boxes[best_key]
		spin.value_changed.disconnect(_on_stat_changed)
		spin.value = best_val - 1
		spin.value_changed.connect(_on_stat_changed)


func _update_stat_spin_limits() -> void:
	var remaining: int = _get_stats_remaining()
	for key in _Stats.STAT_KEYS:
		var spin: SpinBox = _spin_boxes[key]
		var race_max: int = _Races.get_stat_max(key, _race)
		var effective_max: int = mini(race_max, int(spin.value) + maxi(0, remaining))
		if spin.max_value != effective_max:
			spin.max_value = effective_max


func _is_valid() -> bool:
	return _get_validation_error().is_empty()


func _validate_stats(race: String, values: Dictionary) -> bool:
	var total: int = 0
	for key in _Stats.STAT_KEYS:
		var v: int = int(values.get(key, 0))
		total += v
		var max_val: int = _Races.get_stat_max(key, race)
		if v < _Stats.STAT_MIN or v > max_val:
			return false
	return total == _Stats.TOTAL_MAX


func _get_validation_error() -> String:
	if name_edit.text.strip_edges().length() == 0:
		return "Введите имя персонажа"
	if int(age_spin.value) < 1 or int(age_spin.value) > 500:
		return "Возраст должен быть от 1 до 500"
	var remaining: int = _get_stats_remaining()
	if remaining != 0:
		return "Потратьте все очки характеристик (осталось: %d)" % remaining
	if not _validate_stats(_race, _get_stat_values()):
		return "Проверьте лимиты характеристик для выбранной расы"
	var skill_avail: int = _get_skill_points_available()
	if skill_avail != 0:
		return "Потратьте все очки навыков (осталось: %d)" % skill_avail
	return ""


func _apply_theme() -> void:
	background.color = AppTheme.COLOR_BG
	for card in [race_card, info_card, stats_skills_card, feats_card]:
		AppTheme.style_panel(card)
	_apply_theme_labels()
	AppTheme.style_input(name_edit)
	_apply_theme_spin_boxes()
	_apply_race_ui()
	_apply_gender_ui()
	AppTheme.style_button_primary(back_btn)
	AppTheme.style_button_primary(back_btn2)
	AppTheme.style_button_primary(create_btn)


func _apply_theme_labels() -> void:
	title_label.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	race_card.get_node("RaceMargin/RaceVBox/RaceTitle").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	info_card.get_node("InfoMargin/InfoVBox/InfoTitle").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	var info_base := "InfoMargin/InfoVBox"
	info_card.get_node(info_base + "/InfoInputRow/LblName").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	info_card.get_node(info_base + "/InfoInputRow/LblAge").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	info_card.get_node(info_base + "/InfoGenderRow/LblGender").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	for lbl in [lbl_hp_value, lbl_od_value, lbl_mana_value, lbl_weight_value, lbl_crit_hit_value, lbl_crit_miss_value]:
		lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	var derived_grid_base := info_base + "/DerivedGrid"
	for lbl_key in ["LblHp", "LblOd", "LblMana", "LblWeight", "LblCritHit", "LblCritMiss"]:
		info_card.get_node(derived_grid_base + "/" + lbl_key).add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	stats_skills_card.get_node("StatsSkillsMargin/StatsSkillsHBox/StatsPanel/StatsHeader/StatsTitle").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	stats_points_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	stats_skills_card.get_node("StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/SkillsHeader/SkillsTitle").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	skills_points_label.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	var skills_base := "StatsSkillsMargin/StatsSkillsHBox/SkillsPanel/CategoriesHBox"
	for cat in [stats_skills_card.get_node(skills_base + "/CatCombat/CatCombatLabel"),
			stats_skills_card.get_node(skills_base + "/CatSocial/CatSocialLabel"),
			stats_skills_card.get_node(skills_base + "/CatCrafts/CatCraftsLabel"),
			stats_skills_card.get_node(skills_base + "/CatMagic/CatMagicLabel")]:
		cat.add_theme_color_override("font_color", AppTheme.COLOR_MUTED)
	feats_card.get_node("FeatsMargin/FeatsVBox/FeatsTitle").add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	for key in _Stats.STAT_KEYS:
		var lbl: Label = stats_grid.get_node("Lbl" + _Stats.STAT_NODE_NAMES[key])
		lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)


func _apply_theme_spin_boxes() -> void:
	for key in _spin_boxes:
		AppTheme.style_input(_spin_boxes[key])
	AppTheme.style_input(age_spin)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(SCENE_CHARACTER_SELECT)


func _on_create_pressed() -> void:
	_show_error("")
	var validation_err: String = _get_validation_error()
	if not validation_err.is_empty():
		_show_error(validation_err)
		return
	var perk_ids: Array = []
	for id_str in _selected_feat_ids:
		if str(id_str).is_valid_int():
			perk_ids.append(int(id_str))
	var race_payload: Variant = _race
	if str(_race).is_valid_int():
		race_payload = int(_race)
	var payload: Dictionary = {
		"name": name_edit.text.strip_edges(),
		"age": int(age_spin.value),
		"gender": _gender,
		"race": race_payload,
		"stats": _get_stat_values(),
		"skills": _skill_proficiency.duplicate(),
		"perks": perk_ids,
	}
	var headers: PackedStringArray = Auth.auth_header()
	if headers.is_empty():
		push_error("Не авторизован")
		return
	create_btn.disabled = true
	Api.post_json(Api.PATH_CHARACTERS, payload, headers, _on_create_response)


func _on_create_response(result: int, response_code: int, body: PackedByteArray) -> void:
	create_btn.disabled = false
	if result == HTTPRequest.RESULT_SUCCESS and response_code in [200, 201]:
		var parsed = Api.parse_json(body)
		if parsed is Dictionary and parsed.has("id"):
			Auth.pending_focus_character_id = int(parsed["id"])
		get_tree().change_scene_to_file(SCENE_CHARACTER_SELECT)
		return
	var err_msg: String
	if result != HTTPRequest.RESULT_SUCCESS:
		err_msg = Api.network_error_message(result)
	else:
		err_msg = "Ошибка создания персонажа"
	if result == HTTPRequest.RESULT_SUCCESS and body.size() > 0:
		var parsed = Api.parse_json(body)
		if parsed is Dictionary:
			if parsed.has("detail"):
				var detail = parsed["detail"]
				if detail is Array:
					err_msg = "\n".join(detail)
				elif detail is String:
					err_msg = detail
			else:
				# Ошибки валидации DRF: { "field": ["msg"], ... }
				var parts: PackedStringArray = []
				for key in parsed.keys():
					var val = parsed[key]
					if val is Array:
						parts.append("%s: %s" % [key, "\n".join(val)])
					else:
						parts.append("%s: %s" % [key, str(val)])
				if parts.size() > 0:
					err_msg = "\n".join(parts)
	_show_error(err_msg)
