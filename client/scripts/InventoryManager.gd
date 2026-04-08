extends Node
class_name InventoryManager
## Определяет зону отображения предмета (1–8) по покрытым частям тела (алгоритм «доминирующей зоны»).

const _ItemScript := preload("res://data/inventory_item.gd")
const DEFAULT_DISPLAY_ZONE := 1
const ZONE_COUNT := 8


## Возвращает ID зоны (1–8), в списке которой должен отображаться предмет.
## Majority: зона с максимальным числом покрытых частей.
## Tie-breaker: при равенстве — зона с меньшим ID (ближе к голове).
## item — ресурс с полем covered_parts: Array[int] (например Item из inventory_item.gd).
func get_item_display_category(item: Resource) -> int:
	if item == null:
		push_warning("InventoryManager: item is null, returning DEFAULT_DISPLAY_ZONE")
		return DEFAULT_DISPLAY_ZONE
	if not "covered_parts" in item:
		push_warning("InventoryManager: item has no covered_parts, returning DEFAULT_DISPLAY_ZONE")
		return DEFAULT_DISPLAY_ZONE
	if item.covered_parts.is_empty():
		push_warning("InventoryManager: item covered_parts is empty, returning DEFAULT_DISPLAY_ZONE")
		return DEFAULT_DISPLAY_ZONE

	var zone_counts: Dictionary = {}  # int -> int
	for part_id in item.covered_parts:
		var z: int = _part_id_to_zone(part_id)
		zone_counts[z] = zone_counts.get(z, 0) + 1

	var best_zone: int = 1
	var best_count: int = 0
	for zone_id in range(1, ZONE_COUNT + 1):
		var c: int = zone_counts.get(zone_id, 0)
		if c > best_count or (c == best_count and zone_id < best_zone):
			best_count = c
			best_zone = zone_id
	return best_zone


## Преобразует part_id (1–64) в номер зоны (1–8).
static func _part_id_to_zone(part_id: int) -> int:
	var id_clamped: int = clampi(part_id, 1, 64)
	return int((id_clamped - 1) / 8.0) + 1


## Конвертирует строковый ID части формата "zone_part" (например "1_1", "2_3") в линейный 1–64.
## Используется для отображения ArmorItem в UI по зонам.
static func part_string_to_linear_id(part_id_str: String) -> int:
	var parts: PackedStringArray = part_id_str.split("_")
	if parts.size() != 2:
		return 0
	var z: int = parts[0].to_int()
	var p: int = parts[1].to_int()
	if z < 1 or z > ZONE_COUNT or p < 1 or p > 8:
		return 0
	return (z - 1) * 8 + p


## Создаёт Item (для отображения в UI) из ArmorItem: заполняет covered_parts из target_part_ids.
static func item_from_armor_item(armor_item: ArmorBodySystem.ArmorItem) -> Resource:
	if armor_item == null:
		return null
	var item: Resource = _ItemScript.new()
	item.set("display_name", armor_item.name)
	for pid_str in armor_item.target_part_ids:
		var linear: int = part_string_to_linear_id(str(pid_str))
		if linear > 0:
			item.covered_parts.append(linear)
	return item


## Тест «Chainmail Coif»: 3 части в зоне 1, 3 в зоне 2 → ожидается зона 1 (tie-breaker).
## Вызов вручную или из тестовой сцены. Возвращает true при успехе.
static func run_chainmail_coif_test() -> bool:
	var manager_script: GDScript = load("res://scripts/InventoryManager.gd") as GDScript
	var manager: Node = manager_script.new()
	var item: Resource = _ItemScript.new()
	item.covered_parts.assign([1, 2, 3, 9, 10, 11])  # 3 in zone 1, 3 in zone 2
	var zone: int = manager.get_item_display_category(item)
	assert(zone == 1, "Chainmail Coif: expected zone 1, got %d" % zone)
	return zone == 1
