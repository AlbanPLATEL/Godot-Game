extends RefCounted
class_name CampagneWaveBuilder

## Composition des vagues ennemies d'un combat d'étage (campagne par secteur,
## donjons, tours), port de battle/bridge/WaveBuilder.java : nombre de vagues,
## ennemis par vague, boss, difficulté et montée en puissance. Le moteur n'affiche
## que 4 ennemis : une vague plus fournie est condensée (PV et ATK proportionnels).
## Configurations spéciales : tour infinie/défis via "profil_special" ; le boss de
## tour (Gardien du vide) exige en plus "boss_final": true et "total_vagues": 1
## (isBossWave d'un config non vide lit bossFinal).

const MonstreCatalog := preload("res://scripts/campaign/monstre_catalog.gd")
const CampagneData := preload("res://scripts/campaign/campagne_data.gd")
const SkillFactoryCampagne := preload("res://scripts/campaign/skill_factory_campagne.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")

## Profils spéciaux (WaveBuilder.PROFIL_*).
const PROFIL_TOUR_INFINIE := "TOUR_INFINIE"
const PROFIL_TOUR_DEFIS := "TOUR_DEFIS"
const PROFIL_BOSS_TOUR := "BOSS_TOUR_ANTIGRAVITE"

const MAX_ENEMIES := 4  # WaveBuilder.MAX_ENEMIES

## AllyTeamBuilder.TEAM_DAMAGE_FACTOR : facteur ATK d'un ennemi condensé.
const TEAM_DAMAGE_FACTOR := 1.6

## ModificateurDefi : [facteur PV, facteur ATK] (Java : facteurPv, facteurAtk).
const MODIFICATEURS := [
	{"nom": "ENNEMIS_ENRAGES", "libelle": "Ennemis enragés", "type": "Malus", "pv": 1.0, "atk": 1.3,
		"description": "Les ennemis attaquent plus fort."},
	{"nom": "ENNEMIS_BLINDES", "libelle": "Ennemis blindés", "type": "Malus", "pv": 1.33, "atk": 1.0,
		"description": "Les ennemis ont beaucoup plus de PV."},
	{"nom": "ENNEMIS_AFFAIBLIS", "libelle": "Ennemis affaiblis", "type": "Bonus", "pv": 1.0, "atk": 0.75,
		"description": "Les ennemis attaquent moins fort."},
	{"nom": "ENNEMIS_FRAGILES", "libelle": "Ennemis fragiles", "type": "Bonus", "pv": 0.75, "atk": 1.0,
		"description": "Les ennemis ont moins de PV."},
]

var etage: int
var difficulte_nom: String
var config: Dictionary           # ConfigurationRencontre vide si aucune
var rng: RandomNumberGenerator
var total_waves: int
var compositions: Dictionary = {} # memo : vague -> Array de profils
var modifiers: Dictionary = {}    # memo : vague -> modificateur de défi


## WaveBuilder(etage, difficulte, config, rng).
func _init(etage_ref: int, difficulte: String, config_dict: Dictionary, generateur: RandomNumberGenerator) -> void:
	etage = int(etage_ref)
	difficulte_nom = CampagneData.normaliser_difficulte(difficulte)
	config = config_dict if config_dict != null else {}
	rng = generateur
	if is_endless():
		total_waves = 0
	elif not config.is_empty():
		total_waves = maxi(1, int(config.get("total_vagues", 5)))
	else:
		total_waves = 5


## Tour sans fin ou tour des défis : vagues infinies (le Java appelle wave(n) par étage).
func is_endless() -> bool:
	if config.is_empty():
		return false
	var profil: String = str(config.get("profil_special", "")).to_upper()
	return profil == PROFIL_TOUR_INFINIE or profil == PROFIL_TOUR_DEFIS


func is_defis() -> bool:
	return not config.is_empty() and str(config.get("profil_special", "")).to_upper() == PROFIL_TOUR_DEFIS


func is_tower_boss() -> bool:
	return not config.is_empty() and str(config.get("profil_special", "")).to_upper() == PROFIL_BOSS_TOUR


## ConfigurationRencontre.etageReference().
func reference_floor() -> int:
	return int(config.get("etage_reference", etage)) if not config.is_empty() else etage


func sector() -> int:
	return maxi(1, (int(reference_floor()) - 1) / 10 + 1)


func local_level() -> int:
	return posmod(int(reference_floor()) - 1, 10) + 1


func zombie_sector() -> bool:
	return sector() % 2 == 1


func is_boss_wave(wave: int) -> bool:
	if is_endless():
		return int(wave) % 10 == 0
	if not config.is_empty():
		return bool(config.get("boss_final", false)) and int(wave) == total_waves
	return local_level() == 10 and int(wave) == 5


func enemy_count(wave: int) -> int:
	var w: int = int(wave)
	if is_endless():
		return 1 if is_boss_wave(w) else mini(4, 1 + w / 6)
	if not config.is_empty() and config.has("ennemis_par_vague"):
		var par_vague: Array = config.get("ennemis_par_vague", [])
		if w >= 1 and w <= par_vague.size():
			return maxi(1, int(par_vague[w - 1]))
	return 1 if is_boss_wave(w) else w


## Toutes les vagues d'un combat fini : Array de Array d'unités ennemies.
func waves() -> Array:
	if is_endless():
		push_error("Tour sans fin : construire chaque vague avec wave(n)")
		return []
	var liste: Array = []
	for w: int in range(1, total_waves + 1):
		liste.append(wave(w))
	return liste


## Modificateur de défi d'une vague (vide hors tour des défis).
func modifier(wave: int) -> Dictionary:
	return modifiers.get(int(wave), {})


## Vague n : profils condensés à MAX_ENEMIES unités moteur.
func wave(wave_num: int) -> Array:
	var w: int = int(wave_num)
	var boss: bool = is_boss_wave(w)
	var mod: Dictionary = {}
	if is_defis():
		mod = MODIFICATEURS[rng.randi_range(0, MODIFICATEURS.size() - 1)]
		modifiers[w] = mod
	var composition: Array = composition(w)
	var n: int = composition.size()
	var condense: float = 1.0 if n <= MAX_ENEMIES else float(n) / float(MAX_ENEMIES)
	var shown: int = mini(n, MAX_ENEMIES)
	var totaux: Dictionary = {}
	for p: Dictionary in composition:
		var nom: String = str(p.get("name", ""))
		totaux[nom] = int(totaux.get(nom, 0)) + 1
	var compteurs: Dictionary = {}
	var ennemis: Array = []
	for i: int in range(shown):
		var p: Dictionary = composition[i]
		var nom2: String = str(p.get("name", ""))
		var numero: int = int(compteurs.get(nom2, 0)) + 1
		compteurs[nom2] = numero
		var affiche: String = ("* " if boss else "") + nom2 + (" #" + str(numero) if int(totaux.get(nom2, 0)) > 1 else "")
		ennemis.append(enemy("w" + str(w) + "e" + str(i), affiche, p, w, boss, condense, mod))
	return ennemis


## Unité moteur d'un ennemi — WaveBuilder.enemy.
func enemy(id: String, name: String, p: Dictionary, wave: int, boss: bool, condense: float, mod: Dictionary) -> Dictionary:
	var w: int = int(wave)
	var hp: int
	var atk: int
	var def: int
	var spd: int
	if boss:
		hp = CampagneData.ajuster_hp(difficulte_nom,
			int(p.get("hp_base", 0)) + int(p.get("hp_per_wave", 0)) * (w + 2) + etage * 14)
		atk = CampagneData.ajuster_attaque(difficulte_nom,
			int(p.get("atk_base", 0)) + int(p.get("atk_per_wave", 0)) * (w + 2) + 10)
		def = CampagneData.ajuster_defense(difficulte_nom, int(p.get("def", 0)) + 6)
		spd = CampagneData.ajuster_vitesse(difficulte_nom, int(p.get("spd", 0)) + 5)
	else:
		hp = CampagneData.ajuster_hp(difficulte_nom,
			int(p.get("hp_base", 0)) + int(p.get("hp_per_wave", 0)) * w)
		atk = CampagneData.ajuster_attaque(difficulte_nom,
			int(p.get("atk_base", 0)) + int(p.get("atk_per_wave", 0)) * w)
		def = CampagneData.ajuster_defense(difficulte_nom, int(p.get("def", 0)))
		spd = CampagneData.ajuster_vitesse(difficulte_nom, int(p.get("spd", 0)) + rng.randi_range(0, 14))
	if is_endless():
		hp = mini(2147483647 / 4, int(round(float(hp) * (1.0 + 0.12 * float(w - 1)) * (2.5 if boss else 1.0))))
		atk = int(round(float(atk) * (1.0 + 0.06 * float(w - 1))))
		def = int(round(float(def) * (1.0 + 0.04 * float(w - 1))))
	var hp_factor: float = condense
	var atk_factor: float = condense * TEAM_DAMAGE_FACTOR
	if not mod.is_empty():
		hp_factor *= float(mod.get("pv", 1.0))
		atk_factor *= float(mod.get("atk", 1.0))
	var element: String = CampagneData.element_pour_vague(sector(), w)
	var monstre: Dictionary = {"nom": str(p.get("name", "")), "sprite": str(p.get("sprite", "")),
		"competence": str(p.get("skill", "")), "traits": p.get("traits", [])}
	var stats := {
		"hp": maxi(1, int(round(float(hp) * hp_factor))),
		"atk": maxi(1, int(round(float(atk) * atk_factor))),
		"def": def, "spd": spd,
		"critRate": 10, "critDmg": 50, "res": 20 if boss else 5, "acc": 10,
	}
	var sprite: String = MonstreCatalog.sprite_path(str(p.get("sprite", "")))
	return UnitClass.make(id, name, element, stats,
		SkillFactoryCampagne.enemy_skills(id, monstre, element, w, boss), false, boss, sprite)


## Profils d'une vague (mémoïsé) — WaveBuilder.compose.
func composition(wave: int) -> Array:
	var w: int = int(wave)
	if compositions.has(w):
		return compositions[w]
	var profils: Array = _compose(w)
	compositions[w] = profils
	return profils


func _compose(wave: int) -> Array:
	var profils: Array = []
	if is_tower_boss():
		profils.append({"name": "Gardien du vide", "sprite": "/Boss/boss_10_the_void.png",
			"skill": "Singularité écrasante", "traits": [], "hp_base": 5400, "hp_per_wave": 0,
			"atk_base": 320, "atk_per_wave": 0, "def": 120, "spd": 105, "boss": true})
		return profils
	if is_boss_wave(wave):
		profils.append(_profile(MonstreCatalog.INDEX_CHEF, true))
		return profils
	var n: int = enemy_count(wave)
	var tier: int = ((int(wave) - 1) % 5 + 1) if is_endless() else int(wave)
	var level: int = 10 if is_endless() else local_level()
	var common: Array = [0, 1, 2]
	var special: Array = [4, 5, 6] if (tier >= 2 and level >= 2) else []
	var uniques: Array = []
	if tier >= 3 and level >= 3:
		uniques.append(MonstreCatalog.INDEX_CHEF)
	if tier >= 4 and level >= 5:
		uniques.append(MonstreCatalog.INDEX_COLOSSE)
	var type_count := 1
	if n == 2:
		type_count = 2 if rng.randf() < 0.7 else 1
	elif n >= 3:
		type_count = mini(3, 2 + rng.randi_range(0, 1))
	var regular: Array = common.duplicate()
	regular.append_array(special)
	regular.append_array(common)
	_shuffle(regular)
	var types: Array = _distinct(regular)
	types = types.slice(0, mini(type_count, types.size()))
	for idx: Variant in uniques:
		if types.size() > 1 and n >= 3 and rng.randf() < 0.45:
			types[types.size() - 1] = int(idx)
	var distinct: Array = _distinct(types)
	var counts: Array = []
	for i: int in range(distinct.size()):
		counts.append(0)
	for i: int in range(n):
		counts[posmod(i, distinct.size())] += 1
	for i: int in range(counts.size()):
		if uniques.has(distinct[i]) and int(counts[i]) > 1:
			counts[0] = int(counts[0]) + int(counts[i]) - 1
			counts[i] = 1
	for i: int in range(counts.size()):
		for k: int in range(int(counts[i])):
			profils.append(_profile(int(distinct[i]), false))
	return profils


## Profil d'ennemi (WaveBuilder.Profile.asMonster) — les stats sont celles du
## monstre.json Java pour (secteur, index), majorées de l'étage et du boss.
func _profile(index: int, boss: bool) -> Dictionary:
	var zombie: bool = zombie_sector()
	var tier_bonus: int = maxi(0, etage - 1) if zombie else maxi(0, etage - 11)
	var m: Dictionary = MonstreCatalog.monster(sector(), int(index))
	var hp: float = float(int(m.get("pv", 0)))
	var atk: float = float(int(m.get("attaque", 0)))
	var def: float = float(int(m.get("defense", 0)))
	if boss:
		hp *= 1.6
		atk *= 1.2
		def *= 1.2
	var defense: int
	if boss:
		defense = int(round(def))
	else:
		var diviseur: int = 2 if int(index) >= MonstreCatalog.INDEX_CHEF else 3
		defense = int(round(def + float(int(tier_bonus / diviseur))))
	return {
		"name": str(m.get("nom", "")), "sprite": str(m.get("sprite", "")),
		"skill": str(m.get("competence", "")), "traits": m.get("traits", []),
		"hp_base": int(round(hp)) + tier_bonus * (9 if zombie else 10),
		"hp_per_wave": int(round(hp * 0.19)),
		"atk_base": int(round(atk)) + tier_bonus * 2,
		"atk_per_wave": maxi(2, int(round(atk * 0.21))),
		"def": defense, "spd": int(m.get("vitesse", 0)), "boss": boss,
	}


## XP totale de victoire — WaveBuilder.victoryExperience.
func victory_experience() -> int:
	var total := 0
	for w: int in range(1, total_waves + 1):
		for p: Dictionary in composition(w):
			var xp: int = maxi(18, int(int(p.get("hp_base", 0)) / 8
				+ int(p.get("atk_base", 0)) / 2 + etage * 6 + w * 10))
			if is_boss_wave(w):
				xp += 60
			total += xp
	return total


func _shuffle(liste: Array) -> void:
	for i: int in range(liste.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = liste[i]
		liste[i] = liste[j]
		liste[j] = tmp


func _distinct(liste: Array) -> Array:
	var out: Array = []
	for v: Variant in liste:
		if not out.has(v):
			out.append(v)
	return out
