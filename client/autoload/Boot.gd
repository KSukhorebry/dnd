extends Node
## Автозагрузка: при старте выставляет размер главного окна по размеру экрана.
## Нужно для 4K и больших мониторов — иначе окно может оставаться viewport (1920×1080).

const _MAIN_WINDOW := 0

func _ready() -> void:
	var sz: Vector2i = DisplayServer.screen_get_size()
	if sz.x > 0 and sz.y > 0:
		DisplayServer.window_set_size(sz, _MAIN_WINDOW)
		_center_window(sz)


func _center_window(window_size: Vector2i) -> void:
	var screen_idx: int = DisplayServer.window_get_current_screen(_MAIN_WINDOW)
	var screen_rect: Rect2i = DisplayServer.screen_get_usable_rect(screen_idx)
	var x: int = screen_rect.position.x + int((screen_rect.size.x - window_size.x) / 2.0)
	var y: int = screen_rect.position.y + int((screen_rect.size.y - window_size.y) / 2.0)
	DisplayServer.window_set_position(Vector2i(maxi(0, x), maxi(0, y)), _MAIN_WINDOW)
