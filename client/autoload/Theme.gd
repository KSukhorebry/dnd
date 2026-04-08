extends Node
## Autoload "AppTheme": цвета и хелперы стилей для тёмной темы.

const COLOR_BG := Color("#0d0d12")
const COLOR_CARD := Color("#16161e")
const COLOR_CARD_BORDER := Color("#2a2a36")
const COLOR_ROW := Color("#1a1a24")
const COLOR_ROW_SELECTED := Color("#2a2540")
const COLOR_ROW_BORDER := Color("#2a2a36")
const COLOR_INPUT := Color("#1c1c24")
const COLOR_INPUT_BORDER := Color("#3a3a48")
const COLOR_ACCENT := Color("#7c3aed")
const COLOR_ACCENT_HOVER := Color("#8b5cf6")
const COLOR_ACCENT_PRESSED := Color("#6d28d9")
const COLOR_TEXT := Color("#e2e8f0")
const COLOR_MUTED := Color("#94a3b8")
const COLOR_SUCCESS := Color("#34d399")
const COLOR_ERROR := Color("#f87171")
const COLOR_VETERAN := Color("#60a5fa")
const COLOR_MASTER := Color("#fbbf24")
const COLOR_TOOLTIP_BG := Color("#383838")
const COLOR_TOOLTIP_BORDER := Color("#595959")
const COLOR_FEAT_SELECTED := Color("#4a2020")
const COLOR_FEAT_BORDER_SELECTED := Color("#8b3a3a")
const COLOR_FEAT_DISABLED_MODULATE := Color(0.6, 0.6, 0.6)


func style_panel(card: PanelContainer, radius: int = 6, shadow_size: int = 3) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_CARD
	sb.border_color = COLOR_CARD_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, 2)
	card.add_theme_stylebox_override("panel", sb)


func style_button_primary(btn: Button, radius: int = 4, margin: int = 6) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_ACCENT
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = COLOR_ACCENT_HOVER
	var sb_press: StyleBoxFlat = sb.duplicate()
	sb_press.bg_color = COLOR_ACCENT_PRESSED
	var sb_dis: StyleBoxFlat = sb.duplicate()
	sb_dis.bg_color = Color(0.45, 0.35, 0.65, 0.5)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_press)
	btn.add_theme_stylebox_override("disabled", sb_dis)
	btn.add_theme_color_override("font_color", COLOR_TEXT)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT)
	btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 0.9))
	btn.add_theme_color_override("font_disabled_color", COLOR_MUTED)


func style_button_secondary(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.08)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = Color(1, 1, 1, 0.12)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb.duplicate())
	btn.add_theme_color_override("font_color", COLOR_MUTED)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT)


func style_input(ctrl: Control, radius: int = 4, margin: int = 4) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_INPUT
	sb.border_color = COLOR_INPUT_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	var sb_focus: StyleBoxFlat = sb.duplicate()
	sb_focus.border_color = COLOR_ACCENT
	ctrl.add_theme_stylebox_override("normal", sb)
	ctrl.add_theme_stylebox_override("focus", sb_focus)
	ctrl.add_theme_color_override("font_color", COLOR_TEXT)
	ctrl.add_theme_color_override("font_placeholder_color", COLOR_MUTED)
	ctrl.add_theme_color_override("font_uneditable_color", COLOR_MUTED)


func style_fullscreen_btn(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.08)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(4)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = Color(1, 1, 1, 0.12)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb.duplicate())
	btn.add_theme_color_override("font_color", COLOR_MUTED)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT)


## Круглая кнопка-иконка (фиксированный размер, полное скругление). Шрифт масштабируется с размером.
func style_round_icon_button(btn: Button, size_px: int = 56) -> void:
	var radius := size_px >> 1
	var margin := radius >> 1
	var font_size := maxi(16, int(size_px * 0.46))
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_ACCENT
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = COLOR_ACCENT_HOVER
	var sb_press: StyleBoxFlat = sb.duplicate()
	sb_press.bg_color = COLOR_ACCENT_PRESSED
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_press)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", COLOR_TEXT)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT)
	btn.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 0.9))
	btn.custom_minimum_size = Vector2(size_px, size_px)


func style_tooltip_panel(panel: PanelContainer, margin: int = 8) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_TOOLTIP_BG
	sb.border_color = COLOR_TOOLTIP_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(margin)
	panel.add_theme_stylebox_override("panel", sb)


func style_proficiency_option_button(opt: OptionButton, prof: String) -> void:
	# Базовый стиль как у обычного инпута — без цветной рамки/фона от уровня.
	style_input(opt)

	# Подсвечиваем только текст в зависимости от уровня владения.
	var text_color: Color = COLOR_TEXT
	if prof == "veteran":
		text_color = COLOR_VETERAN
	elif prof == "master":
		text_color = COLOR_MASTER

	opt.add_theme_color_override("font_color", text_color)
	opt.add_theme_color_override("font_hover_color", text_color)
	opt.add_theme_color_override("font_focus_color", text_color)


func style_race_button(btn: Button, selected: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_ROW_SELECTED if selected else COLOR_ROW
	sb.border_color = COLOR_ACCENT if selected else COLOR_ROW_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(6)
	btn.add_theme_stylebox_override("normal", sb)
	var sb_hover: StyleBoxFlat = sb.duplicate()
	sb_hover.bg_color = (COLOR_ROW_SELECTED if selected else COLOR_ROW).lightened(0.08)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb.duplicate())
	btn.add_theme_color_override("font_color", COLOR_TEXT)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT)
	btn.add_theme_color_override("font_pressed_color", COLOR_MUTED)


func style_feat_card(panel: PanelContainer, selected: bool, radius: int = 6, margin: int = 6) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_FEAT_SELECTED if selected else COLOR_ROW
	sb.border_color = COLOR_FEAT_BORDER_SELECTED if selected else COLOR_ROW_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	panel.add_theme_stylebox_override("panel", sb)


func style_row_panel(panel: PanelContainer, selected: bool, radius: int = 8, margin: int = 12) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = COLOR_ROW_SELECTED if selected else COLOR_ROW
	sb.border_color = COLOR_ROW_BORDER
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	panel.add_theme_stylebox_override("panel", sb)


## Фон экрана (тёмная тема).
func apply_screen_background(bg: ColorRect) -> void:
	bg.color = COLOR_BG


## Заголовок или основной текст экрана.
func apply_screen_title(lbl: Label) -> void:
	lbl.add_theme_color_override("font_color", COLOR_TEXT)


## Второстепенный текст (подзаголовок, счётчик, статус).
func apply_screen_label_muted(lbl: Label) -> void:
	lbl.add_theme_color_override("font_color", COLOR_MUTED)


## Подключает кнопку к переключению полноэкранного режима.
func setup_fullscreen_button(btn: Button) -> void:
	style_fullscreen_btn(btn)
	btn.pressed.connect(toggle_fullscreen)
	btn.tooltip_text = "Полный экран (F11)"


## Обрабатывает F11 для переключения полноэкранного режима. Возвращает true, если событие обработано.
func handle_fullscreen_key(event: InputEvent) -> bool:
	if event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		if k.pressed and not k.echo and k.keycode == KEY_F11:
			toggle_fullscreen()
			return true
	return false


func toggle_fullscreen() -> void:
	var mode: int = DisplayServer.window_get_mode()
	var is_full: bool = (
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)
	if is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
