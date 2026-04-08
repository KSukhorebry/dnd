extends Control
## Рисует простой силуэт человека (голова, торс, конечности).
## Используется как запасной вариант, когда текстура не загружается.

const SILHOUETTE_COLOR := Color(0.25, 0.45, 0.75)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 0 or h <= 0:
		return
	# Упрощённые пропорции: голова, торс, руки, ноги
	var head_radius: float = minf(w, h) * 0.12
	var head_center := Vector2(w * 0.5, head_radius + 4)
	draw_circle(head_center, head_radius, SILHOUETTE_COLOR)
	var torso_top := head_center.y + head_radius - 2
	var torso_h := h * 0.35
	var torso_w := w * 0.35
	var torso_rect := Rect2(
		Vector2(w * 0.5 - torso_w / 2, torso_top),
		Vector2(torso_w, torso_h)
	)
	draw_rect(torso_rect, SILHOUETTE_COLOR)
	# Руки (два прямоугольника по бокам)
	var arm_w := w * 0.14
	var arm_h := h * 0.22
	draw_rect(Rect2(w * 0.12, torso_top + 8, arm_w, arm_h), SILHOUETTE_COLOR)
	draw_rect(Rect2(w - w * 0.12 - arm_w, torso_top + 8, arm_w, arm_h), SILHOUETTE_COLOR)
	# Ноги
	var leg_w := w * 0.18
	var leg_h := h * 0.38
	var legs_top := torso_top + torso_h - 4
	draw_rect(Rect2(w * 0.5 - leg_w - 4, legs_top, leg_w, leg_h), SILHOUETTE_COLOR)
	draw_rect(Rect2(w * 0.5 + 4, legs_top, leg_w, leg_h), SILHOUETTE_COLOR)
