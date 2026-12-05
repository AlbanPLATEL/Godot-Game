extends RefCounted
class_name DamageCalculator

## Calcul des degats (formule exacte du moteur Java).
## degats = base x multiplicateur x (1000 / (1140 + 3,5 x DEF_cible)) x bonus, minimum 1.
## Avantage elementaire : +15 points de chance de critique. Desavantage : 50 % de coup "glissant" (x 0,7).
## Les tirages utilisent uniquement rng.randf(), dans l'ordre : critique puis glissant.

const ADVANTAGE_CRIT_BONUS := 15.0
const GLANCING_CHANCE := 50.0
const GLANCING_FACTOR := 0.7

const Data := preload("res://scripts/battle/battle_data.gd")
const Unit := preload("res://scripts/battle/battle_unit.gd")


static func defense_factor(def: float) -> float:
	return 1000.0 / (1140.0 + 3.5 * def)


## Formule brute sans alea (utile aux tests).
static func raw(base: float, multiplier: float, def: float, bonus: float) -> int:
	return int(maxf(1.0, roundf(base * multiplier * defense_factor(def) * bonus)))


## Resultat : {amount, crit, relation, glancing}
static func compute(attacker: Dictionary, target: Dictionary, skill: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	return compute_full(attacker, target, float(skill.get("multiplier", 0.0)),
		bool(skill.get("scalesOnMaxHp", false)), bool(skill.get("ignoreDefense", false)), rng)


static func compute_full(attacker: Dictionary, target: Dictionary, multiplier: float,
		on_max_hp: bool, ignore_def: bool, rng: RandomNumberGenerator) -> Dictionary:
	var relation: String = Data.relation(str(attacker.get("element", "")), str(target.get("element", "")))
	var crit_chance: float = float(Unit.crit_rate(attacker))
	if relation == "ADVANTAGE":
		crit_chance += ADVANTAGE_CRIT_BONUS
	crit_chance = clampf(crit_chance, 0.0, 100.0)
	var crit: bool = rng.randf() * 100.0 < crit_chance
	var glancing: bool = relation == "DISADVANTAGE" and rng.randf() * 100.0 < GLANCING_CHANCE

	var base: float = float(Unit.max_hp(attacker) if on_max_hp else Unit.atk(attacker))
	var bonus: float = (1.0 + float(Unit.crit_dmg(attacker)) / 100.0 if crit else 1.0) * (GLANCING_FACTOR if glancing else 1.0)
	var amount: int = raw(base, multiplier, 0.0 if ignore_def else float(Unit.def(target)), bonus)
	return {"amount": amount, "crit": crit, "relation": relation, "glancing": glancing}
