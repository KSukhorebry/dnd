class_name SkillFormulas
extends RefCounted
## Формулы расчёта базы навыка. Только с API.

const _Skills := preload("res://data/skills.gd")
const _Stats := preload("res://data/stats.gd")

static var formulas_from_api: Dictionary = {}


static func _get_formulas() -> Dictionary:
	return formulas_from_api

## Загружает формулы с API. payload: skill_id -> Array термов.
static func set_formulas_from_api(payload: Dictionary) -> void:
	formulas_from_api.clear()
	for skill_id in payload:
		var terms = payload[skill_id]
		if terms is Array:
			formulas_from_api[skill_id] = terms
		elif terms is Dictionary:
			formulas_from_api[skill_id] = [terms]

static func eval_formula(stats: Dictionary, formula: Array, proficiencies: Dictionary = {}) -> float:
	var sum_val: float = 0.0
	for term in formula:
		if term.has("special"):
			if term["special"] == "10_minus_constitution":
				var c: int = stats.get("constitution", 1)
				sum_val += (10 - c) * float(term.get("coef", 1.0))
			continue
		if term.has("skill_base"):
			var ref_skill: String = term["skill_base"]
			var ref_formula: Variant = _get_formulas().get(ref_skill)
			if ref_formula is Array:
				sum_val += eval_formula(stats, ref_formula, proficiencies)
				var ref_prof: String = proficiencies.get(ref_skill, _Skills.PROF_NOVICE)
				sum_val += float(_Skills.PROFICIENCY_MODS.get(ref_prof, -5))
			continue
		if term.has("stat"):
			var v: int = stats.get(term["stat"], 0)
			sum_val += v * float(term.get("coef", 1.0))
	return sum_val


## Возвращает процент успеха для навыка по его коду (code), степени владения и формуле.
## skill_id здесь — именно code навыка, а не внутренний id.
static func get_skill_percent(stats: Dictionary, skill_id: String, proficiency: String, proficiencies: Dictionary = {}) -> int:
	var prof_mod: int = _Skills.PROFICIENCY_MODS.get(proficiency, -5)
	var formula: Variant = _get_formulas().get(skill_id)
	if formula == null or (formula is Array and formula.is_empty()):
		return clampi(_Skills.DEFAULT_SKILL_BASE + prof_mod, 0, 100)
	var base: float = eval_formula(stats, formula, proficiencies)
	return clampi(int(roundf(base)) + prof_mod, 0, 100)


static func _coef_str(c: float) -> String:
	if c == int(c):
		return str(int(c))
	# Явно число без формат-строк, чтобы в подсказке не было %-символов
	return str(snapped(c, 0.01))

static func get_formula_tooltip(skill_id: String) -> String:
	var formula: Variant = _get_formulas().get(skill_id)
	var formula_str: String
	if formula == null or not (formula is Array) or formula.is_empty():
		formula_str = "База: 30 + мод мастерства"
	else:
		var parts: PackedStringArray = []
		for term in formula:
			if term.has("special"):
				if term["special"] == "10_minus_constitution":
					var coef: float = float(term.get("coef", 1.0))
					var s: String = "(10 − Сложение)"
					if coef != 1.0:
						s += " × " + _coef_str(coef)
					parts.append(s)
				continue
			if term.has("skill_base"):
				parts.append(term["skill_base"])
				continue
			if term.has("stat"):
				var stat_name: String = _Stats.STAT_NAMES.get(term["stat"], term["stat"])
				var c: float = float(term.get("coef", 1.0))
				if c == 1.0:
					parts.append(stat_name)
				else:
					parts.append(_coef_str(c) + "×" + stat_name)
		formula_str = " + ".join(parts)
	if skill_id == "ПМП":
		return "Первая медицинская помощь: " + formula_str
	return formula_str
