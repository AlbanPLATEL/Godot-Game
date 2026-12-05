extends RefCounted
class_name BattleData

## Données de combat (types constants + chargement des JSON de assets/data).
## Éléments : triangle Feu > Vent > Eau > Feu, Lumière / Ténèbres forts l'un contre l'autre.
## Types de cibles, effets (buffs / débuffs), monstres, compétences, niveaux, équipe.

const ELEMENT_FIRE := "FIRE"
const ELEMENT_WATER := "WATER"
const ELEMENT_WIND := "WIND"
const ELEMENT_LIGHT := "LIGHT"
const ELEMENT_DARK := "DARK"

const TGT_ENEMY := "ENEMY"
const TGT_ALL_ENEMIES := "ALL_ENEMIES"
const TGT_ALLY := "ALLY"
const TGT_ALL_ALLIES := "ALL_ALLIES"
const TGT_SELF := "SELF"

## Effets (value : % des HP max pour poison/soin/bouclier, % d'ATK pour contre-attaque, % des stats sinon).
const FX_ATK_UP := "ATK_UP"
const FX_DEF_UP := "DEF_UP"
const FX_SPD_UP := "SPD_UP"
const FX_SHIELD := "SHIELD"
const FX_HEAL_OVER_TIME := "HEAL_OVER_TIME"
const FX_IMMUNITY := "IMMUNITY"
const FX_COUNTER := "COUNTER"
const FX_ATK_DOWN := "ATK_DOWN"
const FX_DEF_DOWN := "DEF_DOWN"
const FX_SPD_DOWN := "SPD_DOWN"
const FX_POISON := "POISON"
const FX_STUN := "STUN"
const FX_FREEZE := "FREEZE"
const FX_SLEEP := "SLEEP"
const FX_HEAL_BLOCK := "HEAL_BLOCK"

const DATA_PATH := "res://assets/data/"
const MONSTERS_FILE := "monsters.json"
const SKILLS_FILE := "skills.json"
const LEVELS_FILE := "levels.json"
const TEAM_FILE := "team.json"

## Monstres par id : {id, name, element, stats, skills, sprite}
var monsters: Dictionary = {}
## Compétences par id : {id, name, target, multiplier, scales_on_max_hp, hits, cooldown, effects, heal, ignore_defense, atb_percent}
var skills: Dictionary = {}
## Niveaux : [{planet_id, level, waves: [[monster_id,...]], boss, gold, xp}]
var levels: Array = []
var level_scaling: float = 1.12
var boss_hp_factor: float = 2.0
## Équipe par défaut (ids de monstres alliés).
var team: Array = []

var _loaded: bool = false


static func element_beats(attacker: String, defender: String) -> bool:
	match attacker:
		ELEMENT_FIRE:
			return defender == ELEMENT_WIND
		ELEMENT_WIND:
			return defender == ELEMENT_WATER
		ELEMENT_WATER:
			return defender == ELEMENT_FIRE
		ELEMENT_LIGHT:
			return defender == ELEMENT_DARK
		ELEMENT_DARK:
			return defender == ELEMENT_LIGHT
	return false


## Relation de l'attaquant face au défenseur.
static func relation(attacker_element: String, defender_element: String) -> String:
	if element_beats(attacker_element, defender_element):
		return "ADVANTAGE"
	if element_beats(defender_element, attacker_element):
		return "DISADVANTAGE"
	return "NEUTRAL"


static func is_buff(effect_type: String) -> bool:
	return effect_type in [FX_ATK_UP, FX_DEF_UP, FX_SPD_UP, FX_SHIELD, FX_HEAL_OVER_TIME, FX_IMMUNITY, FX_COUNTER]


static func is_disabling(effect_type: String) -> bool:
	return effect_type in [FX_STUN, FX_FREEZE, FX_SLEEP]


static func targets_enemies(target: String) -> bool:
	return target == TGT_ENEMY or target == TGT_ALL_ENEMIES


static func is_multi_target(target: String) -> bool:
	return target == TGT_ALL_ENEMIES or target == TGT_ALL_ALLIES or target == TGT_SELF


static func is_heal(skill: Dictionary) -> bool:
	return float(skill.get("heal", 0)) > 0.0


static func is_damage(skill: Dictionary) -> bool:
	return float(skill.get("multiplier", 0.0)) > 0.0


static func has_debuff(skill: Dictionary) -> bool:
	for e: Dictionary in skill.get("effects", []):
		if not is_buff(str(e.get("type", ""))):
			return true
	return false


## Charge tous les JSON de res://assets/data/ (ou un dossier de remplacement pour les tests).
func load_from_directory(dir_path: String = DATA_PATH) -> bool:
	monsters.clear()
	skills.clear()
	levels.clear()
	team.clear()
	level_scaling = 1.12
	boss_hp_factor = 2.0
	_loaded = true

	var monsters_json: Dictionary = _read_json(dir_path + MONSTERS_FILE)
	if monsters_json.is_empty():
		return false
	for m: Dictionary in monsters_json.get("monsters", []):
		monsters[str(m["id"])] = m

	var skills_json: Dictionary = _read_json(dir_path + SKILLS_FILE)
	if skills_json.is_empty():
		return false
	for s: Dictionary in skills_json.get("skills", []):
		skills[str(s["id"])] = s

	var levels_json: Dictionary = _read_json(dir_path + LEVELS_FILE)
	if levels_json.is_empty():
		return false
	level_scaling = float(levels_json.get("levelScaling", 1.12))
	boss_hp_factor = float(levels_json.get("bossHpFactor", 2.0))
	for l: Dictionary in levels_json.get("levels", []):
		var waves: Array = []
		for w: Array in l.get("waves", []):
			var wave: Array = []
			for id: Variant in w:
				wave.append(str(id))
			waves.append(wave)
		var rewards: Dictionary = l.get("rewards", {})
		levels.append({
			"planet_id": int(l["planetId"]),
			"level": int(l["level"]),
			"waves": waves,
			"boss": str(l.get("boss", "")),
			"gold": int(rewards.get("gold", 0)),
			"xp": int(rewards.get("xp", 0)),
		})

	var team_json: Dictionary = _read_json(dir_path + TEAM_FILE)
	if team_json.is_empty():
		return false
	for id: Variant in team_json.get("team", []):
		team.append(str(id))
	return true


func monster(id: String) -> Dictionary:
	return monsters.get(id, {})


func skill(id: String) -> Dictionary:
	return skills.get(id, {})


func default_team() -> Array:
	return team.duplicate()


## Niveau d'une planète ; repli sur la planète 1 pour les planètes sans niveaux dédiés.
func level_def(planet_id: int, level: int) -> Dictionary:
	var fallback: Dictionary = {}
	for l: Dictionary in levels:
		if int(l["level"]) != level:
			continue
		if int(l["planet_id"]) == planet_id:
			return l
		if int(l["planet_id"]) == 1 and fallback.is_empty():
			fallback = l
	return fallback


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Fichier introuvable : " + path)
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed
	return {}
