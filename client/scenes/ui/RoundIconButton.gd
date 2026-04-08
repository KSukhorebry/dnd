extends Button
## Кнопка с фиксированным размером: контент (текст/иконка) не влияет на ширину и высоту.
## Размер задаётся только через custom_minimum_size (например, из AppTheme.style_round_icon_button).

@warning_ignore("native_method_override")
func get_combined_minimum_size() -> Vector2:
	return custom_minimum_size
