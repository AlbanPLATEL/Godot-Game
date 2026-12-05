extends RefCounted
class_name CampagneFlow

## Orchestration des combats de campagne : port de CombatModes.secteur (système B
## par secteurs/étages) et du flux CampaignScreen (système A par planètes).
## Équipe alliée : les 4 héros de team.json + jusqu'à 3 compagnons choisis + le
## familier actif (port d'AllyTeamBuilder via TourAllyBuilder, comme la Tour des
## Défis). Ennemis : CampagneWaveBuilder (monstres.json Java). Récompenses :
## CombatRewardsCampagne. Progression : ProgressionCampagne.

const BattleRunnerScript := preload("res://scripts/battle/battle_runner.gd")
const BattleDataScript := preload("res://scripts/battle/battle_data.gd")
const TourAllyBuilderScript := preload("res://scripts/buildings/tour_ally_builder.gd")
const WaveBuilderScript := preload("res://scripts/campaign/wave_builder_campagne.gd")
const CombatRewardsScript := preload("res://scripts/campaign/combat_rewards_campagne.gd")
const ProgressionScript := preload("res://scripts/campaign/progression_campagne.gd")
const ProfileScript := preload("res://scripts/profile.gd")
const CampagneData := preload("res://scripts/campaign/campagne_data.gd")

const MAX_COMPAGNONS := 3   # PreparationCombatScreen.maxCompagnons
const ETAGE_MAX := 100      # PreparationCombatScreen.ETAGE_MAX


## Contexte d'équipe (formation, résonance, académie) — même ctx que la Tour des Défis.
static func ctx(compagnons: Array) -> Dictionary:
	var form: Dictionary = TourAllyBuilderScript.formation_bonus(ProfileScript.get_formation())
	return {"resonance": TourAllyBuilderScript.resonance(compagnons),
		"crit_resonance": TourAllyBuilderScript.crit_resonance(compagnons),
		"formation": form,
		"academy_hp": 18 * ProfileScript.get_academie_level("defense_resistance"),
		"academy_def": 5 * ProfileScript.get_academie_level("defense_armure") \
			+ 3 * ProfileScript.get_academie_level("defense_resistance"),
		"academy_spd": 4 * ProfileScript.get_academie_level("strategie_vitesse")}


## Compagnons disponibles pour la préparation (port du filtre estDisponibleCombat
## d'AllyTeamBuilder.build : PV > 0, ni expedition ni entraînement).
static func compagnons_disponibles() -> Array:
	var dispo: Array = []
	for c: Dictionary in ProfileScript.get_compagnons():
		var nom: String = str(c.get("nom", ""))
		var hp: int = int(c.get("hp", int(c.get("pv", 0))))
		if hp <= 0:
			continue
		if ProfileScript.compagnon_en_expedition(nom) or ProfileScript.compagnon_en_entrainement(nom):
			continue
		dispo.append(c)
	dispo.sort_custom(_cmp_disponible)
	return dispo


static func _cmp_disponible(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("niveau", 1)) != int(vb.get("niveau", 1)):
		return int(va.get("niveau", 1)) > int(vb.get("niveau", 1))
	return str(va.get("nom", "")).naturalnocasecmp_to(str(vb.get("nom", ""))) < 0


## Familier actif (port de Player.getFamilierActif + filtre estVivant).
static func familier_actif() -> Dictionary:
	for f: Dictionary in ProfileScript.get_familiers():
		if bool(f.get("actif", false)) and int(f.get("pv", 0)) > 0:
			return f
	return {}


## Membres alliés (AllyTeamBuilder.build) : héros team.json, compagnons choisis,
## familier actif. Renvoie [{"unit", "compagnon_nom", "is_hero"}].
static func construire_membres(compagnons: Array) -> Array:
	var valides: Array = _compagnons_valides(compagnons)
	var ctx_dict: Dictionary = ctx(valides)
	var membres: Array = []
	var bd := BattleDataScript.new()
	bd.load_from_directory()
	var team: Array = bd.default_team()
	for i: int in range(mini(team.size(), 4)):
		var u: Dictionary = TourAllyBuilderScript.make_hero(str(team[i]), i, ctx_dict)
		if not u.is_empty():
			membres.append({"unit": u, "compagnon_nom": "", "is_hero": true})
	for i: int in range(valides.size()):
		var u2: Dictionary = TourAllyBuilderScript.make_compagnon(valides[i], ctx_dict, i)
		if not u2.is_empty():
			membres.append({"unit": u2, "compagnon_nom": str(valides[i].get("nom", "")), "is_hero": false})
	var fam: Dictionary = familier_actif()
	if not fam.is_empty():
		var uf: Dictionary = TourAllyBuilderScript.make_familier(fam, ctx_dict)
		if not uf.is_empty():
			membres.append({"unit": uf, "compagnon_nom": "", "is_hero": false})
	return membres


## Unités moteur des membres (pour BattleEngine).
static func unites_alliees(membres: Array) -> Array:
	var out: Array = []
	for m: Dictionary in membres:
		var u: Dictionary = m.get("unit", {})
		if not u.is_empty():
			out.append(u)
	return out


# ---------------------------------------------------------- système B (secteurs)


## CombatModes.secteur : moteur d'un étage de secteur (ou de donjon / tour via
## config). config = {} (secteur) ou ConfigurationRencontre
## {"titre", "etage_reference", "total_vagues", "ennemis_par_vague", "boss_final",
## "profil_special"}. Le combat est fini : toutes les vagues tiennent dans un
## seul moteur (le Java passe waves.waves() au BattleEngine).
static func nouveau_combat_secteur(etage: int, difficulte: String, compagnons: Array, seed: int,
		config: Dictionary = {}) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var waves := WaveBuilderScript.new(etage, difficulte, config, rng)
	var valides: Array = _compagnons_valides(compagnons)
	var membres := construire_membres(valides)
	var EngineClass := preload("res://scripts/battle/battle_engine.gd")
	var engine := EngineClass.new(unites_alliees(membres), waves.waves(), rng)
	return {"engine": engine, "waves": waves, "membres": membres, "rng": rng,
		"compagnons": valides, "etage": int(etage),
		"difficulte": CampagneData.normaliser_difficulte(difficulte)}


## Résolution auto d'un combat fini (port du onEnd de CombatModes.secteur) :
## victoire → récompenses + progression ; défaite → rien ; abandon → fled().
## Renvoie {"victory", "stars", "summary", "etage", "difficulte", "resultat"}.
static func resoudre_secteur(ctx_combat: Dictionary) -> Dictionary:
	var engine: Variant = ctx_combat.get("engine", null)
	var waves: Variant = ctx_combat.get("waves", null)
	var membres: Array = ctx_combat.get("membres", [])
	var rng: Variant = ctx_combat.get("rng", null)
	var compagnons: Array = ctx_combat.get("compagnons", [])
	var etage := int(ctx_combat.get("etage", 1))
	var difficulte: String = str(ctx_combat.get("difficulte", "MOYEN"))
	var vide := {"victory": false, "stars": {"etoiles": 0, "objectifs": []}, "summary": {},
		"etage": etage, "difficulte": difficulte}
	CombatRewardsScript.start()
	if engine == null or waves == null:
		return vide
	engine.run_to_end()
	var res: Dictionary = engine.result()
	if not bool(res.get("victory", false)):
		CombatRewardsScript.sector_defeat()
		var defeat := vide.duplicate()
		defeat["resultat"] = res
		return defeat
	var summary: Dictionary = CombatRewardsScript.sector_victory(compagnons, waves, membres, rng)
	
	var gagne := vide.duplicate()
	gagne["victory"] = true
	gagne["stars"] = summary.get("stars", {})
	gagne["summary"] = summary
	gagne["resultat"] = res
	return gagne


## CombatRewards.fled : fuite/abandon — PV reportés, sans récompense.
static func abandonner_secteur(ctx_combat: Dictionary) -> void:
	CombatRewardsScript.fled(ctx_combat.get("membres", []))


## EnchainementSecteur : chaîne automatique des 10 niveaux d'un secteur
## (EnchainementSecteur.niveau + Bilan). Chaque victoire enregistre sa progression.
static func enchainement_secteur(secteur: int, difficulte: String, compagnons: Array, seed: int) -> Dictionary:
	var reussis := 0
	var lignes: Array = []
	var tombe := 0
	for niveau: int in range(1, 11):
		var etage := CampagneData.etage_du_secteur(int(secteur), niveau)
		var ctx_combat := nouveau_combat_secteur(etage, difficulte, compagnons, seed + niveau)
		var res: Dictionary = resoudre_secteur(ctx_combat)
		if bool(res.get("victory", false)):
			reussis += 1
		else:
			tombe = niveau
			lignes.append("L'escouade est tombée au niveau " + str(niveau) + ".")
			break
	var termine := reussis >= 10
	var titre := ("SECTEUR " + str(secteur) + " TERMINÉ") if termine else "ENCHAÎNEMENT INTERROMPU"
	lignes.insert(0, str(reussis) + " / 10 niveaux réussis.")
	return {"titre": titre, "lignes": lignes, "reussis": reussis, "termine": termine,
		"secteur": int(secteur), "tombe": tombe}


# ---------------------------------------------------------- système A (planètes)


## Combat d'un niveau de planète (BattleRunner.new_battle_team). Le Java
## CampaignScreen lance BattleScreen(LevelRequest) avec DataRepository.newBattle :
## les 4 héros de team.json UNIQUEMENT (système A : aucun compagnon ni familier).
## Planète sans niveaux dédiés : repli planète 1 + scaling EXTRA_PLANET_SCALING.
static func nouveau_combat_planete(planete: int, niveau: int, seed: int) -> Variant:
	var bd := BattleDataScript.new()
	bd.load_from_directory()
	var runner := BattleRunnerScript.new()
	return runner.new_battle_team(int(planete), int(niveau), bd.default_team(), seed)


## CampaignProgress.appliquerResultat : défaite = rien ; victoire = étoiles +
## déblocage. members = engine.result()["members"]. Retourne les étoiles.
static func terminer_niveau_planete(planete: int, niveau: int, victory: bool, members: Array) -> int:
	return ProgressionScript.appliquer_resultat(int(planete), int(niveau), victory, members)


static func _compagnons_valides(compagnons: Array) -> Array:
	var valides: Array = []
	for c: Dictionary in compagnons:
		if c.is_empty():
			continue
		if int(c.get("hp", int(c.get("pv", 0)))) <= 0:
			continue
		valides.append(c)
	return valides
