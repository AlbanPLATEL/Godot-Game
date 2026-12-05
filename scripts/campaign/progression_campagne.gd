extends RefCounted
class_name ProgressionCampagne

## Progression de la campagne, port de Modele/PlayerCampagne.java (système B :
## étages par difficulté, secteurs, fragments de gravité, boss de tour) et de
## campagne/CampaignProgress.java (système A : planètes, niveaux, étoiles).
## La persistance vit dans profile.gd (champs campagne_*) ; ce script n'est qu'un
## accès. Adaptations documentées : estEtageTermine (le hub n'avait pas d'ensemble
## d'étages terminés, on dérive de etage_atteint) et le TODO Java de déblocage
## inter-planètes (toutes les planètes restent cliquables, comme dans le Java).

const ProfileScript := preload("res://scripts/profile.gd")
const CampagneData := preload("res://scripts/campaign/campagne_data.gd")

const ETAGE_BOSS_TOUR := 100          # PlayerCampagne / TourCentrale
const FRAGMENTS_REQUIS := 10          # Player.FRAGMENTS_BOSS_TOUR_REQUIS
const NB_NIVEAUX := 10                # PlanetData.NB_NIVEAUX
const DIFFICULTES_TOUTES := ["FACILE", "MOYEN", "DIFFICILE", "DEMONIAQUE", "CRUEL", "INFERNAL"]


static func _data() -> Dictionary:
	return ProfileScript._load()


static func _sauver(data: Dictionary) -> void:
	ProfileScript._save(data)


# ---------------------------------------------------------- système B (PlayerCampagne)


## PlayerCampagne.initialiserProgressionCampagne.
static func initialiser_progression_campagne() -> void:
	var data := _data()
	var modif := false
	if not data.has("etages_campagne"):
		data["etages_campagne"] = {}
		modif = true
	if not data.has("etoiles_campagne"):
		data["etoiles_campagne"] = {}
		modif = true
	if modif:
		_sauver(data)


## PlayerCampagne.initialiserFragmentsCampagne : reconstruit (idempotent) les
## secteurs à fragment de gravité depuis les boss d'étage terminés.
static func initialiser_fragments_campagne() -> void:
	var fragments: Array = []
	for d: String in DIFFICULTES_TOUTES:
		for e: Variant in etages_campagne_pour(d):
			var etage: int = int(e)
			if est_etage_boss_secteur_campagne(etage):
				var secteur := secteur_campagne_pour_etage(etage)
				if not fragments.has(secteur):
					fragments.append(secteur)
	var data := _data()
	data["secteurs_fragments_gravite"] = fragments
	_sauver(data)


## PlayerCampagne.normaliserDifficulteCampagne.
static func normaliser_difficulte(difficulte: String) -> String:
	var cle: String = str(difficulte).strip_edges().to_upper()
	return "MOYEN" if cle.is_empty() else cle


## Set<Integer> etagesCampagneTerminesParDifficulte.
static func etages_campagne_pour(difficulte: String) -> Array:
	initialiser_progression_campagne()
	var data := _data()
	var table: Dictionary = data.get("etages_campagne", {})
	var cle := normaliser_difficulte(difficulte)
	if not table.has(cle):
		table[cle] = []
		data["etages_campagne"] = table
		_sauver(data)
	var out: Array = table.get(cle, [])
	return out if out is Array else []


## Map<Integer,Integer> etoilesCampagneParDifficulte.
static func etoiles_campagne_pour(difficulte: String) -> Dictionary:
	initialiser_progression_campagne()
	var data := _data()
	var table: Dictionary = data.get("etoiles_campagne", {})
	var cle := normaliser_difficulte(difficulte)
	if not table.has(cle):
		table[cle] = {}
		data["etoiles_campagne"] = table
		_sauver(data)
	var out: Dictionary = table.get(cle, {})
	return out if out is Dictionary else {}


## PlayerCampagne.estEtageBossSecteurCampagne.
static func est_etage_boss_secteur_campagne(etage: int) -> bool:
	return int(etage) > 0 and int(etage) % 10 == 0


## PlayerCampagne.secteurCampagnePourEtage.
static func secteur_campagne_pour_etage(etage: int) -> int:
	return maxi(1, (int(etage) - 1) / 10 + 1)


## PlayerCampagne.estEtageCampagneTermine.
static func est_etage_campagne_termine(etage: int, difficulte: String) -> bool:
	return int(etage) > 0 and etages_campagne_pour(difficulte).has(int(etage))


## PlayerCampagne.estEtageCampagneDebloque.
static func est_etage_campagne_debloque(etage: int, difficulte: String) -> bool:
	if int(etage) <= 0 or not est_difficulte_campagne_debloquee(difficulte):
		return false
	return int(etage) == 1 or est_etage_campagne_termine(int(etage) - 1, difficulte)


## PlayerCampagne.getEtoilesCampagne.
static func get_etoiles_campagne(etage: int, difficulte: String) -> int:
	if int(etage) <= 0:
		return 0
	return int(etoiles_campagne_pour(difficulte).get(str(int(etage)), 0))


## PlayerCampagne.enregistrerResultatCampagne : étage terminé, meilleures étoiles
## conservées, fragment de gravité sur un boss de secteur.
static func enregistrer_resultat_campagne(etage: int, difficulte: String, etoiles: int) -> void:
	if int(etage) <= 0:
		return
	var cle := normaliser_difficulte(difficulte)
	var boss := est_etage_boss_secteur_campagne(int(etage))
	if boss:
		initialiser_fragments_campagne()
	var data := _data()
	var table: Dictionary = data.get("etages_campagne", {})
	var etages: Array = table.get(cle, []) if table.has(cle) else []
	if not etages.has(int(etage)):
		etages.append(int(etage))
	table[cle] = etages
	data["etages_campagne"] = table
	var table_etoiles: Dictionary = data.get("etoiles_campagne", {})
	var par_etage: Dictionary = table_etoiles.get(cle, {}) if table_etoiles.has(cle) else {}
	var valides := clampi(int(etoiles), 0, 3)
	var cle_etage := str(int(etage))
	if not par_etage.has(cle_etage) or int(par_etage.get(cle_etage, 0)) < valides:
		par_etage[cle_etage] = valides
	table_etoiles[cle] = par_etage
	data["etoiles_campagne"] = table_etoiles
	if boss:
		var frags: Array = data.get("secteurs_fragments_gravite", [])
		var secteur := secteur_campagne_pour_etage(int(etage))
		if not frags.has(secteur):
			frags.append(secteur)
		data["secteurs_fragments_gravite"] = frags
	_sauver(data)


## PlayerCampagne.aTermineCampagneDifficulte.
static func a_termine_campagne_difficulte(difficulte: String) -> bool:
	return est_etage_campagne_termine(ETAGE_BOSS_TOUR, difficulte)


## PlayerCampagne.ancienneConditionTourInfinieCampagneDebloquee.
static func ancienne_condition_tour_infinie_campagne_debloquee() -> bool:
	for d: String in DIFFICULTES_TOUTES:
		if a_termine_campagne_difficulte(d):
			return true
	return false


## PlayerCampagne.estDifficulteCampagneDebloquee.
static func est_difficulte_campagne_debloquee(difficulte: String) -> bool:
	var cle := normaliser_difficulte(difficulte)
	if cle == "FACILE" or cle == "MOYEN" or cle == "DIFFICILE":
		return true
	if cle == "DEMONIAQUE":
		return a_termine_campagne_difficulte("FACILE") and a_termine_campagne_difficulte("MOYEN") and a_termine_campagne_difficulte("DIFFICILE")
	if cle == "CRUEL":
		return a_termine_campagne_difficulte("DEMONIAQUE")
	if cle == "INFERNAL":
		return a_termine_campagne_difficulte("CRUEL")
	return false


## PlayerCampagne.estTourInfinieCampagneDebloquee.
static func est_tour_infinie_campagne_debloquee() -> bool:
	return est_boss_tour_campagne_vaincu()


## PlayerCampagne.getFragmentsGraviteCampagne.
static func get_fragments_gravite_campagne() -> int:
	initialiser_fragments_campagne()
	return int(_data().get("secteurs_fragments_gravite", []).size())


## PlayerCampagne.aTousLesFragmentsGraviteCampagne.
static func a_tous_les_fragments_gravite_campagne() -> bool:
	return get_fragments_gravite_campagne() >= FRAGMENTS_REQUIS


## PlayerCampagne.estBossTourCampagneVaincu.
static func est_boss_tour_campagne_vaincu() -> bool:
	return bool(_data().get("boss_tour_campagne_vaincu", false))


## PlayerCampagne.peutAffronterBossTourCampagne.
static func peut_affronter_boss_tour_campagne() -> bool:
	return a_tous_les_fragments_gravite_campagne() and not est_boss_tour_campagne_vaincu()


## PlayerCampagne.enregistrerVictoireBossTourCampagne.
static func enregistrer_victoire_boss_tour_campagne() -> void:
	var data := _data()
	data["boss_tour_campagne_vaincu"] = true
	_sauver(data)


## Player.getEtageMaxDebloque (adaptation : etage_atteint du hub).
static func get_etage_max_debloque() -> int:
	return maxi(2, int(ProfileScript._field("etage_atteint", 1)))


## Player.estEtageTermine : adaptation — le hub modélise la progression par
## etage_atteint (aucun ensemble d'étages terminés n'existait avant le portage).
static func est_etage_termine(etage: int) -> bool:
	return int(etage) > 0 and int(etage) <= int(ProfileScript._field("etage_atteint", 1))


## PlayerCampagne.estSecteurCampagneLibere.
static func est_secteur_campagne_libere(secteur: int) -> bool:
	if int(secteur) < 1:
		return false
	var boss := int(secteur) * 10
	if est_etage_termine(boss):
		return true
	for d: String in DIFFICULTES_TOUTES:
		if est_etage_campagne_termine(boss, d):
			return true
	return false


## PlayerCampagne.getSecteursMissionsCompagnons.
static func get_secteurs_missions_compagnons() -> Array:
	var secteurs: Array = []
	for s: int in range(1, 11):
		if s == 1 or est_secteur_campagne_libere(s) or est_secteur_campagne_libere(s - 1):
			secteurs.append(s)
	return secteurs


## Migration Java apresChargement : reconstruction des fragments et ancienne
## condition de déblocage de la Tour Infinie de campagne.
static func migrer() -> void:
	initialiser_progression_campagne()
	initialiser_fragments_campagne()
	if ancienne_condition_tour_infinie_campagne_debloquee():
		enregistrer_victoire_boss_tour_campagne()


# ---------------------------------------------------------- système A (CampaignProgress)


static func _planetes() -> Dictionary:
	var data := _data()
	if not data.has("campagne_planetes"):
		data["campagne_planetes"] = {}
		_sauver(data)
	var bloc: Dictionary = data.get("campagne_planetes", {})
	return bloc if bloc is Dictionary else {}


## CampaignProgress.niveauDebloque : plus haut niveau ouvert (1 toujours ouvert).
static func niveau_debloque(planete: int) -> int:
	var p := int(planete)
	var valeur := int(_planetes().get("unlocked", {}).get(str(p), 1))
	return clampi(valeur, 1, NB_NIVEAUX)


## CampaignProgress.etoiles(planete, niveau).
static func etoiles_planete_niveau(planete: int, niveau: int) -> int:
	var cle := str(int(planete)) + "_" + str(int(niveau))
	return int(_planetes().get("stars", {}).get(cle, 0))


## CampaignProgress.etoilesPlanete.
static func etoiles_planete(planete: int) -> int:
	var total := 0
	for n: int in range(1, NB_NIVEAUX + 1):
		total += etoiles_planete_niveau(int(planete), n)
	return total


## CampaignProgress.etoilesTotal.
static func etoiles_total() -> int:
	var total := 0
	for p: int in range(1, int(CampagneData.planet_count()) + 1):
		total += etoiles_planete(p)
	return total


## CampaignProgress.planeteTerminee.
static func planete_terminee(planete: int) -> bool:
	return bool(_planetes().get("completed", {}).get(str(int(planete)), false))


## CampaignProgress.terminerNiveau : meilleur score conservé, niveau suivant
## débloqué, planète marquée terminée à son 10e niveau.
static func terminer_niveau(planete: int, niveau: int, etoiles: int) -> void:
	var p := int(planete)
	var n := int(niveau)
	var e := clampi(int(etoiles), 0, CampagneData.ETOILES_PAR_NIVEAU)
	var data := _data()
	var bloc: Dictionary = data.get("campagne_planetes", {})
	if not bloc.has("unlocked"):
		bloc["unlocked"] = {}
	if not bloc.has("stars"):
		bloc["stars"] = {}
	if not bloc.has("completed"):
		bloc["completed"] = {}
	var unlocked: Dictionary = bloc.get("unlocked", {})
	var stars: Dictionary = bloc.get("stars", {})
	var completed: Dictionary = bloc.get("completed", {})
	var cle_niveau := str(p) + "_" + str(n)
	if e > int(stars.get(cle_niveau, 0)):
		stars[cle_niveau] = e
	if n < NB_NIVEAUX and n >= int(unlocked.get(str(p), 1)):
		unlocked[str(p)] = n + 1
	if n == NB_NIVEAUX:
		completed[str(p)] = true
	bloc["unlocked"] = unlocked
	bloc["stars"] = stars
	bloc["completed"] = completed
	data["campagne_planetes"] = bloc
	_sauver(data)


## CampaignProgress.appliquerResultat : une défaite ne change rien ; retourne
## les étoiles du combat (BattleResult.computeStars).
static func appliquer_resultat(planete: int, niveau: int, victory: bool, members: Array) -> int:
	if not victory:
		return 0
	var etoiles := CampagneData.compute_stars(members, true)
	terminer_niveau(int(planete), int(niveau), etoiles)
	return etoiles
