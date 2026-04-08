extends Control
## Иконка подсказки формулы навыка: круг с «?» в _draw(), не искажается при растягивании строки.

const DIAMETER := 14

func _init() -> void:
	custom_minimum_size = Vector2(DIAMETER, DIAMETER)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
	var r := minf(size.x, size.y) * 0.5 - 0.5
	var center := size * 0.5
	# Заливка круга
	draw_circle(center, r - 0.5, Color(0.75, 0.75, 0.78, 1.0))
	# Обводка
	draw_arc(center, r, 0, TAU, 32, Color(0.55, 0.55, 0.58, 1.0), 1.0)
	# «?» по центру (pos = baseline, bottom-left)
	var font := ThemeDB.fallback_font
	var font_size := 11
	var q_size := font.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var ascent := font.get_ascent(font_size)
	var descent := font.get_descent(font_size)
	var pos := Vector2(center.x - q_size.x * 0.5, center.y + (ascent - descent) * 0.5)
	draw_string(font, pos, "?", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.2, 0.2, 0.2, 1.0))
