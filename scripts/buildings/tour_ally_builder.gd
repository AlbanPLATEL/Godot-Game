extends RefCounted
class_name TourAllyBuilder

## Port d'AllyTeamBuilder pour la Tour des Défis / Tour Infinie :
## résonance élémentaire (2 combattants d'un même élément primaire +10 % PV/ATK,
## 3 ou plus +20 % ; Lumière et Ténèbres sont des jokers, critique +10 % par joker
## plafonné à 20), bonus de formation, bonus d'Académie, facteur de dégâts d'équipe 1.6.
## Adaptations documentées : points d'attributs, runes et compétences de classe du héros
## ne sont pas modélisés dans le hub ; les PV courants des compagnons sont persistés
## entre les vagues par le panneau (hp_actuel), pas par le Java (syncBack).

const DataClass := preload("res://scripts/battle/battle_data.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")

const TEAM_DAMAGE_FACTOR := 1.6
const TOUR_PRIMARY := ["feu", "eau", "vent", "terre", "chaos"]

static var _data: Variant


## Deltas de formation (port de Player.FormationTactique : atk, def, spd, crit).
static func formation_bonus(formation: String) -> Dictionary:
	match formation:
		"LIGNE_AVANT_RENFORCEE": return {"atk": 0, "def": 8, "spd": -6, "crit": 0}
		"PINCE_MAGIQUE": return {"atk": 8, "def": -4, "spd": 0, "crit": 8}
		"ASSAUT_ECLAIR": return {"atk": 0, "def": -2, "spd": 12, "crit": 0}
		_: return {"atk": 0, "def": 0, "spd": 0, "crit": 0}


## Résonance (port d'AllyTeamBuilder.resonanceBonus).
static func resonance(fighters: Array) -> float:
	var jokers: int = 0
	for f in fighters:
		if _is_joker(str(f.get("element", ""))):
			jokers += 1
	var best: int = 0
	for prim in TOUR_PRIMARY:
		var count: int = jokers
		for f in fighters:
			if prim == _norm_elem(str(f.get("element", ""))):
				count += 1
		best = maxi(best, count)
	return 0.20 if best >= 3 else (0.10 if best >= 2 else 0.0)


## Critique par joker (port d'AllyTeamBuilder.critBonus).
static func crit_resonance(fighters: Array) -> int:
	var jokers: int = 0
	for f in fighters:
		if _is_joker(str(f.get("element", ""))):
			jokers += 1
	return mini(20, jokers * 10)


static func _is_joker(element: String) -> bool:
	var n: String = _norm_elem(element)
	return n == "lumiere" or n == "tenebres"


## ElementMap.normalize : minuscules, accents pliés.
static func _norm_elem(s: String) -> String:
	var t: String = str(s).to_lower().strip_edges()
	t = t.replace("é", "e").replace("è", "e").replace("ê", "e").replace("ë", "e")
	t = t.replace("à", "a").replace("â", "a").replace("ä", "a")
	t = t.replace("î", "i").replace("ï", "i")
	t = t.replace("ô", "o").replace("ö", "o")
	t = t.replace("ù", "u").replace("û", "u").replace("ü", "u")
	t = t.replace("ç", "c")
	return t


## ElementMap.toEngine : Terre, Chaos et Neutre n'existent pas dans le moteur.
static func to_engine(element: String) -> String:
	match _norm_elem(element):
		"feu": return DataClass.ELEMENT_FIRE
		"eau", "terre": return DataClass.ELEMENT_WATER
		"vent": return DataClass.ELEMENT_WIND
		"tenebres", "chaos": return DataClass.ELEMENT_DARK
		_: return DataClass.ELEMENT_LIGHT


## Héros de la tour — un par membre de team.json. hp_actuel (clé "hero_hp" du ctx)
## permet la persistance entre les vagues.
static func make_hero(team_id: String, index: int, ctx: Dictionary) -> Dictionary:
	var base: Dictionary = _catalog().monster(str(team_id))
	if base.is_empty():
		return {}
	var bs: Dictionary = base.get("stats", {})
	var res_mult: float = float(ctx.get("resonance", 0.0))
	var academy_hp: int = int(ctx.get("academy_hp", 0))
	var academy_def: int = int(ctx.get("academy_def", 0))
	var academy_spd: int = int(ctx.get("academy_spd", 0))
	var form: Dictionary = ctx.get("formation", {})
	var crit_res: int = int(ctx.get("crit_resonance", 0))
	var max_hp: int = int(roundi(float(int(bs.get("hp", 0)) + academy_hp) * (1.0 + res_mult)))
	var atk_raw: int = maxi(15, int(bs.get("atk", 0)) + 15) + int(form.get("atk", 0))
	var atk: int = int(roundi(float(atk_raw) * (1.0 + res_mult) * TEAM_DAMAGE_FACTOR))
	var def: int = int(bs.get("def", 0)) + academy_def + int(form.get("def", 0))
	var spd: int = maxi(70, int(bs.get("spd", 0)) + academy_spd + int(form.get("spd", 0)))
	var crit: int = 15 + int(form.get("crit", 0)) + crit_res
	var stats := {
		"hp": max_hp, "atk": atk, "def": def, "spd": spd,
		"critRate": crit, "critDmg": 50, "res": 10, "acc": 10,
	}
	var unit: Dictionary = UnitClass.make("A" + str(index + 1), str(base.get("name", str(team_id))),
		DataClass.ELEMENT_LIGHT, stats, _skills(base), true, false, str(base.get("sprite", "")))
	unit["hp"] = mini(max_hp, maxi(1, int(ctx.get("hero_hp", max_hp))) + academy_hp)
	return unit


## Compagnon de la tour (bonus d'amitié non modélisé).
static func make_compagnon(compagnon: Dictionary, ctx: Dictionary, index: int) -> Dictionary:
	var res_mult: float = float(ctx.get("resonance", 0.0))
	var academy_hp: int = int(ctx.get("academy_hp", 0))
	var academy_def: int = int(ctx.get("academy_def", 0))
	var academy_spd: int = int(ctx.get("academy_spd", 0))
	var form: Dictionary = ctx.get("formation", {})
	var crit_res: int = int(ctx.get("crit_resonance", 0))
	var pv: int = int(compagnon.get("pv", 30))
	var hp_actuel: int = int(compagnon.get("hp", pv))
	var max_hp: int = int(roundi(float(pv + academy_hp) * (1.0 + res_mult)))
	var atk_raw: int = int(compagnon.get("atk", 5)) + int(form.get("atk", 0))
	var atk: int = int(roundi(float(atk_raw) * (1.0 + res_mult) * TEAM_DAMAGE_FACTOR))
	var def: int = int(compagnon.get("def", 3)) + academy_def + int(form.get("def", 0))
	var spd: int = maxi(70, int(compagnon.get("vit", 50)) + academy_spd + int(form.get("spd", 0)))
	var crit: int = 10 + int(form.get("crit", 0)) + crit_res
	var stats := {
		"hp": max_hp, "atk": atk, "def": def, "spd": spd,
		"critRate": crit, "critDmg": 50, "res": 10, "acc": 10,
	}
	var skills: Array = [_skill_attaque()]
	var comp: String = str(compagnon.get("competence", ""))
	if not comp.is_empty():
		skills.append(_skill_speciale("comp" + str(index) + "_s", comp))
	var unit: Dictionary = UnitClass.make("C" + str(index + 1), str(compagnon.get("nom", "Compagnon")),
		to_engine(str(compagnon.get("element", "Neutre"))), stats, skills, true, false,
		str(compagnon.get("sprite", "")))
	unit["hp"] = mini(max_hp, maxi(1, hp_actuel) + academy_hp)
	return unit


## Familier de la tour (sans résonance, critique de base ; ses PV ne sont pas persistés).
static func make_familier(familier: Dictionary, ctx: Dictionary) -> Dictionary:
	var academy_hp: int = int(ctx.get("academy_hp", 0))
	var academy_def: int = int(ctx.get("academy_def", 0))
	var form: Dictionary = ctx.get("formation", {})
	var max_hp: int = maxi(1, int(familier.get("pv", 1))) + academy_hp
	var atk_raw: int = maxi(1, int(familier.get("atk", 1))) + int(form.get("atk", 0))
	var atk: int = int(roundi(float(atk_raw) * TEAM_DAMAGE_FACTOR))
	var def: int = maxi(0, int(familier.get("def", 0))) + academy_def
	var spd: int = maxi(75, 60 + int(familier.get("niveau", 1)) * 4)
	var stats := {
		"hp": max_hp, "atk": atk, "def": def, "spd": spd,
		"critRate": 10, "critDmg": 50, "res": 10, "acc": 10,
	}
	var skills: Array = [_skill_attaque()]
	var comp: String = str(familier.get("competence", ""))
	if not comp.is_empty():
		skills.append(_skill_speciale("fam_s", comp))
	var unit: Dictionary = UnitClass.make("familier", str(familier.get("nom", "Familier")),
		to_engine(str(familier.get("element", "Neutre"))), stats, skills, true, false,
		str(familier.get("sprite", "")))
	unit["hp"] = mini(max_hp, maxi(1, int(familier.get("pv", 1))))
	return unit


## Compétences d'un monstre du catalogue (port de SkillFactory.enemySkills, adapté :
## les compétences du catalogue Java ne sont pas modélisées dans le hub).
static func _skills(base: Dictionary) -> Array:
	var out: Array = []
	for sid in base.get("skills", []):
		var s: Dictionary = _catalog().skill(str(sid))
		if not s.is_empty():
			out.append(s)
	return out


## SkillFactory.basic / damage (ports : attaque de base et signature 1.8 x 3 coups).
static func _skill_attaque() -> Dictionary:
	return {"id": "tour_a", "name": "Attaque", "target": "ENEMY", "multiplier": 1.0, "hits": 1, "cooldown": 0}


static func _skill_speciale(id: String, nom: String) -> Dictionary:
	return {"id": id, "name": nom, "target": "ENEMY", "multiplier": 1.8, "hits": 3, "cooldown": 2}


static func _catalog() -> Variant:
	if _data == null:
		_data = DataClass.new()
		_data.load_from_directory()
	return _data
