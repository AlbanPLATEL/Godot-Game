extends RefCounted
class_name TourWaveBuilder

## Port exact de WaveBuilder (Tour sans fin : secteur 8, étage 80, difficulté DIFFICILE) :
## composition mémorisée par vague, boss tous les 10 étages, scaling infini, condense inutile
## (jamais plus de 4 ennemis), élément cyclé par secteur + vague (ElementMap.forWave).
## Adaptation documentée : le catalogue d'ennemis du secteur 8 reprend les monstres de
## monsters.json hors équipe, dans l'ordre du catalogue Java (chef à l'index 3, colosse 7).

const DataClass := preload("res://scripts/battle/battle_data.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")

const TOUR_ETAGE := 80
const TOUR_SECTEUR := 8
const TOUR_TIER_BONUS := 69            # étage 80, secteur pair : etage - 11
const TOUR_ADJ_HP := 1.65              # DifficulteCampagne.DIFFICILE
const TOUR_ADJ_ATK := 1.45
const TOUR_ADJ_DEF := 1.30
const TOUR_ADJ_SPD_BONUS := 16
const TOUR_MAX_INT := 2147483647

## Catalogue d'ennemis de la tour (adaptation, voir en-tête).
const TOUR_ENEMY_IDS := ["limon", "cendreux", "sporelet", "matriarche", "bourrasque", "aurelys", "noctis", "colosse", "cendrine"]
const TOUR_INDEX_CHEF := 3
const TOUR_INDEX_COLOSSE := 7

static var _data: Variant


## Construit la vague d'un étage : Array d'unités ennemies (ids "Ew{N}e{i}").
static func compose_wave(wave: int, seed: int, pv_mod: float, atk_mod: float) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var boss: bool = wave % 10 == 0
	var profiles: Array = [{"index": TOUR_INDEX_CHEF, "boss": true}] if boss else _compose(wave, rng)
	var totals := {}
	for p in profiles:
		var nm: String = _monster_name(int(p["index"]))
		totals[nm] = int(totals.get(nm, 0)) + 1
	var counters := {}
	var enemies: Array = []
	for i in range(profiles.size()):
		var p: Dictionary = profiles[i]
		var nm: String = _monster_name(int(p["index"]))
		var number: int = int(counters.get(nm, 0)) + 1
		counters[nm] = number
		var name: String = ("* " if bool(p["boss"]) else "") + nm \
			+ (" #" + str(number) if int(totals.get(nm, 0)) > 1 else "")
		enemies.append(_enemy(int(p["index"]), bool(p["boss"]), wave, rng, pv_mod, atk_mod,
			"Ew" + str(wave) + "e" + str(i), name))
	return enemies


## Port de WaveBuilder.compose (endless : niveau 10, palier = (vague-1)%5+1).
static func _compose(wave: int, rng: RandomNumberGenerator) -> Array:
	var n: int = mini(4, 1 + int(wave / 6.0))
	var tier: int = ((wave - 1) % 5) + 1
	var common: Array = [0, 1, 2]
	var special: Array = [4, 5, 6]                     # tier >= 2 && niveau >= 2 (toujours vrai)
	var uniques: Array = [TOUR_INDEX_CHEF]             # tier >= 3 && niveau >= 3 (toujours vrai)
	if tier >= 4:                                      # && niveau >= 5 (toujours vrai)
		uniques.append(TOUR_INDEX_COLOSSE)
	var type_count: int = 1 if n == 1 else (2 if (n == 2 and rng.randf() < 0.7) \
		else (1 if n == 2 else mini(3, 2 + rng.randi_range(0, 1))))
	var regular: Array = common + special + common     # les monstres de base restent plus fréquents
	_shuffle(regular, rng)
	var types: Array = []
	for t in regular:
		if types.find(t) < 0:
			types.append(int(t))
	types = types.slice(0, mini(type_count, types.size()))
	for idx in uniques:
		if types.size() > 1 and n >= 3 and rng.randf() < 0.45:
			types[types.size() - 1] = int(idx)
	var distinct: Array = []
	for t in types:
		if distinct.find(t) < 0:
			distinct.append(int(t))
	var counts: Array = []
	for i in range(distinct.size()):
		counts.append(0)
	for i in range(n):
		counts[i % distinct.size()] += 1
	for i in range(counts.size()):
		if uniques.has(distinct[i]) and int(counts[i]) > 1:
			counts[0] = int(counts[0]) + int(counts[i]) - 1
			counts[i] = 1
	var profiles: Array = []
	for i in range(counts.size()):
		for k in range(int(counts[i])):
			profiles.append({"index": int(distinct[i]), "boss": false})
	return profiles


## Port de Collections.shuffle(list, rnd).
static func _shuffle(liste: Array, rng: RandomNumberGenerator) -> void:
	for i in range(liste.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = liste[i]
		liste[i] = liste[j]
		liste[j] = tmp


static func _monster_name(index: int) -> String:
	var m: Dictionary = _catalog().monster(str(TOUR_ENEMY_IDS[index]))
	return str(m.get("name", "?"))


## Port de WaveBuilder.profile (zombie = false car secteur 8 pair).
static func _profile(index: int, boss: bool) -> Dictionary:
	var m: Dictionary = _catalog().monster(str(TOUR_ENEMY_IDS[index]))
	var bs: Dictionary = m.get("stats", {})
	var hp: float = float(int(bs.get("hp", 0)))
	var atk: float = float(int(bs.get("atk", 0)))
	var def: float = float(int(bs.get("def", 0)))
	if boss:
		hp *= 1.6
		atk *= 1.2
		def *= 1.2
	var defense: int = int(roundi(def if boss else def + int(float(TOUR_TIER_BONUS) / (2 if index >= TOUR_INDEX_CHEF else 3))))
	return {
		"name": str(m.get("name", "?")), "sprite": str(m.get("sprite", "")), "skills": m.get("skills", []),
		"hp_base": int(roundi(hp)) + TOUR_TIER_BONUS * 10,
		"hp_per_wave": int(roundi(hp * 0.19)),
		"atk_base": int(roundi(atk)) + TOUR_TIER_BONUS * 2,
		"atk_per_wave": maxi(2, int(roundi(atk * 0.21))),
		"defense": defense, "spd": int(bs.get("spd", 0)),
	}


## Port de WaveBuilder.enemy : ajustements DIFFICILE, scaling infini, facteurs finaux.
static func _enemy(index: int, boss: bool, wave: int, rng: RandomNumberGenerator,
		pv_mod: float, atk_mod: float, unit_id: String, unit_name: String) -> Dictionary:
	var p: Dictionary = _profile(index, boss)
	var hp: int
	var atk: int
	var def: int
	var spd: int
	if boss:
		hp = int(roundi(float(int(p["hp_base"]) + int(p["hp_per_wave"]) * (wave + 2) + TOUR_ETAGE * 14)))
		atk = int(roundi(float(int(p["atk_base"]) + int(p["atk_per_wave"]) * (wave + 2) + 10)))
		def = int(roundi(float(int(p["defense"]) + 6)))
		spd = int(p["spd"]) + 5
	else:
		hp = int(roundi(float(int(p["hp_base"]) + int(p["hp_per_wave"]) * wave)))
		atk = int(roundi(float(int(p["atk_base"]) + int(p["atk_per_wave"]) * wave)))
		def = int(p["defense"])
		spd = int(p["spd"]) + rng.randi_range(0, 14)
	hp = int(roundi(float(hp) * TOUR_ADJ_HP))
	atk = int(roundi(float(atk) * TOUR_ADJ_ATK))
	def = int(roundi(float(def) * TOUR_ADJ_DEF))
	spd = spd + TOUR_ADJ_SPD_BONUS
	hp = mini(int(float(TOUR_MAX_INT) / 4.0), int(float(hp) * (1.0 + 0.12 * (wave - 1)) * (2.5 if boss else 1.0)))
	atk = int(float(atk) * (1.0 + 0.06 * (wave - 1)))
	def = int(float(def) * (1.0 + 0.04 * (wave - 1)))
	var stats := {
		"hp": maxi(1, int(roundi(float(hp) * pv_mod))),
		"atk": maxi(1, int(roundi(float(atk) * 1.6 * atk_mod))),
		"def": def, "spd": spd,
		"critRate": 10, "critDmg": 50, "res": 20 if boss else 5, "acc": 10,
	}
	var skills: Array = []
	for sid in p.get("skills", []):
		var s: Dictionary = _catalog().skill(str(sid))
		if not s.is_empty():
			skills.append(s)
	return UnitClass.make(unit_id, unit_name, element_for_wave(TOUR_SECTEUR, wave), stats,
		skills, false, boss, str(p["sprite"]))


## ElementMap.forWave(secteur, vague) : cycle Feu, Vent, Eau, Terre, Lumière, Ténèbres, Chaos, Neutre.
static func element_for_wave(sector: int, wave: int) -> String:
	var r: int = (sector + wave - 1) % 8
	match r:
		0: return DataClass.ELEMENT_FIRE
		1: return DataClass.ELEMENT_WIND
		2, 3: return DataClass.ELEMENT_WATER
		4, 7: return DataClass.ELEMENT_LIGHT
		_: return DataClass.ELEMENT_DARK


static func _catalog() -> Variant:
	if _data == null:
		_data = DataClass.new()
		_data.load_from_directory()
	return _data
