extends RefCounted
class_name EffectProcessor

## Gestion des buffs et debuffs : application (avec resistance), empilement, debut de tour, bouclier.
##
## Regles (du moteur Java) :
##  - un effet de meme type ne s'empile pas (le plus fort ou le plus long remplace l'ancien) ;
##  - 10 effets maximum par unite ;
##  - probabilite d'un debuff = clamp(chance + ACC - RES, 15 %, 85 %) ;
##  - la duree diminue au debut du tour du porteur, APRES le controle d'etourdissement / gel / sommeil.

const ATK_UP := "ATK_UP"
const DEF_UP := "DEF_UP"
const SPD_UP := "SPD_UP"
const SHIELD := "SHIELD"
const HEAL_OVER_TIME := "HEAL_OVER_TIME"
const IMMUNITY := "IMMUNITY"
const COUNTER := "COUNTER"
const ATK_DOWN := "ATK_DOWN"
const DEF_DOWN := "DEF_DOWN"
const SPD_DOWN := "SPD_DOWN"
const POISON := "POISON"
const STUN := "STUN"
const FREEZE := "FREEZE"
const SLEEP := "SLEEP"
const HEAL_BLOCK := "HEAL_BLOCK"

const BUFFS: Array = [ATK_UP, DEF_UP, SPD_UP, SHIELD, HEAL_OVER_TIME, IMMUNITY, COUNTER]
const DISABLING: Array = [STUN, FREEZE, SLEEP]

const Unit := preload("res://scripts/battle/battle_unit.gd")
const Fx := preload("res://scripts/battle/battle_effect.gd")
const Ev := preload("res://scripts/battle/battle_events.gd")
const Data := preload("res://scripts/battle/battle_data.gd")


static func is_buff(effect_type: String) -> bool:
	return effect_type in BUFFS


static func is_disabling(effect_type: String) -> bool:
	return effect_type in DISABLING


## Chance d'un debuff apres resistance.
static func debuff_chance(skill_chance: int, acc: int, res: int) -> float:
	return clampf(float(skill_chance) + float(acc) - float(res), 15.0, 85.0)


## Tente d'appliquer un effet de competence. Un seul tirage aleatoire par appel.
static func apply(source: Dictionary, target: Dictionary, spec: Dictionary, rng: RandomNumberGenerator, out: Array) -> void:
	if not Unit.is_alive(target):
		return
	var effect_type: String = str(spec.get("type", ""))
	var buff: bool = is_buff(effect_type)
	if not buff and Unit.has_effect(target, IMMUNITY):
		out.append(Ev.effect_resisted(str(target.get("id", "")), effect_type))
		return
	var chance: float = float(spec.get("chance", 100)) if buff else debuff_chance(
		int(spec.get("chance", 100)), Unit.acc(source), Unit.res(target))
	if not (rng.randf() * 100.0 < chance):
		if not buff:
			out.append(Ev.effect_resisted(str(target.get("id", "")), effect_type))
		return
	var fresh: Dictionary = Fx.make(effect_type, int(spec.get("value", 0)), int(spec.get("duration", 1)), str(source.get("id", "")))
	if effect_type == SHIELD:
		fresh["shield_left"] = int(roundi(float(Unit.max_hp(target)) * float(spec.get("value", 0)) / 100.0))
	var existing: Dictionary = Unit.effect_of(target, effect_type)
	if not existing.is_empty():
		if Fx.merge_stronger(existing, fresh):
			out.append(Ev.effect_applied(str(target.get("id", "")), str(existing.get("type", "")),
				int(existing.get("value", 0)), int(existing.get("duration", 0))))
		return
	if target.get("effects", []).size() >= Unit.MAX_EFFECTS:
		return
	target["effects"].append(fresh)
	out.append(Ev.effect_applied(str(target.get("id", "")), effect_type, int(fresh.get("value", 0)), int(fresh.get("duration", 0))))


## Debut de tour : poison, soin sur la duree, controle de l'incapacitation, puis decompte des durees.
## Renvoie le type d'effet qui fait perdre le tour, ou "". Le poison peut tuer l'unite (hp = 0).
static func start_of_turn(unit: Dictionary, out: Array) -> String:
	var poison: Dictionary = Unit.effect_of(unit, POISON)
	if not poison.is_empty():
		var dmg: int = maxi(1, int(roundi(float(Unit.max_hp(unit)) * float(poison.get("value", 0)) / 100.0)))
		Unit.apply_damage(unit, dmg)
		out.append(Ev.damage_dealt(str(poison.get("source_id", "")), str(unit.get("id", "")), dmg, 0, false,
			"NEUTRAL", false, int(unit.get("hp", 0)), Ev.DAMAGE_POISON))
		if not Unit.is_alive(unit):
			return ""
	var hot: Dictionary = Unit.effect_of(unit, HEAL_OVER_TIME)
	if not hot.is_empty() and not Unit.has_effect(unit, HEAL_BLOCK):
		heal(unit, int(roundi(float(Unit.max_hp(unit)) * float(hot.get("value", 0)) / 100.0)), out)
	var disabled_by: String = ""
	for t: String in [STUN, FREEZE, SLEEP]:
		if Unit.has_effect(unit, t):
			disabled_by = t
			break
	tick_durations(unit, out)
	return disabled_by


## Soigne l'unite (bloque par HEAL_BLOCK) et renvoie les HP reellement rendus.
static func heal(target: Dictionary, amount: int, out: Array) -> int:
	if not Unit.is_alive(target) or Unit.has_effect(target, HEAL_BLOCK):
		return 0
	var gained: int = Unit.apply_heal(target, amount)
	out.append(Ev.healed(str(target.get("id", "")), gained, int(target.get("hp", 0))))
	return gained


static func tick_durations(unit: Dictionary, out: Array) -> void:
	var effects: Array = unit.get("effects", [])
	var i: int = 0
	while i < effects.size():
		var e: Dictionary = effects[i]
		if Fx.tick(e):
			effects.remove_at(i)
			out.append(Ev.effect_expired(str(unit.get("id", "")), str(e.get("type", ""))))
		else:
			i += 1


## Le bouclier absorbe en premier ; renvoie la quantite absorber.
static func absorb_with_shield(target: Dictionary, damage: int, out: Array) -> int:
	var shield: Dictionary = Unit.effect_of(target, SHIELD)
	if shield.is_empty():
		return 0
	var absorbed: int = Fx.absorb(shield, damage)
	if int(shield.get("shield_left", 0)) <= 0:
		var effects: Array = target.get("effects", [])
		effects.erase(shield)
		out.append(Ev.effect_expired(str(target.get("id", "")), SHIELD))
	return absorbed


## Entre deux vagues, les allies perdent tous leurs effets.
static func clear_all(unit: Dictionary, out: Array) -> void:
	var effects: Array = unit.get("effects", [])
	for e: Dictionary in effects.duplicate():
		out.append(Ev.effect_expired(str(unit.get("id", "")), str(e.get("type", ""))))
	unit["effects"] = []
