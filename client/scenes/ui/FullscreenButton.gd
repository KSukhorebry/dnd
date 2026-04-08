extends Button
## Кнопка переключения полноэкранного режима. F11 обрабатывается в BaseScreen._input.

func _ready() -> void:
	AppTheme.setup_fullscreen_button(self)
