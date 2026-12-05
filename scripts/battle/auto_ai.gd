extends RefCounted
class_name AutoAI

## IA commune aux allies (mode Auto) et aux ennemis. Deterministe : aucun tirage aleatoire.
## Priorites : soin si un allie a moins de 40 % de vie ; debuffs si une cible ne les a pas ;
## sinon la competence disponible la plus forte. Cible : ennemi a l'avantage elementaire, sinon le plus faible.

const HEAL_THRESHOLD := 0.4

const Data := preload("res://scripts/battle/battle_data.gd")
const Unit := preload("res://scripts/battle/battle_unit.gd")
const Fx := preload("res://scripts/battle/effect_processor.gd")


## Decision : {skill_index, target_id}. target_id est "" pour les competences a cibles multiples.
static func choose(unit: Dictionary, team: Array, opponents: Array) -> Dictionary:
	var friends: Array = _alive(team)
	var foes: Array = _alive(opponents)
	var weakest: Dictionary = _lowest_ratio(friends)
	var need_heal: bool = not weakest.is_empty() and Unit.hp_ratio(weakest) < HEAL_THRESHOLD

	var best: int = 0
	var best_score: float = -1.0
	var skills: Array = unit.get("skills", [])
	for i: int in range(skills.size()):
		if Unit.cooldown(unit, i) > 0:
			continue
		var score: float = _score(skills[i], friends, foes, need_heal)
		if score >= best_score:  # a egalite, la competence d'index le plus eleve (la plus forte)
			best = i
			best_score = score
	var skill: Dictionary = skills[best] if best < skills.size() else {}
	return {"skill_index": best, "target_id": _pick_target(unit, skill, friends, foes)}


static func _score(s: Dictionary, friends: Array, foes: Array, need_heal: bool) -> float:
	if Data.is_heal(s):
		return 1000.0 + float(s.get("heal", 0)) if need_heal else 1.0
	var score: float = 0.0
	if Data.is_damage(s):
		var n: int = foes.size() if str(s.get("target", "")) == Data.TGT_ALL_ENEMIES else 1
		score += 10.0 * float(s.get("multiplier", 0.0)) * float(int(s.get("hits", 1))) * float(n)
	for e: Dictionary in s.get("effects", []):
		var enemy_side: bool = Data.targets_enemies(str(s.get("target", "")))
		var pool: Array = foes if enemy_side else ([] if str(s.get("target", "")) == Data.TGT_SELF else friends)
		var effect_type: String = str(e.get("type", ""))
		if not Fx.is_buff(effect_type):
			var any_lacking: bool = false
			for f: Dictionary in foes:
				if not Unit.has_effect(f, effect_type):
					any_lacking = true
					break
			if any_lacking:
				score += 33.0 if Fx.is_disabling(effect_type) else 25.0
		elif str(s.get("target", "")) == Data.TGT_SELF or _any_lacking(pool, effect_type):
			score += 12.0
	if int(s.get("atb", 0)) != 0:
		score += 6.0
	return score


static func _pick_target(unit: Dictionary, s: Dictionary, friends: Array, foes: Array) -> String:
	if Data.is_multi_target(str(s.get("target", ""))):
		return ""
	var t: Dictionary = _pick_target_unit(unit, s, friends, foes)
	return "" if t.is_empty() else str(t.get("id", ""))


static func _pick_target_unit(unit: Dictionary, s: Dictionary, friends: Array, foes: Array) -> Dictionary:
	var target: String = str(s.get("target", ""))
	if target == Data.TGT_ENEMY:
		var pool: Array = []
		for f: Dictionary in foes:
			if Data.relation(str(unit.get("element", "")), str(f.get("element", ""))) == "ADVANTAGE":
				pool.append(f)
		if pool.is_empty():
			pool = foes.duplicate()
		if Data.has_debuff(s):
			var lacking: Array = []
			for f: Dictionary in pool:
				var lacking_effect: bool = false
				for e: Dictionary in s.get("effects", []):
					if not Fx.is_buff(str(e.get("type", ""))) and not Unit.has_effect(f, str(e.get("type", ""))):
						lacking_effect = true
						break
				if lacking_effect:
					lacking.append(f)
			if not lacking.is_empty():
				pool = lacking
		return _lowest_hp(pool)
	if target == Data.TGT_ALLY:
		if Data.is_heal(s):
			return _lowest_ratio(friends)
		var lacking: Array = []
		for f: Dictionary in friends:
			var lacking_effect: bool = false
			for e: Dictionary in s.get("effects", []):
				if not Fx.is_buff(str(e.get("type", ""))) and not Unit.has_effect(f, str(e.get("type", ""))):
					lacking_effect = true
					break
			if lacking_effect:
				lacking.append(f)
		return _lowest_ratio(lacking if not lacking.is_empty() else friends)
	return unit


static func _any_lacking(pool: Array, effect_type: String) -> bool:
	for f: Dictionary in pool:
		if not Unit.has_effect(f, effect_type):
			return true
	return false


static func _alive(units: Array) -> Array:
	var r: Array = []
	for u: Dictionary in units:
		if Unit.is_alive(u):
			r.append(u)
	return r


static func _lowest_hp(units: Array) -> Dictionary:
	var best: Dictionary = {}
	for u: Dictionary in units:
		if best.is_empty() or int(u.get("hp", 0)) < int(best.get("hp", 0)):
			best = u
	return best


static func _lowest_ratio(units: Array) -> Dictionary:
	var best: Dictionary = {}
	for u: Dictionary in units:
		if best.is_empty() or Unit.hp_ratio(u) < Unit.hp_ratio(best):
			best = u
	return best
