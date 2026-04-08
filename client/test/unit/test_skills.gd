extends GutTest
## Unit-тесты для Skills — загрузка и категоризация навыков.


func before_each() -> void:
	# Очищаем данные навыков перед каждым тестом
	Skills.skills_from_api.clear()
	Skills._skills_by_category.clear()


# =============================================================================
# Константы
# =============================================================================

func test_skill_categories_defined() -> void:
	assert_eq(Skills.SKILL_CAT_COMBAT, "combat")
	assert_eq(Skills.SKILL_CAT_SOCIAL, "social")
	assert_eq(Skills.SKILL_CAT_CRAFTS, "crafts")
	assert_eq(Skills.SKILL_CAT_MAGIC, "magic")


func test_proficiency_levels_defined() -> void:
	assert_eq(Skills.PROF_NOVICE, "novice")
	assert_eq(Skills.PROF_VETERAN, "veteran")
	assert_eq(Skills.PROF_MASTER, "master")


func test_proficiency_mods() -> void:
	assert_eq(Skills.PROFICIENCY_MODS[Skills.PROF_NOVICE], -5)
	assert_eq(Skills.PROFICIENCY_MODS[Skills.PROF_VETERAN], 0)
	assert_eq(Skills.PROFICIENCY_MODS[Skills.PROF_MASTER], 5)


func test_proficiency_costs() -> void:
	assert_eq(Skills.PROFICIENCY_COSTS[Skills.PROF_NOVICE], 0)
	assert_eq(Skills.PROFICIENCY_COSTS[Skills.PROF_VETERAN], 1)
	assert_eq(Skills.PROFICIENCY_COSTS[Skills.PROF_MASTER], 2)


func test_default_skill_base() -> void:
	assert_eq(Skills.DEFAULT_SKILL_BASE, 30)


# =============================================================================
# load_from_api()
# =============================================================================

func test_load_from_api_empty_array() -> void:
	Skills.load_from_api([])
	assert_eq(Skills.skills_from_api.size(), 0)
	assert_eq(Skills._skills_by_category.size(), 0)


func test_load_from_api_single_skill() -> void:
	var data := [
		{
			"id": "melee",
			"code": "melee",
			"name_ru": "Рукопашный бой",
			"category": "combat",
			"subgroup": "",
			"display_order": 1
		}
	]
	Skills.load_from_api(data)
	
	assert_eq(Skills.skills_from_api.size(), 1)
	assert_eq(Skills.skills_from_api[0]["id"], "melee")
	assert_eq(Skills.skills_from_api[0]["code"], "melee")
	assert_eq(Skills.skills_from_api[0]["name_ru"], "Рукопашный бой")
	assert_eq(Skills.skills_from_api[0]["category"], "combat")
	assert_eq(Skills.get_skill_name("melee"), "Рукопашный бой")
	assert_eq(Skills.get_skill_code("melee"), "melee")


func test_load_from_api_multiple_skills() -> void:
	var data := [
		{"id": "melee", "code": "melee", "name_ru": "Рукопашный бой", "category": "combat", "subgroup": "", "display_order": 1},
		{"id": "ranged", "code": "ranged", "name_ru": "Стрельба", "category": "combat", "subgroup": "", "display_order": 2},
		{"id": "diplomacy", "code": "diplomacy", "name_ru": "Дипломатия", "category": "social", "subgroup": "", "display_order": 3}
	]
	Skills.load_from_api(data)
	
	assert_eq(Skills.skills_from_api.size(), 3)


func test_load_from_api_filters_invalid_items() -> void:
	var data := [
		{"id": "melee", "code": "melee", "name_ru": "Рукопашный бой", "category": "combat", "subgroup": "", "display_order": 1},
		{"no_id_field": "invalid"},  # Нет поля id
		"not_a_dict",  # Не словарь
		null  # null
	]
	Skills.load_from_api(data)
	
	# Только первый элемент валидный
	assert_eq(Skills.skills_from_api.size(), 1)
	assert_eq(Skills.skills_from_api[0]["id"], "melee")


func test_load_from_api_handles_missing_fields() -> void:
	var data := [
		{"id": "minimal"}  # Только id, code/остальные по умолчанию
	]
	Skills.load_from_api(data)
	
	assert_eq(Skills.skills_from_api.size(), 1)
	assert_eq(Skills.skills_from_api[0]["id"], "minimal")
	assert_eq(Skills.skills_from_api[0]["code"], "")
	assert_eq(Skills.skills_from_api[0]["name_ru"], "")
	assert_eq(Skills.skills_from_api[0]["category"], "")
	assert_eq(Skills.skills_from_api[0]["subgroup"], "")
	assert_eq(Skills.skills_from_api[0]["display_order"], 0)


func test_load_from_api_clears_previous_data() -> void:
	# Загружаем первые данные
	Skills.load_from_api([{"id": "skill1", "code": "skill1", "name_ru": "", "category": "", "subgroup": "", "display_order": 1}])
	assert_eq(Skills.skills_from_api.size(), 1)
	
	# Загружаем новые данные — старые должны очиститься
	Skills.load_from_api([{"id": "skill2", "code": "skill2", "name_ru": "", "category": "", "subgroup": "", "display_order": 1}])
	assert_eq(Skills.skills_from_api.size(), 1)
	assert_eq(Skills.skills_from_api[0]["id"], "skill2")


# =============================================================================
# _build_skills_by_category() — группировка по категориям
# =============================================================================

func test_skills_by_category_groups_correctly() -> void:
	var data := [
		{"id": "melee", "code": "melee", "name_ru": "", "category": "combat", "subgroup": "", "display_order": 1},
		{"id": "ranged", "code": "ranged", "name_ru": "", "category": "combat", "subgroup": "", "display_order": 2},
		{"id": "diplomacy", "code": "diplomacy", "name_ru": "", "category": "social", "subgroup": "", "display_order": 3},
		{"id": "intimidation", "code": "intimidation", "name_ru": "", "category": "social", "subgroup": "", "display_order": 4}
	]
	Skills.load_from_api(data)
	
	var by_cat := Skills.get_skills_by_category()
	assert_eq(by_cat.size(), 2, "2 категории: combat и social")
	assert_eq(by_cat["combat"].size(), 2, "2 навыка в combat")
	assert_eq(by_cat["social"].size(), 2, "2 навыка в social")


func test_skills_by_category_sorted_by_display_order() -> void:
	var data := [
		{"id": "third", "code": "third", "name_ru": "", "category": "combat", "subgroup": "", "display_order": 30},
		{"id": "first", "code": "first", "name_ru": "", "category": "combat", "subgroup": "", "display_order": 10},
		{"id": "second", "code": "second", "name_ru": "", "category": "combat", "subgroup": "", "display_order": 20}
	]
	Skills.load_from_api(data)
	
	var combat_skills: Array = Skills.get_skills_by_category()["combat"]
	assert_eq(combat_skills[0], "first", "Первый по display_order")
	assert_eq(combat_skills[1], "second", "Второй по display_order")
	assert_eq(combat_skills[2], "third", "Третий по display_order")


func test_skills_by_category_empty_category() -> void:
	var data := [
		{"id": "uncategorized", "code": "uncategorized", "name_ru": "", "category": "", "subgroup": "", "display_order": 1}
	]
	Skills.load_from_api(data)
	
	var by_cat := Skills.get_skills_by_category()
	assert_true(by_cat.has(""), "Пустая категория существует")
	assert_eq(by_cat[""].size(), 1)


# =============================================================================
# get_all_skill_ids()
# =============================================================================

func test_get_all_skill_ids_empty() -> void:
	Skills.load_from_api([])
	var ids := Skills.get_all_skill_ids()
	assert_eq(ids.size(), 0)


func test_get_all_skill_ids_returns_all() -> void:
	var data := [
		{"id": "skill1", "code": "skill1", "name_ru": "", "category": "cat1", "subgroup": "", "display_order": 1},
		{"id": "skill2", "code": "skill2", "name_ru": "", "category": "cat2", "subgroup": "", "display_order": 2},
		{"id": "skill3", "code": "skill3", "name_ru": "", "category": "cat1", "subgroup": "", "display_order": 3}
	]
	Skills.load_from_api(data)
	
	var ids := Skills.get_all_skill_ids()
	assert_eq(ids.size(), 3, "Все 3 навыка")
	assert_has(ids, "skill1")
	assert_has(ids, "skill2")
	assert_has(ids, "skill3")


# =============================================================================
# Интеграционный тест: реалистичные данные
# =============================================================================

func test_realistic_skill_data() -> void:
	var data := [
		{"id": "melee", "code": "melee", "name_ru": "Рукопашный бой", "category": "combat", "subgroup": "weapons", "display_order": 10},
		{"id": "ranged", "code": "ranged", "name_ru": "Стрельба", "category": "combat", "subgroup": "weapons", "display_order": 20},
		{"id": "dodge", "code": "dodge", "name_ru": "Уклонение", "category": "combat", "subgroup": "defense", "display_order": 30},
		{"id": "diplomacy", "code": "diplomacy", "name_ru": "Дипломатия", "category": "social", "subgroup": "", "display_order": 10},
		{"id": "intimidation", "code": "intimidation", "name_ru": "Запугивание", "category": "social", "subgroup": "", "display_order": 20},
		{"id": "smithing", "code": "smithing", "name_ru": "Кузнечное дело", "category": "crafts", "subgroup": "", "display_order": 10},
		{"id": "fire_magic", "code": "fire_magic", "name_ru": "Магия огня", "category": "magic", "subgroup": "elemental", "display_order": 10}
	]
	Skills.load_from_api(data)
	
	var by_cat := Skills.get_skills_by_category()
	assert_eq(by_cat.size(), 4, "4 категории")
	assert_eq(by_cat["combat"].size(), 3)
	assert_eq(by_cat["social"].size(), 2)
	assert_eq(by_cat["crafts"].size(), 1)
	assert_eq(by_cat["magic"].size(), 1)
	
	# Проверяем порядок внутри категории
	assert_eq(by_cat["combat"][0], "melee")
	assert_eq(by_cat["combat"][1], "ranged")
	assert_eq(by_cat["combat"][2], "dodge")
