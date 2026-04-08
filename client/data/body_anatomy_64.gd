extends RefCounted
class_name BodyAnatomy64
## Анатомия тела 8×8 (64 части) для системы брони/экипировки.
## Источник истины — модель Race (body_anatomy с API). Здесь — дефолт человека и парсинг.

const ZONE_COUNT := 8
const PARTS_PER_ZONE := 8

## Имена зон для UI (id 1..8 -> name_ru)
const ZONE_NAMES: Dictionary = {
	1: "Голова и шея",
	2: "Верхняя часть корпуса",
	3: "Плечи / Верх рук",
	4: "Живот и поясница",
	5: "Предплечья и кисти",
	6: "Таз и пах",
	7: "Бедра / Верх ног",
	8: "Голени и стопы",
}

## Цвета зон для Body Picker (color_id из расы или темы)
const ZONE_COLOR_IDS: Dictionary = {
	1: "brown",
	2: "pink",
	3: "yellow",
	4: "beige",
	5: "gray",
	6: "orange",
	7: "green",
	8: "blue",
}

## Дефолтные названия частей человека (part_id -> name_ru). Fallback, если раса не присылает body_anatomy.
const HUMAN_PART_NAMES: Dictionary = {
	"1_1": "Макушка (верхняя часть черепа)",
	"1_2": "Левая часть лба (справа на картинке)",
	"1_3": "Правая часть лба (слева на картинке)",
	"1_4": "Центр лица (нос и область переносицы)",
	"1_5": "Левая щека/скула (справа на картинке)",
	"1_6": "Правая щека/скула (слева на картинке)",
	"1_7": "Подбородок и рот",
	"1_8": "Шея (передняя поверхность горла)",
	"2_1": "Левое плечо (верх трапеции)",
	"2_2": "Яремная вырезка (низ горла, с 2_3)",
	"2_3": "Горло (центральная впадина шеи)",
	"2_4": "Правое плечо (верх трапеции)",
	"2_5": "Левая грудь (внешняя часть, ближе к подмышке)",
	"2_6": "Центр груди слева (область сердца / левая часть грудины)",
	"2_7": "Центр груди справа (правая часть грудины)",
	"2_8": "Правая грудь (внешняя часть)",
	"3_1": "Плечевой сустав, дельта (левая)",
	"3_2": "Плечевой сустав, дельта (правая)",
	"3_3": "Верх бицепса (левая)",
	"3_4": "Верх бицепса (правая)",
	"3_5": "Низ бицепса, ближе к локтю (левая)",
	"3_6": "Низ бицепса (правая)",
	"3_7": "Локтевой сгиб (левая)",
	"3_8": "Локтевой сгиб (правая)",
	"4_1": "Левое подреберье",
	"4_2": "Солнечное сплетение",
	"4_3": "Правое подреберье",
	"4_4": "Правый бок (талия)",
	"4_5": "Левый бок (талия)",
	"4_6": "Пупок",
	"4_7": "Низ живота справа (ближе к центру)",
	"4_8": "Правый бок, низ (переход к бедру)",
	"5_1": "Верх предплечья у локтя (левая)",
	"5_2": "Верх предплечья (правая)",
	"5_3": "Середина предплечья (левая)",
	"5_4": "Середина предплечья (правая)",
	"5_5": "Запястье (левая)",
	"5_6": "Запястье (правая)",
	"5_7": "Кисть руки, ладонь/пальцы (левая)",
	"5_8": "Кисть руки, ладонь/пальцы (правая)",
	"6_1": "Левый бок талии",
	"6_2": "Центр поясницы/пресса (ниже пупка)",
	"6_3": "Правая часть поясницы",
	"6_4": "Правый бок талии",
	"6_5": "Левое бедро/пах (сгиб ноги)",
	"6_6": "Правое бедро/пах (сгиб ноги)",
	"6_7": "Лобковая кость (центр)",
	"6_8": "Внутренняя часть паха справа",
	"7_1": "Верх бедра у таза (левая)",
	"7_2": "Верх бедра (правая)",
	"7_3": "Середина бедра (левая)",
	"7_4": "Середина бедра (правая)",
	"7_5": "Низ бедра, над коленом (левая)",
	"7_6": "Низ бедра (правая)",
	"7_7": "Коленная чашечка / под коленом (левая)",
	"7_8": "Коленная чашечка (правая)",
	"8_1": "Верх голени под коленом (левая)",
	"8_2": "Верх голени (правая)",
	"8_3": "Середина икры/голени (левая)",
	"8_4": "Середина икры/голени (правая)",
	"8_5": "Лодыжка/щиколотка (левая)",
	"8_6": "Лодыжка/щиколотка (правая)",
	"8_7": "Стопа (левая)",
	"8_8": "Стопа (правая)",
}

## Дефолтные лимиты слоёв человека. Локти (3_7, 3_8) и колени (7_7, 7_8) = 3, остальные = 5.
const HUMAN_MAX_FREE_LAYERS: Dictionary = {
	"3_7": 3,
	"3_8": 3,
	"7_7": 3,
	"7_8": 3,
}

const DEFAULT_MAX_FREE_LAYERS := 5


## Возвращает массив всех 64 part_id в порядке зон и частей.
static func get_all_part_ids() -> Array:
	var ids: Array = []
	for zone in range(1, ZONE_COUNT + 1):
		for part in range(1, PARTS_PER_ZONE + 1):
			ids.append("%d_%d" % [zone, part])
	return ids


## Собирает конфиг анатомии из данных расы с API. Если у расы нет body_anatomy — подставляет дефолт человека.
## Возвращает: { part_ids: Array, max_free_layers: Dictionary, part_names: Dictionary }
static func get_anatomy_from_race(race_dict: Dictionary) -> Dictionary:
	var body: Variant = race_dict.get("body_anatomy", null)
	if not (body is Dictionary):
		return get_human_default_anatomy()
	var parts_data: Dictionary = (body as Dictionary).get("parts", {})
	if parts_data.is_empty():
		return get_human_default_anatomy()
	var part_ids: Array = get_all_part_ids()
	var max_free_layers: Dictionary = {}
	var part_names: Dictionary = {}
	for pid in part_ids:
		var p: Variant = parts_data.get(pid, null)
		if p is Dictionary:
			var d: Dictionary = p as Dictionary
			part_names[pid] = d.get("name_ru", pid)
			max_free_layers[pid] = int(d.get("max_free_layers", DEFAULT_MAX_FREE_LAYERS))
		else:
			part_names[pid] = HUMAN_PART_NAMES.get(pid, pid)
			max_free_layers[pid] = HUMAN_MAX_FREE_LAYERS.get(pid, DEFAULT_MAX_FREE_LAYERS)
	return {
		"part_ids": part_ids,
		"max_free_layers": max_free_layers,
		"part_names": part_names,
	}
}


## Дефолтная анатомия человека (fallback при отсутствии body_anatomy с API).
static func get_human_default_anatomy() -> Dictionary:
	return _build_human_default_anatomy()


static func _build_human_default_anatomy() -> Dictionary:
	var part_ids: Array = get_all_part_ids()
	var max_free_layers: Dictionary = {}
	for pid in part_ids:
		max_free_layers[pid] = HUMAN_MAX_FREE_LAYERS.get(pid, DEFAULT_MAX_FREE_LAYERS)
	return {
		"part_ids": part_ids,
		"max_free_layers": max_free_layers,
		"part_names": HUMAN_PART_NAMES.duplicate(),
	}


## Возвращает max_free_layers для части по конфигу анатомии (из расы или дефолта).
static func get_max_free_layers(part_id: String, anatomy: Dictionary) -> int:
	var max_dict: Variant = anatomy.get("max_free_layers", {})
	if max_dict is Dictionary:
		var val: Variant = (max_dict as Dictionary).get(part_id, null)
		if val is int:
			return val as int
	return HUMAN_MAX_FREE_LAYERS.get(part_id, DEFAULT_MAX_FREE_LAYERS)
