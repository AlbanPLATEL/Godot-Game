extends RefCounted
class_name BattleRunner

## Fabrique de combats (portage de DataRepository.java) :
## charge monsters.json / skills.json / levels.json / team.json depuis res://assets/data/,
## cree les unites avec la mise a l'echelle des niveaux et renvoie un BattleEngine pret a jouer.
##
## Mise a l'echelle : hp et atk seulement (def, spd, critRate, critDmg, res, acc inchanges).
## Planete sans niveaux dedies : on reprend la planete 1 avec +50 % de HP/ATK par planete.
## Boss : ajoute a la derniere vague si moins de 4 ennemis, HP x2 (bossHpFactor).

const DataClass := preload("res://scripts/battle/battle_data.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")
const EngineClass := preload("res://scripts/battle/battle_engine.gd")

const EXTRA_PLANET_SCALING := 0.5

## Instance BattleData (type Variant : l'index des class_names n'est pas fiable dans cette session).
var data: Variant


func _init() -> void:
	data = DataClass.new()


func load_from_directory(dir_path: String = DataClass.DATA_PATH) -> bool:
	return data.load_from_directory(dir_path)


## Combat avec l'equipe par defaut de team.json. Retourne un BattleEngine (ou null si niveau inconnu).
func new_battle(planet_id: int, level: int, seed: int) -> Variant:
	return new_battle_team(planet_id, level, data.default_team(), seed)


## Combat avec une equipe donnee (jusqu'a 4 allies) + alliés supplémentaires
## (compagnons / familier de campagne, ids déjà uniques). Retourne un BattleEngine (ou null).
func new_battle_team(planet_id: int, level: int, team_ids: Array, seed: int, extra_allies: Array = []) -> Variant:
	if data.monsters.size() == 0:
		load_from_directory()
	var built: Dictionary = _build(planet_id, level, team_ids)
	if built.is_empty():
		return null
	for a: Dictionary in extra_allies:
		if not a.is_empty():
			built["allies"].append(a)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return EngineClass.new(built["allies"], built["waves"], rng)


## Simulation complete en mode auto : renvoie un resume detaille (victoire, etoiles, evenements,
## degats ennemis-vers-allies / ennemis-entre-eux, PV finaux, previsualisation de l'ordre).
func simulate(planet_id: int, level: int, seed: int) -> Dictionary:
	if data.monsters.size() == 0:
		load_from_directory()
	var built: Dictionary = _build(planet_id, level, data.default_team())
	if built.is_empty():
		return {"victory": false, "stars": 0, "error": "niveau inconnu"}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var engine := EngineClass.new(built["allies"], built["waves"], rng)
	var events: Array = engine.run_to_end()
	var res: Dictionary = engine.result()
	var e_to_a := 0
	var e_to_e := 0
	var deaths := 0
	for ev: Dictionary in events:
		var kind: String = str(ev.get("kind", ""))
		if kind == "unit_died":
			deaths += 1
		elif kind == "damage_dealt":
			var src: String = str(ev.get("source_id", ""))
			var tgt: String = str(ev.get("target_id", ""))
			if src.begins_with("E") and tgt.begins_with("A"):
				e_to_a += 1
			elif src.begins_with("E") and tgt.begins_with("E"):
				e_to_e += 1
	var ally_hp: Array = []
	for a: Dictionary in engine.allies:
		ally_hp.append({"id": str(a.get("id", "")), "hp": int(a.get("hp", 0)), "max_hp": UnitClass.max_hp(a)})
	var foe_hp: Array = []
	for e: Dictionary in engine.enemies:
		foe_hp.append({"id": str(e.get("id", "")), "hp": int(e.get("hp", 0))})
	return {"victory": res["victory"], "stars": res["stars"], "members": res["members"],
		"events": events.size(), "deaths": deaths, "turn_count": engine.turn_count,
		"wave_index": engine.wave_index, "e_to_a": e_to_a, "e_to_e": e_to_e,
		"ally_hp": ally_hp, "foe_hp": foe_hp, "preview": engine.preview_turn_order(EngineClass.PREVIEW_LENGTH)}


## Construit allies + waves avec le scaling ; renvoie {} si le niveau n'existe pas.
func _build(planet_id: int, level: int, team_ids: Array) -> Dictionary:
	var def: Dictionary = data.level_def(planet_id, level)
	if def.is_empty():
		push_error("Niveau inconnu : " + str(planet_id) + "-" + str(level))
		return {}
	var allies: Array = []
	for i: int in range(mini(int(team_ids.size()), 4)):
		allies.append(_make_unit(str(team_ids[i]), "A" + str(i + 1), true, false, 1.0, 1.0))
	var factor: float = pow(float(data.level_scaling), float(level - 1))
	if int(def.get("planet_id", 1)) != planet_id:
		factor *= 1.0 + EXTRA_PLANET_SCALING * float(planet_id - 1)
	var waves: Array = []
	var level_waves: Array = def.get("waves", [])
	for w: int in range(level_waves.size()):
		var wave_ids: Array = level_waves[w]
		var wave_enemies: Array = []
		for monster_id: Variant in wave_ids:
			wave_enemies.append(_make_unit(str(monster_id),
				"E" + str(w + 1) + "_" + str(wave_enemies.size() + 1), false, false, factor, 1.0, factor))
		var last: bool = w == level_waves.size() - 1
		var boss_id: String = str(def.get("boss", ""))
		if last and boss_id != "" and wave_enemies.size() < 4:
			wave_enemies.append(_make_unit(boss_id,
				"E" + str(w + 1) + "_" + str(wave_enemies.size() + 1), false, true, factor, float(data.boss_hp_factor), factor))
		waves.append(wave_enemies)
	return {"allies": allies, "waves": waves}


## Unite de compagnon allie (port de Compagnon -> Unite de combat) pour la Tour des Défis.
func make_compagnon_unit(compagnon: Dictionary, index: int) -> Dictionary:
	var stats := {
		"hp": int(compagnon.get("pv", 30)), "atk": int(compagnon.get("atk", 5)),
		"def": int(compagnon.get("def", 3)), "spd": int(compagnon.get("vit", 50)),
		"critRate": 10, "critDmg": 50, "res": 5, "acc": 100,
	}
	var skill := {"id": "c_atk", "name": "Attaque", "target": "ENEMY", "multiplier": 1.0, "hits": 1, "cooldown": 0}
	return UnitClass.make("C" + str(index + 1), str(compagnon.get("nom", "Compagnon")),
		str(compagnon.get("element", "Neutre")), stats, [skill], true, false,
		str(compagnon.get("sprite", "")))


## Unité héros (membre de team.json) pour les combats de tour : facteurs 1.0.
func make_hero_unit(team_id: String, index: int) -> Dictionary:
	if data.monsters.size() == 0:
		load_from_directory()
	return _make_unit(str(team_id), "A" + str(index + 1), true, false, 1.0, 1.0)


## Vague de la Tour des Défis / Tour Infinie (port exact de WaveBuilder + AllyTeamBuilder,
## délégué à scripts/buildings/tour_wave_builder.gd) : composition mémorisée par vague,
## boss tous les 10 étages, scaling infini, élément cyclé par secteur + vague.
## alliés : unités persistantes entre les vagues (PV conservés ; +10 % de PV entre vagues,
## port de healBetweenWavesPercent, appliqué par l'appelant).
## Renvoie un BattleEngine à une seule vague (ids ennemis "Ew{N}e{i}" pour le décompte
## des éliminations).
func new_battle_tour_wave(allies: Array, wave: int, seed: int, pv_mod: float, atk_mod: float) -> Variant:
	if data.monsters.size() == 0:
		load_from_directory()
	var Builder := preload("res://scripts/buildings/tour_wave_builder.gd")
	var enemies: Array = Builder.compose_wave(wave, seed, pv_mod, atk_mod)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 1
	return EngineClass.new(allies, [enemies], rng)


func _make_unit(monster_id: String, unit_id: String, ally: bool, boss: bool,
		factor: float, hp_extra: float, atk_factor: float = 1.0, def_factor: float = 1.0,
		spd_bonus: int = 0) -> Dictionary:
	var def: Dictionary = data.monster(monster_id)
	if def.is_empty():
		push_error("Monstre inconnu : " + monster_id)
		return {}
	var skill_list: Array = []
	for sid: Variant in def.get("skills", []):
		var s: Dictionary = data.skill(str(sid))
		if s.is_empty():
			push_error("Competence inconnue : " + str(sid))
			continue
		skill_list.append(s)
	var base_stats: Dictionary = def.get("stats", {})
	var scaled := {
		"hp": int(roundi(float(base_stats.get("hp", 0)) * factor * hp_extra)),
		"atk": int(roundi(float(base_stats.get("atk", 0)) * factor * atk_factor)),
		"def": int(roundi(float(base_stats.get("def", 0)) * def_factor)),
		"spd": int(base_stats.get("spd", 0)) + spd_bonus,
		"critRate": int(base_stats.get("critRate", 0)),
		"critDmg": int(base_stats.get("critDmg", 0)),
		"res": int(base_stats.get("res", 0)),
		"acc": int(base_stats.get("acc", 0)),
	}
	return UnitClass.make(unit_id, str(def.get("name", monster_id)), str(def.get("element", "")),
		scaled, skill_list, ally, boss, str(def.get("sprite", "")))
