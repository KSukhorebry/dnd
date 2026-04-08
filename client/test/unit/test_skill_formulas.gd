extends GutTest
## Unit-тесты для SkillFormulas — формулы расчёта навыков.

const SkillFormulasScript := preload("res://data/skill_formulas.gd")


func before_each() -> void:
	# Очищаем формулы перед каждым тестом
	SkillFormulas.formulas_from_api.clear()


# =============================================================================
# eval_formula()
# =============================================================================

func test_eval_formula_with_single_stat() -> void:
	var stats := {"strength": 10}
	var formula := [{"stat": "strength"}]
	var result := SkillFormulas.eval_formula(stats, formula)
	assert_eq(result, 10.0, "Одиночный стат без коэффициента")


func test_eval_formula_with_stat_and_coef() -> void:
	var stats := {"strength": 10}
	var formula := [{"stat": "strength", "coef": 2.0}]
	var result := SkillFormulas.eval_formula(stats, formula)
	assert_eq(result, 20.0, "Стат с коэффициентом 2.0")


func test_eval_formula_with_multiple_stats() -> void:
	var stats := {"strength": 10, "agility": 8, "perception": 6}
	var formula := [
		{"stat": "strength", "coef": 2.0},
		{"stat": "agility"},
		{"stat": "perception", "coef": 0.5}
	]
	var result := SkillFormulas.eval_formula(stats, formula)
	# 10*2 + 8*1 + 6*0.5 = 20 + 8 + 3 = 31
	assert_eq(result, 31.0, "Несколько статов с разными коэффициентами")


func test_eval_formula_with_missing_stat() -> void:
	var stats := {"strength": 10}
	var formula := [{"stat": "agility"}]
	var result := SkillFormulas.eval_formula(stats, formula)
	assert_eq(result, 0.0, "Отсутствующий стат даёт 0")


func test_eval_formula_with_special_10_minus_constitution() -> void:
	var stats := {"constitution": 7}
	var formula := [{"special": "10_minus_constitution"}]
	var result := SkillFormulas.eval_formula(stats, formula)
	# 10 - 7 = 3
	assert_eq(result, 3.0, "Специальный терм 10 - constitution")


func test_eval_formula_with_special_and_coef() -> void:
	var stats := {"constitution": 7}
	var formula := [{"special": "10_minus_constitution", "coef": 2.0}]
	var result := SkillFormulas.eval_formula(stats, formula)
	# (10 - 7) * 2 = 6
	assert_eq(result, 6.0, "Специальный терм с коэффициентом")


func test_eval_formula_with_skill_base_reference() -> void:
	# Настраиваем формулу для реферируемого навыка
	SkillFormulas.formulas_from_api = {
		"base_skill": [{"stat": "strength"}]
	}
	var stats := {"strength": 10}
	var formula := [{"skill_base": "base_skill"}]
	var result := SkillFormulas.eval_formula(stats, formula)
	# base_skill = 10, + proficiency mod (novice = -5) = 5
	assert_eq(result, 5.0, "Ссылка на базу другого навыка")


func test_eval_formula_empty() -> void:
	var stats := {"strength": 10}
	var formula: Array = []
	var result := SkillFormulas.eval_formula(stats, formula)
	assert_eq(result, 0.0, "Пустая формула даёт 0")


# =============================================================================
# get_skill_percent()
# =============================================================================

func test_get_skill_percent_default_base() -> void:
	# Без формулы — используется DEFAULT_SKILL_BASE (30)
	var stats := {"strength": 10}
	var result := SkillFormulas.get_skill_percent(stats, "unknown_skill", "novice")
	# 30 + (-5) = 25
	assert_eq(result, 25, "Навык без формулы: база 30 + novice mod")


func test_get_skill_percent_with_formula() -> void:
	SkillFormulas.formulas_from_api = {
		"melee": [{"stat": "strength", "coef": 2.0}, {"stat": "agility"}]
	}
	var stats := {"strength": 10, "agility": 5}
	
	# novice: -5
	var result_novice := SkillFormulas.get_skill_percent(stats, "melee", "novice")
	# 10*2 + 5 = 25, + (-5) = 20
	assert_eq(result_novice, 20, "Melee с novice: 25 - 5 = 20")
	
	# veteran: 0
	var result_veteran := SkillFormulas.get_skill_percent(stats, "melee", "veteran")
	assert_eq(result_veteran, 25, "Melee с veteran: 25 + 0 = 25")
	
	# master: +5
	var result_master := SkillFormulas.get_skill_percent(stats, "melee", "master")
	assert_eq(result_master, 30, "Melee с master: 25 + 5 = 30")


func test_get_skill_percent_clamped_to_0() -> void:
	SkillFormulas.formulas_from_api = {
		"weak_skill": [{"stat": "strength"}]
	}
	var stats := {"strength": 2}
	var result := SkillFormulas.get_skill_percent(stats, "weak_skill", "novice")
	# 2 + (-5) = -3, clamped to 0
	assert_eq(result, 0, "Результат ограничен снизу 0")


func test_get_skill_percent_clamped_to_100() -> void:
	SkillFormulas.formulas_from_api = {
		"strong_skill": [{"stat": "strength", "coef": 10.0}]
	}
	var stats := {"strength": 15}
	var result := SkillFormulas.get_skill_percent(stats, "strong_skill", "master")
	# 15*10 + 5 = 155, clamped to 100
	assert_eq(result, 100, "Результат ограничен сверху 100")


# =============================================================================
# set_formulas_from_api()
# =============================================================================

func test_set_formulas_from_api_with_array_terms() -> void:
	var payload := {
		"melee": [{"stat": "strength"}],
		"ranged": [{"stat": "agility"}, {"stat": "perception"}]
	}
	SkillFormulas.set_formulas_from_api(payload)
	
	assert_eq(SkillFormulas.formulas_from_api.size(), 2)
	assert_eq(SkillFormulas.formulas_from_api["melee"].size(), 1)
	assert_eq(SkillFormulas.formulas_from_api["ranged"].size(), 2)


func test_set_formulas_from_api_with_dict_term() -> void:
	# API может вернуть одиночный терм как Dictionary вместо Array
	var payload := {
		"simple": {"stat": "strength"}
	}
	SkillFormulas.set_formulas_from_api(payload)
	
	assert_true(SkillFormulas.formulas_from_api["simple"] is Array)
	assert_eq(SkillFormulas.formulas_from_api["simple"].size(), 1)


# =============================================================================
# get_formula_tooltip()
# =============================================================================

func test_get_formula_tooltip_default() -> void:
	var tooltip := SkillFormulas.get_formula_tooltip("unknown")
	assert_string_contains(tooltip, "30")


func test_get_formula_tooltip_with_stat() -> void:
	SkillFormulas.formulas_from_api = {
		"melee": [{"stat": "strength"}]
	}
	var tooltip := SkillFormulas.get_formula_tooltip("melee")
	# Должен содержать локализованное название стата
	assert_ne(tooltip, "", "Подсказка не пустая")


func test_get_formula_tooltip_pmp_special() -> void:
	SkillFormulas.formulas_from_api = {
		"ПМП": [{"stat": "intelligence"}]
	}
	var tooltip := SkillFormulas.get_formula_tooltip("ПМП")
	assert_string_contains(tooltip, "Первая медицинская помощь")


# =============================================================================
# _coef_str() (внутренний метод, тестируем через get_formula_tooltip)
# =============================================================================

func test_coef_formatting_integer() -> void:
	SkillFormulas.formulas_from_api = {
		"test": [{"stat": "strength", "coef": 2.0}]
	}
	var tooltip := SkillFormulas.get_formula_tooltip("test")
	# Коэффициент 2.0 должен форматироваться как "2"
	assert_string_contains(tooltip, "2")


func test_coef_formatting_decimal() -> void:
	SkillFormulas.formulas_from_api = {
		"test": [{"stat": "strength", "coef": 1.5}]
	}
	var tooltip := SkillFormulas.get_formula_tooltip("test")
	# Коэффициент 1.5 должен остаться как есть
	assert_string_contains(tooltip, "1.5")
