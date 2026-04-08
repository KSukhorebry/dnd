class_name BaseScreen
extends Control
## Базовый класс экранов: обработка F11 для переключения полноэкранного режима.

func _input(event: InputEvent) -> void:
	if AppTheme.handle_fullscreen_key(event):
		get_viewport().set_input_as_handled()
