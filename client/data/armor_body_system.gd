extends RefCounted
class_name ArmorBodySystem
## Логика слоёв брони/одежды на 64 частях тела и штрафы за перегруз (overencumbered).
## Зависит от BodyAnatomy64: конфиг анатомии передаётся из расы (get_anatomy_from_race).

static var _body_anatomy_script: GDScript = null

static func _body_anatomy() -> GDScript:
	if _body_anatomy_script == null:
		_body_anatomy_script = load("res://data/body_anatomy_64.gd") as GDScript
	return _body_anatomy_script


## Состояние одной части тела: текущие слои и лимит. Overencumbered = current_layers > max_free_layers → штраф.
class BodyPartState:
	var part_id: String = ""
	var current_layers: int = 0
	var max_free_layers: int = 5

	func _init(p_part_id: String = "", p_current: int = 0, p_max_free: int = 5) -> void:
		part_id = p_part_id
		current_layers = p_current
		max_free_layers = p_max_free

	func is_overencumbered() -> bool:
		return current_layers > max_free_layers

	func get_overencumbered_by() -> int:
		return maxi(0, current_layers - max_free_layers)


## Предмет брони/одежды: покрывает список частей, занимает layer_thickness слоёв на каждой, даёт armor_coefficient защиты.
class ArmorItem:
	var name: String = ""
	var layer_thickness: int = 1
	var armor_coefficient: float = 0.0
	var target_part_ids: Array = []  # ["5_3", "5_5", "5_7"]

	func _init(p_name: String = "", p_layer_thickness: int = 1, p_armor_coefficient: float = 0.0, p_target_part_ids: Array = []) -> void:
		name = p_name
		layer_thickness = p_layer_thickness
		armor_coefficient = p_armor_coefficient
		target_part_ids = p_target_part_ids


## Тело персонажа: 64 части (по конфигу анатомии расы), экипировка, расчёт штрафов.
class CharacterBody:
	var _parts: Dictionary = {}  # part_id -> BodyPartState
	var equipped_items: Array = []  # ArmorItem
	var _anatomy: Dictionary = {}

	func _init(anatomy: Dictionary) -> void:
		_anatomy = anatomy
		var body_script: GDScript = ArmorBodySystem._body_anatomy()
		var part_ids: Array = anatomy.get("part_ids", body_script.get_all_part_ids())
		var max_layers: Dictionary = anatomy.get("max_free_layers", {})
		for pid in part_ids:
			var max_free: int = max_layers.get(pid, body_script.DEFAULT_MAX_FREE_LAYERS)
			_parts[pid] = BodyPartState.new(pid, 0, max_free)

	func get_part_state(part_id: String) -> BodyPartState:
		return _parts.get(part_id, null)

	## Возвращает отображаемое имя части тела (из конфига анатомии расы).
	func get_part_display_name(part_id: String) -> String:
		var names: Variant = _anatomy.get("part_names", {})
		if names is Dictionary:
			return (names as Dictionary).get(part_id, part_id)
		return part_id

	func equip_item(item: ArmorItem) -> void:
		for pid in item.target_part_ids:
			var state: BodyPartState = _parts.get(pid, null)
			if state != null:
				state.current_layers += item.layer_thickness
		if item not in equipped_items:
			equipped_items.append(item)

	func unequip_item(item: ArmorItem) -> void:
		for pid in item.target_part_ids:
			var state: BodyPartState = _parts.get(pid, null)
			if state != null:
				state.current_layers = maxi(0, state.current_layers - item.layer_thickness)
		var idx: int = equipped_items.find(item)
		if idx >= 0:
			equipped_items.remove_at(idx)

	## Суммарный штраф за перегруз: сумма (overencumbered_by) по всем частям. Формулу можно заменить на взвешенную.
	func calculate_penalties() -> float:
		var total: float = 0.0
		for state in _parts.values():
			var s: BodyPartState = state as BodyPartState
			if s.is_overencumbered():
				total += float(s.get_overencumbered_by())
		return total


## --- Пример: Long Leather Gloves (левая рука) и проверка лимита ---

static func make_long_leather_gloves_left() -> ArmorItem:
	return ArmorItem.new(
		"Long Leather Gloves (left)",
		2,
		1.0,
		["5_3", "5_5", "5_7"]
	)


static func make_long_leather_gloves_right() -> ArmorItem:
	return ArmorItem.new(
		"Long Leather Gloves (right)",
		2,
		1.0,
		["5_2", "5_4", "5_6", "5_8"]
	)


## Демо: экипировка перчаток, проверка слоёв и штрафа. Можно вызвать из теста или сцены.
static func run_example() -> void:
	var anatomy: Dictionary = ArmorBodySystem._body_anatomy().get_human_default_anatomy()
	var body: CharacterBody = CharacterBody.new(anatomy)
	var gloves: ArmorItem = make_long_leather_gloves_left()
	body.equip_item(gloves)
	# Проверка: части 5_3, 5_5, 5_7 имеют current_layers == 2, остальные 0
	var s3: BodyPartState = body.get_part_state("5_3")
	var s5: BodyPartState = body.get_part_state("5_5")
	var s7: BodyPartState = body.get_part_state("5_7")
	var s1: BodyPartState = body.get_part_state("5_1")
	assert(s3 != null and s3.current_layers == 2, "5_3 layers == 2")
	assert(s5 != null and s5.current_layers == 2, "5_5 layers == 2")
	assert(s7 != null and s7.current_layers == 2, "5_7 layers == 2")
	assert(s1 != null and s1.current_layers == 0, "5_1 layers == 0")
	var penalty: float = body.calculate_penalties()
	assert(penalty == 0.0, "No penalty when within limit (2 <= 5)")
	# Снимаем
	body.unequip_item(gloves)
	assert(body.get_part_state("5_3").current_layers == 0, "After unequip 5_3 == 0")
	print("ArmorBodySystem run_example OK")
