class_name DerivedStats
extends RefCounted
## Производные показатели от характеристик. Только с API.

const FORMULA_KEYS := ["hp", "action_points", "mana", "carry_weight", "crit_hit_percent", "crit_miss_percent"]

static var formulas_from_api: Dictionary = {}


static func _get_formula(key: String) -> Array:
	var from_api = formulas_from_api.get(key)
	if from_api is Array and from_api.size() > 0:
		return from_api
	return []

static func _eval_terms(stats: Dictionary, terms: Array) -> float:
	var sum_val: float = 0.0
	for term in terms:
		if term is Dictionary:
			if term.get("stat"):
				var v: int = stats.get(term["stat"], 1)
				sum_val += v * float(term.get("coef", 1))
			elif term.get("constant") != null:
				sum_val += float(term["constant"])
	return sum_val

## Загружает формулы с API. payload: { "hp": [термы], "action_points": [...], ... }
static func set_formulas_from_api(payload: Dictionary) -> void:
	formulas_from_api.clear()
	for key in FORMULA_KEYS:
		var terms = payload.get(key)
		if terms is Array and terms.size() > 0:
			formulas_from_api[key] = terms

static func calc_hp(stats: Dictionary) -> int:
	return int(_eval_terms(stats, _get_formula("hp")))

static func calc_action_points(stats: Dictionary) -> int:
	return int(_eval_terms(stats, _get_formula("action_points")))

static func calc_mana(stats: Dictionary) -> int:
	return int(_eval_terms(stats, _get_formula("mana")))

static func calc_carry_weight(stats: Dictionary) -> int:
	return int(_eval_terms(stats, _get_formula("carry_weight")))

static func calc_crit_hit_percent(stats: Dictionary) -> int:
	return int(_eval_terms(stats, _get_formula("crit_hit_percent")))

static func calc_crit_miss_percent(stats: Dictionary) -> int:
	var raw: float = _eval_terms(stats, _get_formula("crit_miss_percent"))
	return maxi(2, int(round(raw)))
