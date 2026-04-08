extends RefCounted
## Данные зон тела и слотов экипировки «Кукла персонажа» (13 зон по документу).
## Используется окном инвентаря для Body Picker и Detail Inspector.

enum SlotType {
	BONE,
	ORGAN,
	SKIN,
	CLOTHING,
}

class EquipmentSlot:
	var id: String = ""
	var label: String = ""
	var slot_type: int = SlotType.ORGAN
	var layer: int = 0
	var parent_id: String = ""

	func _init(p_id: String = "", p_label: String = "", p_slot_type: int = SlotType.ORGAN, p_layer: int = 0, p_parent_id: String = "") -> void:
		id = p_id
		label = p_label
		slot_type = p_slot_type
		layer = p_layer
		parent_id = p_parent_id


class BodyZone:
	var id: String = ""
	var label: String = ""
	var slots: Array = []  # EquipmentSlot

	func _init(p_id: String = "", p_label: String = "", p_slots: Array = []) -> void:
		id = p_id
		label = p_label
		slots = p_slots


const ZONE_IDS: Array = [
	"head", "neck", "shoulders", "chest", "abs", "back", "forearms", "hands",
	"groin", "thighs", "knees", "calves", "feet",
]

const ZONE_LABELS: Dictionary = {
	"head": "Голова",
	"neck": "Шея",
	"shoulders": "Плечи",
	"chest": "Грудь",
	"abs": "Пресс и поясница",
	"back": "Спина",
	"forearms": "Предплечья",
	"hands": "Кисти и пальцы",
	"groin": "Пах и таз",
	"thighs": "Бёдра",
	"knees": "Колени",
	"calves": "Голень",
	"feet": "Ступни и обувь",
}

var _zones_cache: Array = []  # Array[BodyZone]


## Возвращает все 13 зон со слотом (один раз собирает, дальше из кэша).
func get_all_zones() -> Array:
	if _zones_cache.size() > 0:
		return _zones_cache
	_zones_cache = [
		_make_zone_head(),
		_make_zone_neck(),
		_make_zone_shoulders(),
		_make_zone_chest(),
		_make_zone_abs(),
		_make_zone_back(),
		_make_zone_forearms(),
		_make_zone_hands(),
		_make_zone_groin(),
		_make_zone_thighs(),
		_make_zone_knees(),
		_make_zone_calves(),
		_make_zone_feet(),
	]
	return _zones_cache


## Группы для вкладок: internal = BONE+ORGAN, external = SKIN, armor = CLOTHING.
func get_slots_grouped(zone_id: String) -> Dictionary:
	var zones: Array = get_all_zones()
	for z in zones:
		if (z as BodyZone).id == zone_id:
			return _group_slots((z as BodyZone).slots)
	return {"internal": [], "external": [], "armor": []}


func _group_slots(slots: Array) -> Dictionary:
	var internal: Array = []
	var external: Array = []
	var armor: Array = []
	for s in slots:
		var slot: EquipmentSlot = s as EquipmentSlot
		if slot.slot_type == SlotType.BONE or slot.slot_type == SlotType.ORGAN:
			internal.append(slot)
		elif slot.slot_type == SlotType.SKIN:
			external.append(slot)
		else:
			armor.append(slot)
	return {"internal": internal, "external": external, "armor": armor}


## Категория API для типа слота (для маппинга предметов на слоты).
func category_for_slot_type(slot_type: int) -> String:
	match slot_type:
		SlotType.CLOTHING:
			return "armor"
		SlotType.BONE, SlotType.ORGAN:
			return "gear"
		SlotType.SKIN:
			return "other"
	return "other"


func _slot(id: String, label: String, st: int, layer: int = 0, parent_id: String = "") -> EquipmentSlot:
	return EquipmentSlot.new(id, label, st, layer, parent_id)


func _make_zone_head() -> BodyZone:
	var slots: Array = []
	# Внутреннее: мозг, череп, пазуха, глаза, рот, гортань, уши, нос
	slots.append(_slot("head_brain", "Мозг (нейрочип / имплант памяти)", SlotType.ORGAN))
	slots.append(_slot("head_skull", "Черепная коробка (бронепластина)", SlotType.BONE))
	slots.append(_slot("head_sinus", "Лобная пазуха (имплант / сенсор)", SlotType.ORGAN))
	slots.append(_slot("head_eye_l_cornea", "Левый глаз: Роговица (линза)", SlotType.ORGAN))
	slots.append(_slot("head_eye_l_ball", "Левый глаз: Глазное яблоко", SlotType.ORGAN))
	slots.append(_slot("head_eye_r_cornea", "Правый глаз: Роговица (линза)", SlotType.ORGAN))
	slots.append(_slot("head_eye_r_ball", "Правый глаз: Глазное яблоко", SlotType.ORGAN))
	for i in range(1, 17):
		slots.append(_slot("head_teeth_upper_%d" % i, "Зуб верхней челюсти %d" % i, SlotType.ORGAN, 0, "head_mouth"))
	for i in range(1, 17):
		slots.append(_slot("head_teeth_lower_%d" % i, "Зуб нижней челюсти %d" % i, SlotType.ORGAN, 0, "head_mouth"))
	slots.append(_slot("head_tongue_surface", "Язык: Поверхность (тату / сенсор)", SlotType.ORGAN))
	slots.append(_slot("head_tongue_tip", "Язык: Кончик (лезвие / пирсинг)", SlotType.ORGAN))
	slots.append(_slot("head_tongue_under", "Под языком (таблетка / микрочип)", SlotType.ORGAN))
	slots.append(_slot("head_larynx", "Гортань (модулятор голоса)", SlotType.ORGAN))
	slots.append(_slot("head_ear_l_lobe_1", "Левое ухо: Мочка 1 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_l_lobe_2", "Левое ухо: Мочка 2 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_l_lobe_3", "Левое ухо: Мочка 3 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_l_cartilage", "Левое ухо: Хрящ (пирсинг)", SlotType.ORGAN))
	slots.append(_slot("head_ear_l_canal", "Левое ухо: Слуховой проход (наушник)", SlotType.ORGAN))
	slots.append(_slot("head_ear_r_lobe_1", "Правое ухо: Мочка 1 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_r_lobe_2", "Правое ухо: Мочка 2 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_r_lobe_3", "Правое ухо: Мочка 3 (серьга)", SlotType.ORGAN))
	slots.append(_slot("head_ear_r_cartilage", "Правое ухо: Хрящ (пирсинг)", SlotType.ORGAN))
	slots.append(_slot("head_ear_r_canal", "Правое ухо: Слуховой проход (гарнитура)", SlotType.ORGAN))
	slots.append(_slot("head_nose_l", "Нос: Левая ноздря (фильтр)", SlotType.ORGAN))
	slots.append(_slot("head_nose_r", "Нос: Правая ноздря (фильтр)", SlotType.ORGAN))
	slots.append(_slot("head_nose_septum", "Нос: Перегородка (кольцо)", SlotType.ORGAN))
	# Внешнее
	slots.append(_slot("head_skin_face", "Кожа лица (татуировка / шрамы)", SlotType.SKIN))
	# Броня (слои 1–6 + на лбу)
	slots.append(_slot("head_layer_1", "Слой 1: Подшлемник / Бандана", SlotType.CLOTHING, 1))
	slots.append(_slot("head_layer_2", "Слой 2: Маска / Намордник", SlotType.CLOTHING, 2))
	slots.append(_slot("head_layer_3", "Слой 3: Очки / Визор", SlotType.CLOTHING, 3))
	slots.append(_slot("head_layer_4", "Слой 4: Респиратор / Противогаз", SlotType.CLOTHING, 4))
	slots.append(_slot("head_layer_5", "Слой 5: Шлем / Каска", SlotType.CLOTHING, 5))
	slots.append(_slot("head_layer_6", "Слой 6: Чехол на шлем", SlotType.CLOTHING, 6))
	slots.append(_slot("head_forehead", "На лбу: ПНВ / Фонарь", SlotType.CLOTHING, 0))
	return BodyZone.new("head", "Голова", slots)


func _make_zone_neck() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("neck_vertebrae", "Позвонки (шейный отдел)", SlotType.BONE))
	slots.append(_slot("neck_trachea", "Трахея (бронирование)", SlotType.ORGAN))
	slots.append(_slot("neck_arteries", "Артерии (защита от удушения)", SlotType.ORGAN))
	slots.append(_slot("neck_skin", "Кожа (тату / жабры)", SlotType.SKIN))
	slots.append(_slot("neck_jewelry", "Цепочка / Чокер", SlotType.SKIN))
	slots.append(_slot("neck_cloth", "Воротник / Шейный платок", SlotType.CLOTHING, 1))
	slots.append(_slot("neck_scarf", "Шарф", SlotType.CLOTHING, 2))
	slots.append(_slot("neck_armor", "Горжет (ошейник)", SlotType.CLOTHING, 3))
	slots.append(_slot("neck_back_cloak", "Крепление плаща (фибула)", SlotType.CLOTHING, 0))
	return BodyZone.new("neck", "Шея", slots)


func _make_zone_shoulders() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("shoulders_joint_l", "Левое плечо: Сустав (сервомотор)", SlotType.BONE))
	slots.append(_slot("shoulders_joint_r", "Правое плечо: Сустав (сервомотор)", SlotType.BONE))
	slots.append(_slot("shoulders_skin_l", "Левое плечо: Тату", SlotType.SKIN))
	slots.append(_slot("shoulders_skin_r", "Правое плечо: Тату", SlotType.SKIN))
	slots.append(_slot("shoulders_cloth_1_l", "Левое: Рукав белья", SlotType.CLOTHING, 1))
	slots.append(_slot("shoulders_cloth_1_r", "Правое: Рукав белья", SlotType.CLOTHING, 1))
	slots.append(_slot("shoulders_cloth_2_l", "Левое: Рукав кителя", SlotType.CLOTHING, 2))
	slots.append(_slot("shoulders_cloth_2_r", "Правое: Рукав кителя", SlotType.CLOTHING, 2))
	slots.append(_slot("shoulders_armor_low_l", "Левое: Поддоспешная стеганка", SlotType.CLOTHING, 3))
	slots.append(_slot("shoulders_armor_low_r", "Правое: Поддоспешная стеганка", SlotType.CLOTHING, 3))
	slots.append(_slot("shoulders_armor_top_l", "Левое: Наплечник", SlotType.CLOTHING, 4))
	slots.append(_slot("shoulders_armor_top_r", "Правое: Наплечник", SlotType.CLOTHING, 4))
	slots.append(_slot("shoulders_over_l", "Левое: Накидка / Эполет", SlotType.CLOTHING, 5))
	slots.append(_slot("shoulders_over_r", "Правое: Накидка / Эполет", SlotType.CLOTHING, 5))
	slots.append(_slot("shoulders_patch_l", "Левое: Шеврон / Патч", SlotType.CLOTHING, 6))
	slots.append(_slot("shoulders_patch_r", "Правое: Шеврон / Патч", SlotType.CLOTHING, 6))
	return BodyZone.new("shoulders", "Плечи", slots)


func _make_zone_chest() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("chest_heart", "Сердце (имплант / артефакт)", SlotType.ORGAN))
	slots.append(_slot("chest_lungs_l", "Левое лёгкое", SlotType.ORGAN))
	slots.append(_slot("chest_lungs_r", "Правое лёгкое", SlotType.ORGAN))
	slots.append(_slot("chest_ribs", "Рёбра (металлокаркас)", SlotType.BONE))
	slots.append(_slot("chest_skin", "Кожа груди (тату)", SlotType.SKIN))
	slots.append(_slot("chest_nipples", "Соски (пирсинг Л/П)", SlotType.SKIN))
	slots.append(_slot("chest_underwear", "Майка / Термобелье", SlotType.CLOTHING, 1))
	slots.append(_slot("chest_shirt", "Рубашка / Китель", SlotType.CLOTHING, 2))
	slots.append(_slot("chest_armor_hidden", "Скрытая броня (под одеждой)", SlotType.CLOTHING, 3))
	slots.append(_slot("chest_armor_plate", "Кираса / Плитник", SlotType.CLOTHING, 4))
	slots.append(_slot("chest_plate_slot", "Слот плиты (грудь)", SlotType.CLOTHING, 5))
	slots.append(_slot("chest_vest", "Разгрузка", SlotType.CLOTHING, 6))
	slots.append(_slot("chest_medallion", "Медальон", SlotType.CLOTHING, 0))
	return BodyZone.new("chest", "Грудь", slots)


func _make_zone_abs() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("abs_stomach", "Желудок (био-реактор)", SlotType.ORGAN))
	slots.append(_slot("abs_intestine", "Кишечник (слот контрабанды)", SlotType.ORGAN))
	slots.append(_slot("abs_spine", "Позвоночник (поясница, экзо-каркас)", SlotType.BONE))
	slots.append(_slot("abs_skin", "Кожа живота (тату / пирсинг пупка)", SlotType.SKIN))
	slots.append(_slot("abs_armor", "Брючная пластина / Корсет", SlotType.CLOTHING, 1))
	slots.append(_slot("abs_belt_cloth", "Пояс (ремень для штанов)", SlotType.CLOTHING, 2))
	slots.append(_slot("abs_belt_buckle", "Пряжка ремня (нож / фляга)", SlotType.CLOTHING, 3))
	slots.append(_slot("abs_belt_war", "Разгрузочный пояс", SlotType.CLOTHING, 4))
	slots.append(_slot("abs_belt_loop", "Петля для топора/меча", SlotType.CLOTHING, 5))
	slots.append(_slot("abs_belt_pouch_back", "Подсумок (сзади)", SlotType.CLOTHING, 6))
	slots.append(_slot("abs_belt_pouch_l", "Подсумок (слева)", SlotType.CLOTHING, 0))
	slots.append(_slot("abs_belt_pouch_r", "Подсумок (справа)", SlotType.CLOTHING, 0))
	return BodyZone.new("abs", "Пресс и поясница", slots)


func _make_zone_back() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("back_scapulae", "Лопатки (крылья / кибер-клинки)", SlotType.BONE))
	slots.append(_slot("back_spine", "Позвоночник (порт Матрица/Связь)", SlotType.ORGAN))
	slots.append(_slot("back_skin", "Кожа спины (тату)", SlotType.SKIN))
	slots.append(_slot("back_cloak", "Мантия / Плащ", SlotType.CLOTHING, 1))
	slots.append(_slot("back_pack", "Рюкзак", SlotType.CLOTHING, 2))
	slots.append(_slot("back_weapon", "Ремень для винтовки/меча", SlotType.CLOTHING, 3))
	return BodyZone.new("back", "Спина", slots)


func _make_zone_forearms() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("forearm_bone_l", "Левое: Лучевая кость (скрытый клинок)", SlotType.BONE))
	slots.append(_slot("forearm_bone_r", "Правое: Лучевая кость", SlotType.BONE))
	slots.append(_slot("forearm_vein_l", "Левое: Катетер (стимуляторы)", SlotType.ORGAN))
	slots.append(_slot("forearm_vein_r", "Правое: Катетер", SlotType.ORGAN))
	slots.append(_slot("forearm_skin_l", "Левое: Тату", SlotType.SKIN))
	slots.append(_slot("forearm_skin_r", "Правое: Тату", SlotType.SKIN))
	slots.append(_slot("forearm_wrist_l", "Левое запястье: Часы / Браслет", SlotType.CLOTHING, 1))
	slots.append(_slot("forearm_wrist_r", "Правое запястье: Часы / Браслет", SlotType.CLOTHING, 1))
	slots.append(_slot("forearm_cuff_l", "Левое: Манжета", SlotType.CLOTHING, 2))
	slots.append(_slot("forearm_cuff_r", "Правое: Манжета", SlotType.CLOTHING, 2))
	slots.append(_slot("forearm_armor_l", "Левое: Наруч (брейсер)", SlotType.CLOTHING, 3))
	slots.append(_slot("forearm_armor_r", "Правое: Наруч", SlotType.CLOTHING, 3))
	slots.append(_slot("forearm_over_l", "Левое: Повязка Свой-Чужой", SlotType.CLOTHING, 4))
	slots.append(_slot("forearm_over_r", "Правое: Повязка", SlotType.CLOTHING, 4))
	return BodyZone.new("forearms", "Предплечья", slots)


func _make_zone_hands() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("hand_back_implant_l", "Левая: Тыльная сторона (имплант)", SlotType.ORGAN))
	slots.append(_slot("hand_back_implant_r", "Правая: Тыльная сторона (имплант)", SlotType.ORGAN))
	slots.append(_slot("hand_back_skin_l", "Левая: Тыльная сторона (тату)", SlotType.SKIN))
	slots.append(_slot("hand_back_skin_r", "Правая: Тыльная сторона (тату)", SlotType.SKIN))
	slots.append(_slot("hand_palm_l", "Левая ладонь (шрамирование / глаз)", SlotType.SKIN))
	slots.append(_slot("hand_palm_r", "Правая ладонь", SlotType.SKIN))
	var finger_slot_labels: Array = ["Ноготь", "Под ногтем", "Кольцо 1", "Кольцо 2", "Напальчник"]
	var finger_ids: Array = ["thumb", "index", "middle", "ring", "pinky"]
	var finger_labels: Array = ["Большой", "Указательный", "Средний", "Безымянный", "Мизинец"]
	for fi in range(5):
		for si in range(5):
			slots.append(_slot("hand_%s_%d" % [finger_ids[fi], si], "%s палец: %s" % [finger_labels[fi], finger_slot_labels[si]], SlotType.SKIN))
	slots.append(_slot("hand_glove_1_l", "Левая: Слой 1 (мед. перчатка)", SlotType.CLOTHING, 1))
	slots.append(_slot("hand_glove_1_r", "Правая: Слой 1", SlotType.CLOTHING, 1))
	slots.append(_slot("hand_glove_2_l", "Левая: Слой 2 (ткань)", SlotType.CLOTHING, 2))
	slots.append(_slot("hand_glove_2_r", "Правая: Слой 2", SlotType.CLOTHING, 2))
	slots.append(_slot("hand_glove_3_l", "Левая: Слой 3 (броне-перчатка)", SlotType.CLOTHING, 3))
	slots.append(_slot("hand_glove_3_r", "Правая: Слой 3", SlotType.CLOTHING, 3))
	slots.append(_slot("hand_glove_4_l", "Левая: Слой 4 (кастет)", SlotType.CLOTHING, 4))
	slots.append(_slot("hand_glove_4_r", "Правая: Слой 4", SlotType.CLOTHING, 4))
	slots.append(_slot("hand_glove_5_l", "Левая: Варежка", SlotType.CLOTHING, 5))
	slots.append(_slot("hand_glove_5_r", "Правая: Варежка", SlotType.CLOTHING, 5))
	return BodyZone.new("hands", "Кисти и пальцы", slots)


func _make_zone_groin() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("groin_joint_l", "Тазобедренный сустав (лево)", SlotType.BONE))
	slots.append(_slot("groin_joint_r", "Тазобедренный сустав (право)", SlotType.BONE))
	slots.append(_slot("groin_organs", "Органы (защита / стерилизация)", SlotType.ORGAN))
	slots.append(_slot("groin_underwear", "Трусы", SlotType.CLOTHING, 1))
	slots.append(_slot("groin_cup", "Ракушка (вставка)", SlotType.CLOTHING, 2))
	slots.append(_slot("groin_pants", "Верхняя часть штанов", SlotType.CLOTHING, 3))
	slots.append(_slot("groin_armor", "Гульфик / Бронефартук", SlotType.CLOTHING, 4))
	slots.append(_slot("groin_tail", "Слот для хвоста", SlotType.CLOTHING, 5))
	return BodyZone.new("groin", "Пах и таз", slots)


func _make_zone_thighs() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("thigh_bone_l", "Левое бедро: Кость (тайник)", SlotType.BONE))
	slots.append(_slot("thigh_bone_r", "Правое бедро: Кость", SlotType.BONE))
	slots.append(_slot("thigh_skin_l", "Левое: Тату", SlotType.SKIN))
	slots.append(_slot("thigh_skin_r", "Правое: Тату", SlotType.SKIN))
	slots.append(_slot("thigh_under_l", "Левое: Кальсоны", SlotType.CLOTHING, 1))
	slots.append(_slot("thigh_under_r", "Правое: Кальсоны", SlotType.CLOTHING, 1))
	slots.append(_slot("thigh_pants_l", "Левое: Штанина", SlotType.CLOTHING, 2))
	slots.append(_slot("thigh_pants_r", "Правое: Штанина", SlotType.CLOTHING, 2))
	slots.append(_slot("thigh_pocket_l", "Карман левый", SlotType.CLOTHING, 3))
	slots.append(_slot("thigh_pocket_r", "Карман правый", SlotType.CLOTHING, 3))
	slots.append(_slot("thigh_garter_l", "Подвязка (лево)", SlotType.CLOTHING, 4))
	slots.append(_slot("thigh_garter_r", "Подвязка (право)", SlotType.CLOTHING, 4))
	slots.append(_slot("thigh_armor_l", "Левое: Набедренник", SlotType.CLOTHING, 5))
	slots.append(_slot("thigh_armor_r", "Правое: Набедренник", SlotType.CLOTHING, 5))
	slots.append(_slot("thigh_molle_l", "Левое: MOLLE-платформа", SlotType.CLOTHING, 6))
	slots.append(_slot("thigh_molle_r", "Правое: MOLLE-платформа", SlotType.CLOTHING, 6))
	slots.append(_slot("thigh_platform_slot_l", "Левое: Слот платформы", SlotType.CLOTHING, 0))
	slots.append(_slot("thigh_platform_slot_r", "Правое: Слот платформы", SlotType.CLOTHING, 0))
	return BodyZone.new("thighs", "Бёдра", slots)


func _make_zone_knees() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("knee_joint_l", "Левое колено: Чашечка", SlotType.BONE))
	slots.append(_slot("knee_joint_r", "Правое колено: Чашечка", SlotType.BONE))
	slots.append(_slot("knee_cloth_l", "Левое: Ткань штанов", SlotType.CLOTHING, 1))
	slots.append(_slot("knee_cloth_r", "Правое: Ткань штанов", SlotType.CLOTHING, 1))
	slots.append(_slot("knee_soft_l", "Левое: Наколенник (вставка)", SlotType.CLOTHING, 2))
	slots.append(_slot("knee_soft_r", "Правое: Наколенник (вставка)", SlotType.CLOTHING, 2))
	slots.append(_slot("knee_hard_l", "Левое: Наколенник внешний", SlotType.CLOTHING, 3))
	slots.append(_slot("knee_hard_r", "Правое: Наколенник внешний", SlotType.CLOTHING, 3))
	slots.append(_slot("knee_spike_l", "Левое: Шип на колене", SlotType.CLOTHING, 4))
	slots.append(_slot("knee_spike_r", "Правое: Шип на колене", SlotType.CLOTHING, 4))
	return BodyZone.new("knees", "Колени", slots)


func _make_zone_calves() -> BodyZone:
	var slots: Array = []
	slots.append(_slot("calf_bone_l", "Левая голень: Берцовая кость", SlotType.BONE))
	slots.append(_slot("calf_bone_r", "Правая голень: Берцовая кость", SlotType.BONE))
	slots.append(_slot("calf_skin_l", "Левая: Тату", SlotType.SKIN))
	slots.append(_slot("calf_skin_r", "Правая: Тату", SlotType.SKIN))
	slots.append(_slot("calf_sock_l", "Левая: Носок", SlotType.CLOTHING, 1))
	slots.append(_slot("calf_sock_r", "Правая: Носок", SlotType.CLOTHING, 1))
	slots.append(_slot("calf_armor_l", "Левая: Поножи", SlotType.CLOTHING, 2))
	slots.append(_slot("calf_armor_r", "Правая: Поножи", SlotType.CLOTHING, 2))
	slots.append(_slot("calf_hidden_l", "Левая: На икре (ножны)", SlotType.CLOTHING, 3))
	slots.append(_slot("calf_hidden_r", "Правая: На икре (ножны)", SlotType.CLOTHING, 3))
	return BodyZone.new("calves", "Голень", slots)


func _make_zone_feet() -> BodyZone:
	var slots: Array = []
	for i in range(1, 6):
		slots.append(_slot("feet_toenail_%d" % i, "Палец %d: Ногтевая пластина" % i, SlotType.SKIN))
	for i in range(1, 6):
		slots.append(_slot("feet_ring_%d" % i, "Палец %d: Кольцо" % i, SlotType.SKIN))
	slots.append(_slot("feet_sock_1_l", "Левая: Носок тонкий", SlotType.CLOTHING, 1))
	slots.append(_slot("feet_sock_1_r", "Правая: Носок тонкий", SlotType.CLOTHING, 1))
	slots.append(_slot("feet_sock_2_l", "Левая: Портянка / Шерстяной носок", SlotType.CLOTHING, 2))
	slots.append(_slot("feet_sock_2_r", "Правая: Портянка / Шерстяной носок", SlotType.CLOTHING, 2))
	slots.append(_slot("feet_boot_l", "Левая: Сапог / Ботинок", SlotType.CLOTHING, 3))
	slots.append(_slot("feet_boot_r", "Правая: Сапог / Ботинок", SlotType.CLOTHING, 3))
	return BodyZone.new("feet", "Ступни и обувь", slots)
