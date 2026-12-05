extends RefCounted
class_name BattleUnit

## Un combattant (allie ou ennemi) represente par un dictionnaire :
## {id, name, element, stats:{hp,atk,def,spd,critRate,critDmg,res,acc}, skills:[...],
##  ally, boss, sprite, hp, atb, cooldowns:[int], effects:[dict], death_announced}

const MAX_EFFECTS := 10


## Fabrique une unite depuis la definition d'un monstre (skills : liste de dictionnaires de competences).
static func make(unit_id: String, unit_name: String, unit_element: String, stats: Dictionary,
		unit_skills: Array, ally: bool, boss: bool, unit_sprite: String) -> Dictionary:
	var unit := {
		"id": unit_id,
		"name": unit_name,
		"element": unit_element,
		"stats": stats.duplicate(),
		"skills": unit_skills,
		"ally": ally,
		"boss": boss,
		"sprite": unit_sprite,
		"hp": int(stats.get("hp", 0)),
		"atb": 0.0,
		"cooldowns": [],
		"effects": [],
		"death_announced": false,
	}
	for i: int in range(unit_skills.size()):
		unit["cooldowns"].append(0)
	return unit


## Copie profonde (pour la creation d'unite et la simulation de l'ordre des tours).
static func duplicate_unit(unit: Dictionary) -> Dictionary:
	var copy := {}
	for k: Variant in unit.keys():
		var v: Variant = unit[k]
		if v is Array:
			var arr: Array = []
			for e: Variant in v:
				if e is Dictionary:
					arr.append(e.duplicate(true))
				else:
					arr.append(e)
			copy[k] = arr
		elif v is Dictionary:
			copy[k] = v.duplicate(true)
		else:
			copy[k] = v
	return copy


static func max_hp(unit: Dictionary) -> int:
	return int(unit.get("stats", {}).get("hp", 0))


static func hp_ratio(unit: Dictionary) -> float:
	var m: int = max_hp(unit)
	return 0.0 if m <= 0 else float(int(unit.get("hp", 0))) / float(m)


static func is_alive(unit: Dictionary) -> bool:
	return int(unit.get("hp", 0)) > 0


static func effect_of(unit: Dictionary, effect_type: String) -> Dictionary:
	for e: Dictionary in unit.get("effects", []):
		if str(e.get("type", "")) == effect_type:
			return e
	return {}


static func has_effect(unit: Dictionary, effect_type: String) -> bool:
	return not effect_of(unit, effect_type).is_empty()


## Statistique courante avec buffs/debuffs (ATK_UP/ATK_DOWN, DEF_UP/DEF_DOWN, SPD_UP/SPD_DOWN).
static func modified_stat(unit: Dictionary, base_key: String, up_type: String, down_type: String) -> int:
	var base: int = int(unit.get("stats", {}).get(base_key, 0))
	var factor: float = 1.0
	var up: Dictionary = effect_of(unit, up_type)
	if not up.is_empty():
		factor += float(up.get("value", 0)) / 100.0
	var down: Dictionary = effect_of(unit, down_type)
	if not down.is_empty():
		factor -= float(down.get("value", 0)) / 100.0
	return maxi(base if base > 0 else 0, int(roundi(base * maxf(factor, 0.1))))


static func atk(unit: Dictionary) -> int:
	return modified_stat(unit, "atk", "ATK_UP", "ATK_DOWN")


static func def(unit: Dictionary) -> int:
	return modified_stat(unit, "def", "DEF_UP", "DEF_DOWN")


static func spd(unit: Dictionary) -> int:
	return modified_stat(unit, "spd", "SPD_UP", "SPD_DOWN")


static func crit_rate(unit: Dictionary) -> int:
	return int(unit.get("stats", {}).get("critRate", 0))


static func crit_dmg(unit: Dictionary) -> int:
	return int(unit.get("stats", {}).get("critDmg", 0))


static func res(unit: Dictionary) -> int:
	return int(unit.get("stats", {}).get("res", 0))


static func acc(unit: Dictionary) -> int:
	return int(unit.get("stats", {}).get("acc", 0))


## Premiere constatation de la mort (evenement emis une seule fois).
static func announce_death(unit: Dictionary) -> bool:
	if bool(unit.get("death_announced", false)) or int(unit.get("hp", 0)) > 0:
		return false
	unit["death_announced"] = true
	unit["atb"] = 0.0
	unit["effects"] = []
	return true


static func apply_damage(unit: Dictionary, amount: int) -> void:
	unit["hp"] = clampi(int(unit.get("hp", 0)) - amount, 0, max_hp(unit))


static func apply_heal(unit: Dictionary, amount: int) -> int:
	var before: int = int(unit.get("hp", 0))
	unit["hp"] = clampi(before + amount, 0, max_hp(unit))
	return int(unit.get("hp", 0)) - before


static func set_atb(unit: Dictionary, value: float) -> void:
	unit["atb"] = maxf(0.0, value)


static func set_cooldown(unit: Dictionary, skill_index: int, turns: int) -> void:
	var cds: Array = unit.get("cooldowns", [])
	if skill_index >= 0 and skill_index < cds.size():
		cds[skill_index] = turns


static func cooldown(unit: Dictionary, skill_index: int) -> int:
	var cds: Array = unit.get("cooldowns", [])
	if skill_index < 0 or skill_index >= cds.size():
		return 0
	return int(cds[skill_index])
