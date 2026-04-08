extends CanvasLayer
## Оверлей загрузки: блокирует UI, показывает текст «Загрузка…». Вызовите dismiss() для скрытия.

func _ready() -> void:
	layer = 50
	var overlay := ColorRect.new()
	overlay.color = Color(0.05, 0.05, 0.07, 0.95)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var lbl := Label.new()
	lbl.text = "Загрузка…"
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", AppTheme.COLOR_TEXT)
	center.add_child(lbl)


func dismiss() -> void:
	queue_free()
