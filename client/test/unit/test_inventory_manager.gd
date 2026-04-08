extends GutTest
## Unit-тесты для InventoryManager — определение зон отображения предметов.

const _ItemScript := preload("res://data/inventory_item.gd")
const _InventoryManagerScript := preload("res://scripts/InventoryManager.gd")

var _manager: InventoryManager


func before_each() -> void:
	_manager = _InventoryManagerScript.new()
	add_child_autofree(_manager)


# =============================================================================
# _part_id_to_zone() — маппинг part_id (1-64) в zone (1-8)
# =============================================================================

func test_part_id_to_zone_zone_1_boundaries() -> void:
	# Зона 1: части 1-8
	assert_eq(InventoryManager._part_id_to_zone(1), 1, "Part 1 -> Zone 1")
	assert_eq(InventoryManager._part_id_to_zone(8), 1, "Part 8 -> Zone 1")


func test_part_id_to_zone_zone_2_boundaries() -> void:
	# Зона 2: части 9-16
	assert_eq(InventoryManager._part_id_to_zone(9), 2, "Part 9 -> Zone 2")
	assert_eq(InventoryManager._part_id_to_zone(16), 2, "Part 16 -> Zone 2")


func test_part_id_to_zone_zone_8_boundaries() -> void:
	# Зона 8: части 57-64
	assert_eq(InventoryManager._part_id_to_zone(57), 8, "Part 57 -> Zone 8")
	assert_eq(InventoryManager._part_id_to_zone(64), 8, "Part 64 -> Zone 8")


func test_part_id_to_zone_all_zones() -> void:
	# Проверяем первую часть каждой зоны
	for zone in range(1, 9):
		var first_part: int = (zone - 1) * 8 + 1
		assert_eq(
			InventoryManager._part_id_to_zone(first_part),
			zone,
			"First part of zone %d" % zone
		)


func test_part_id_to_zone_clamps_low() -> void:
	# Значения < 1 должны clamp до 1
	assert_eq(InventoryManager._part_id_to_zone(0), 1, "Part 0 clamped -> Zone 1")
	assert_eq(InventoryManager._part_id_to_zone(-5), 1, "Part -5 clamped -> Zone 1")


func test_part_id_to_zone_clamps_high() -> void:
	# Значения > 64 должны clamp до 64 -> Zone 8
	assert_eq(InventoryManager._part_id_to_zone(65), 8, "Part 65 clamped -> Zone 8")
	assert_eq(InventoryManager._part_id_to_zone(100), 8, "Part 100 clamped -> Zone 8")


# =============================================================================
# part_string_to_linear_id() — конвертация "zone_part" в линейный ID
# =============================================================================

func test_part_string_to_linear_id_valid() -> void:
	# "1_1" -> (1-1)*8 + 1 = 1
	assert_eq(InventoryManager.part_string_to_linear_id("1_1"), 1)
	# "1_8" -> (1-1)*8 + 8 = 8
	assert_eq(InventoryManager.part_string_to_linear_id("1_8"), 8)
	# "2_1" -> (2-1)*8 + 1 = 9
	assert_eq(InventoryManager.part_string_to_linear_id("2_1"), 9)
	# "8_8" -> (8-1)*8 + 8 = 64
	assert_eq(InventoryManager.part_string_to_linear_id("8_8"), 64)


func test_part_string_to_linear_id_middle_values() -> void:
	# "5_3" -> (5-1)*8 + 3 = 35
	assert_eq(InventoryManager.part_string_to_linear_id("5_3"), 35)
	# "3_5" -> (3-1)*8 + 5 = 21
	assert_eq(InventoryManager.part_string_to_linear_id("3_5"), 21)


func test_part_string_to_linear_id_invalid_format() -> void:
	# Неправильный формат возвращает 0
	assert_eq(InventoryManager.part_string_to_linear_id(""), 0, "Empty string")
	assert_eq(InventoryManager.part_string_to_linear_id("1"), 0, "Single number")
	assert_eq(InventoryManager.part_string_to_linear_id("1_2_3"), 0, "Too many parts")
	assert_eq(InventoryManager.part_string_to_linear_id("abc"), 0, "Non-numeric")


func test_part_string_to_linear_id_out_of_range() -> void:
	# Зона или часть вне диапазона -> 0
	assert_eq(InventoryManager.part_string_to_linear_id("0_1"), 0, "Zone 0 invalid")
	assert_eq(InventoryManager.part_string_to_linear_id("9_1"), 0, "Zone 9 invalid")
	assert_eq(InventoryManager.part_string_to_linear_id("1_0"), 0, "Part 0 invalid")
	assert_eq(InventoryManager.part_string_to_linear_id("1_9"), 0, "Part 9 invalid")


# =============================================================================
# get_item_display_category() — зона отображения предмета
# =============================================================================

func test_get_item_display_category_null_item() -> void:
	var zone: int = _manager.get_item_display_category(null)
	assert_eq(zone, InventoryManager.DEFAULT_DISPLAY_ZONE, "Null item -> default zone")


func test_get_item_display_category_no_covered_parts() -> void:
	var item: Resource = _ItemScript.new()
	# covered_parts пустой по умолчанию
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, InventoryManager.DEFAULT_DISPLAY_ZONE, "Empty covered_parts -> default zone")


func test_get_item_display_category_single_part() -> void:
	var item: Resource = _ItemScript.new()
	item.covered_parts.assign([1])  # Zone 1
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 1, "Single part in zone 1")
	
	item.covered_parts.assign([64])  # Zone 8
	zone = _manager.get_item_display_category(item)
	assert_eq(zone, 8, "Single part in zone 8")


func test_get_item_display_category_majority_zone() -> void:
	var item: Resource = _ItemScript.new()
	# 3 части в зоне 2, 1 часть в зоне 1
	item.covered_parts.assign([9, 10, 11, 1])  # 9,10,11 = zone 2; 1 = zone 1
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 2, "Majority in zone 2")


func test_get_item_display_category_tie_breaker() -> void:
	# Тест Chainmail Coif: равное количество частей в зонах 1 и 2
	# При равенстве выбирается зона с меньшим ID
	var item: Resource = _ItemScript.new()
	item.covered_parts.assign([1, 2, 3, 9, 10, 11])  # 3 in zone 1, 3 in zone 2
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 1, "Tie-breaker: zone 1 wins over zone 2")


func test_get_item_display_category_tie_breaker_zones_3_and_5() -> void:
	var item: Resource = _ItemScript.new()
	# Зона 3: части 17-24, Зона 5: части 33-40
	item.covered_parts.assign([17, 18, 33, 34])  # 2 in zone 3, 2 in zone 5
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 3, "Tie-breaker: zone 3 wins over zone 5")


func test_get_item_display_category_all_zones_equal() -> void:
	var item: Resource = _ItemScript.new()
	# По одной части в каждой зоне
	item.covered_parts.assign([1, 9, 17, 25, 33, 41, 49, 57])
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 1, "All zones equal -> zone 1")


func test_get_item_display_category_scattered_parts() -> void:
	var item: Resource = _ItemScript.new()
	# Зона 4 (25-32): 4 части, Зона 6 (41-48): 2 части, Зона 7 (49-56): 1 часть
	item.covered_parts.assign([25, 26, 27, 28, 41, 42, 49])
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 4, "Zone 4 has most parts")


# =============================================================================
# item_from_armor_item() — конвертация ArmorItem в Item для UI
# =============================================================================

func test_item_from_armor_item_null() -> void:
	var result: Resource = InventoryManager.item_from_armor_item(null)
	assert_null(result, "Null armor item -> null result")


func test_item_from_armor_item_conversion() -> void:
	var armor := ArmorBodySystem.ArmorItem.new(
		"Test Armor",
		1,
		1.0,
		["1_1", "1_2", "2_3"]  # Linear: 1, 2, 11
	)
	var item: Resource = InventoryManager.item_from_armor_item(armor)
	
	assert_not_null(item, "Result is not null")
	assert_eq(item.display_name, "Test Armor", "Display name copied")
	assert_eq(item.covered_parts.size(), 3, "3 covered parts")
	assert_has(item.covered_parts, 1, "Part 1_1 -> 1")
	assert_has(item.covered_parts, 2, "Part 1_2 -> 2")
	assert_has(item.covered_parts, 11, "Part 2_3 -> 11")


func test_item_from_armor_item_with_invalid_parts() -> void:
	var armor := ArmorBodySystem.ArmorItem.new(
		"Partial Armor",
		1,
		1.0,
		["1_1", "invalid", "2_1"]
	)
	var item: Resource = InventoryManager.item_from_armor_item(armor)
	
	# Invalid parts should be skipped (linear id = 0 not added)
	assert_eq(item.covered_parts.size(), 2, "Only valid parts added")
	assert_has(item.covered_parts, 1)
	assert_has(item.covered_parts, 9)


# =============================================================================
# Интеграционный тест: полный флоу
# =============================================================================

func test_chainmail_coif_full_flow() -> void:
	# Воспроизводим существующий тест run_chainmail_coif_test
	var item: Resource = _ItemScript.new()
	item.covered_parts.assign([1, 2, 3, 9, 10, 11])  # 3 in zone 1, 3 in zone 2
	var zone: int = _manager.get_item_display_category(item)
	assert_eq(zone, 1, "Chainmail Coif: expected zone 1 (tie-breaker)")
