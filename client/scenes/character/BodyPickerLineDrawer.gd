extends Control
## Рисует отрезки от кнопок зон к точкам на силуэте тела.
## Линии толстые; на конце — круг с точкой внутри.

var lines: Array = []  # [{ from: Vector2, to: Vector2 }, ...]

const LINE_WIDTH_HALF := 1.0
const CAP_RADIUS := 6.0
const DOT_RADIUS := 2.0


func _draw() -> void:
	var line_color := Color(0.58, 0.65, 0.72)
	var dot_color := Color(0.35, 0.4, 0.48)
	for line_data in lines:
		if line_data is Dictionary and line_data.has("from") and line_data.has("to"):
			var from_pt: Vector2 = line_data["from"]
			var to_pt: Vector2 = line_data["to"]
			var d: Vector2 = to_pt - from_pt
			var len: float = d.length()
			if len < 0.001:
				continue
			var perp := Vector2(-d.y, d.x) / len * LINE_WIDTH_HALF
			var quad: PackedVector2Array = [
				from_pt + perp,
				from_pt - perp,
				to_pt - perp,
				to_pt + perp,
			]
			draw_colored_polygon(quad, line_color)
			draw_circle(to_pt, CAP_RADIUS, line_color)
			draw_circle(to_pt, DOT_RADIUS, dot_color)
