extends RefCounted
class_name CampagneData

## Données et constantes de la campagne, portées de :
##  - campagne/PlanetData.java + assets/data/campaign.json (14 planètes, 2 pages)
##  - campagne/CampaignProgress.java (constantes de progression)
##  - Modele/CampagneEtoiles.java (étages par secteur)
##  - battle/BattleResult.java (étoiles d'un combat)
##  - battle/bridge/ElementMap.java (élément des ennemis par vague)
##  - Modele/DifficulteCampagne.java (6 paliers de difficulté)
##
## Couche données pure : aucune épargne, aucune UI. La persistance campagne
## vit dans profile.gd (voir ProgressionCampagne).

const DATA_PATH := "res://assets/data/campaign.json"

const NB_PLANETES := 14            # CampaignProgress.NB_PLANETES
const NB_NIVEAUX := 10             # PlanetData.NB_NIVEAUX
const ETOILES_PAR_NIVEAU := 3      # PlanetData.ETOILES_PAR_NIVEAU
const ETOILES_MAX_PLANETE := 30    # PlanetData.ETOILES_MAX
const ETOILES_TOTAL_MAX := 420     # CampaignProgress.ETOILES_TOTAL_MAX
const SECTEURS_TOTAL := 10         # CampagneEtoiles.SECTEURS_TOTAL
const NIVEAUX_PAR_SECTEUR := 10    # CampagneEtoiles.NIVEAUX_PAR_SECTEUR
const ETAGE_BOSS_TOUR := 100       # CampagneEtoiles.ETAGE_BOSS_TOUR
const ETAGE_MAX := 100             # PreparationCombatScreen.ETAGE_MAX

# ------------------------------------------------------------------ campagne.json

static var _planets: Array = []
static var _pages: Array = []
static var _background: String = ""


static func _ensure() -> void:
	if not _planets.is_empty():
		return
	if not FileAccess.file_exists(DATA_PATH):
		return
	var file: FileAccess = FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_background = str(parsed.get("background", ""))
	_pages = []
	for p: Variant in parsed.get("pages", []):
		var d: Dictionary = p
		_pages.append({"title": str(d.get("title", ""))})
	_planets = []
	for p: Variant in parsed.get("planets", []):
		var d: Dictionary = p
		var levels: Array = []
		for lv: Variant in d.get("levels", []):
			var pt: Array = lv
			if pt.size() >= 2:
				levels.append([float(pt[0]), float(pt[1])])
		_planets.append({
			"id": int(d.get("id", 0)),
			"name": str(d.get("name", "")),
			"page": int(d.get("page", 1)),
			"x": float(d.get("x", 0.0)),
			"y": float(d.get("y", 0.0)),
			"radius": float(d.get("radius", 44.0)),
			"color": str(d.get("color", "FFFFFF")),
			"ring": bool(d.get("ring", false)),
			"levels": levels,
			"image": str(d.get("image", "")),
		})


## Chemin du fond d'écran de la carte (Java "resources/..." -> Godot "res://assets/resources/...").
static func background_path() -> String:
	_ensure()
	return _java_vers_godot(_background)


static func pages() -> Array:
	_ensure()
	return _pages


static func planet_count() -> int:
	_ensure()
	return _planets.size()


static func planets() -> Array:
	_ensure()
	return _planets


static func planet(id: int) -> Dictionary:
	_ensure()
	for p: Dictionary in _planets:
		if int(p.get("id", 0)) == id:
			return p
	return {}


static func planets_of_page(page: int) -> Array:
	_ensure()
	var out: Array = []
	for p: Dictionary in _planets:
		if int(p.get("page", 1)) == page:
			out.append(p)
	return out


static func planet_image_path(planet_data: Dictionary) -> String:
	return _java_vers_godot(str(planet_data.get("image", "")))


## Niveau d'une planète débloqué le plus bas (1..10) : 1 si verrouillée.
static func premier_niveau_debloque(planet_id: int, planeta_debloquee: bool) -> int:
	return 1 if planeta_debloquee else 0


static func _java_vers_godot(chemin: String) -> String:
	var c: String = str(chemin)
	if c.is_empty():
		return ""
	return c.replace("resources/", "res://assets/resources/")


# ------------------------------------------------------------------ étages / secteurs

## Secteur (1..10) contenant un étage de 1..100 — CampagneEtoiles.secteurPourEtage.
static func secteur_pour_etage(etage: int) -> int:
	var e: int = maxi(1, int(etage))
	return (e - 1) / NIVEAUX_PAR_SECTEUR + 1


## Niveau dans le secteur (1..10) — CampagneEtoiles.niveauDansSecteur.
static func niveau_dans_secteur(etage: int) -> int:
	var e: int = maxi(1, int(etage))
	return posmod(e - 1, NIVEAUX_PAR_SECTEUR) + 1


## Étage global d'un (secteur, niveau) — EnchainementSecteur : (secteur-1)*10 + niveau.
static func etage_du_secteur(secteur: int, niveau: int) -> int:
	return (maxi(1, int(secteur)) - 1) * NIVEAUX_PAR_SECTEUR + maxi(1, int(niveau))


# ------------------------------------------------------------------ étoiles (BattleResult.computeStars)

## Étoiles d'un combat : 0 défaite, 1 victoire avec mort, 2 avec un allié à moitié PV ou moins,
## 3 si toute l'équipe finit au-dessus de 50 % PV. `members` : Array de
## {"hp": int, "max_hp": int} (le BattleEngine.result() fournit exactement cela).
static func compute_stars(members: Array, victory: bool) -> int:
	if not victory:
		return 0
	if members.is_empty():
		return 1
	var morts: int = 0
	var tous_dessus_moitie: bool = true
	for m: Dictionary in members:
		var hp: int = int(m.get("hp", 0))
		var max_hp: int = int(m.get("max_hp", 0))
		if max_hp <= 0:
			max_hp = UnitClass.max_hp(m)
		if hp <= 0:
			morts += 1
		if max_hp <= 0 or hp * 2 <= max_hp:
			tous_dessus_moitie = false
	if morts > 0:
		return 1
	if not tous_dessus_moitie:
		return 2
	return 3


# ------------------------------------------------------------------ éléments (ElementMap)

const BattleData := preload("res://scripts/battle/battle_data.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")


## Normalise un nom d'élément (accents pliés, minuscules) — ElementMap.normalize.
static func normaliser_element(nom: String) -> String:
	var s: String = str(nom).strip_edges().to_lower()
	s = s.replace("é", "e").replace("è", "e").replace("ê", "e").replace("ë", "e")
	s = s.replace("à", "a").replace("â", "a").replace("ä", "a")
	s = s.replace("î", "i").replace("ï", "i")
	s = s.replace("ô", "o").replace("ö", "o")
	s = s.replace("ù", "u").replace("û", "u").replace("ü", "u")
	s = s.replace("ç", "c")
	s = s.replace("œ", "oe")
	return s


## Élément du moteur pour un nom du vieux modèle (Terre/Chaos/Neutre mappés) — ElementMap.toEngine.
static func element_moteur(nom: String) -> String:
	var cle: String = normaliser_element(nom)
	if cle == "terre":
		return BattleData.ELEMENT_WATER
	if cle == "chaos":
		return BattleData.ELEMENT_DARK
	if cle == "neutre":
		return BattleData.ELEMENT_LIGHT
	if cle == "feu":
		return BattleData.ELEMENT_FIRE
	if cle == "eau":
		return BattleData.ELEMENT_WATER
	if cle == "vent":
		return BattleData.ELEMENT_WIND
	if cle == "lumiere":
		return BattleData.ELEMENT_LIGHT
	if cle == "tenebres":
		return BattleData.ELEMENT_DARK
	return BattleData.ELEMENT_LIGHT


## Élément ennemi d'une vague — ElementMap.forWave : cycle de 8 sur (secteur + vague - 1).
## 0→FEU, 1→VENT, 2-3→EAU, 4 et 7→LUMIÈRE, 5-6→TÉNÈBRES.
static func element_pour_vague(secteur: int, vague: int) -> String:
	var r: int = posmod(int(secteur) + int(vague) - 1, 8)
	match r:
		0: return BattleData.ELEMENT_FIRE
		1: return BattleData.ELEMENT_WIND
		2, 3: return BattleData.ELEMENT_WATER
		4, 7: return BattleData.ELEMENT_LIGHT
		_: return BattleData.ELEMENT_DARK


# ------------------------------------------------------------------ étoiles (CampagneEtoiles)

## Objectifs d'un combat de secteur — CampagneEtoiles.objectifs (style Summoners War :
## 1 étoile pour la victoire, 1 si au moins la moitié de l'équipe survit, 1 si tous
## survivent). Le premier objectif est toujours réussi : evaluer n'est appelé que
## sur une victoire (BattleResult.computeStars gère la défaite à 0 étoiles).
static func objectifs_campagne() -> Array:
	return ["Remporter le combat.", "Au moins la moitié de l'équipe est en vie.", "Toute l'équipe est en vie."]


## Étoiles par objectif — CampagneEtoiles.evaluer(etage, statistiques). L'étage n'entre
## dans aucune condition du Java ; allies_total / allies_vivants suffisent.
static func evaluer_objectifs(allies_total: int, allies_vivants: int) -> Dictionary:
	var moitie: bool = allies_total > 0 and allies_vivants * 2 >= allies_total
	var intact: bool = allies_total > 0 and allies_vivants >= allies_total
	var resultats: Array = [
		{"description": "Remporter le combat.", "reussi": true},
		{"description": "Au moins la moitié de l'équipe est en vie.", "reussi": moitie},
		{"description": "Toute l'équipe est en vie.", "reussi": intact},
	]
	var etoiles := 0
	for r: Dictionary in resultats:
		if bool(r.get("reussi", false)):
			etoiles += 1
	return {"etoiles": etoiles, "resultats": resultats}


# ------------------------------------------------------------------ difficulté (DifficulteCampagne)

## FACILE / MOYEN / DIFFICILE / DEMONIAQUE / CRUEL / INFERNAL :
## [multiplicateur PV, multiplicateur ATK, multiplicateur DEF, bonus vitesse, bonus niveau].
const DIFFICULTES := [
	{"nom": "FACILE", "libelle": "Facile", "hp": 0.82, "atk": 0.85, "def": 0.90, "vitesse": 0, "niveau": 0},
	{"nom": "MOYEN", "libelle": "Moyen", "hp": 1.0, "atk": 1.0, "def": 1.0, "vitesse": 0, "niveau": 0},
	{"nom": "DIFFICILE", "libelle": "Difficile", "hp": 1.65, "atk": 1.45, "def": 1.30, "vitesse": 16, "niveau": 4},
	{"nom": "DEMONIAQUE", "libelle": "Démoniaque", "hp": 2.15, "atk": 1.85, "def": 1.55, "vitesse": 28, "niveau": 9},
	{"nom": "CRUEL", "libelle": "Cruel", "hp": 2.75, "atk": 2.20, "def": 1.85, "vitesse": 42, "niveau": 15},
	{"nom": "INFERNAL", "libelle": "Infernal", "hp": 3.45, "atk": 2.70, "def": 2.15, "vitesse": 58, "niveau": 22},
]


static func difficultes() -> Array:
	return DIFFICULTES


## Palier par nom (insensible à la casse) ; inconnu -> MOYEN.
static func difficulte(nom: String) -> Dictionary:
	var cle: String = str(nom).strip_edges().to_upper()
	for d: Dictionary in DIFFICULTES:
		if str(d.get("nom", "")) == cle:
			return d
	return DIFFICULTES[1]


## Libellé affichable d'un palier ; inconnu -> "Moyen".
static func libelle_difficulte(nom: String) -> String:
	return str(difficulte(nom).get("libelle", "Moyen"))


## DifficulteCampagne.fromLabel : vide/null -> MOYEN, sinon trim + majuscules.
static func normaliser_difficulte(nom: String) -> String:
	var cle: String = str(nom).strip_edges().to_upper()
	if cle.is_empty():
		return "MOYEN"
	return cle


## DifficulteCampagne.estDifficulteDeBase() : FACILE / MOYEN / DIFFICILE.
static func est_difficulte_de_base(nom: String) -> bool:
	var cle: String = str(nom).strip_edges().to_upper()
	return cle == "FACILE" or cle == "MOYEN" or cle == "DIFFICILE"


static func ajuster_hp(nom: String, valeur: int) -> int:
	return maxi(1, int(round(float(int(valeur)) * float(difficulte(nom).get("hp", 1.0)))))


static func ajuster_attaque(nom: String, valeur: int) -> int:
	return maxi(1, int(round(float(int(valeur)) * float(difficulte(nom).get("atk", 1.0)))))


static func ajuster_defense(nom: String, valeur: int) -> int:
	return maxi(0, int(round(float(int(valeur)) * float(difficulte(nom).get("def", 1.0)))))


static func ajuster_vitesse(nom: String, valeur: int) -> int:
	return maxi(1, int(valeur) + int(difficulte(nom).get("vitesse", 0)))


static func ajuster_niveau(nom: String, valeur: int) -> int:
	return maxi(1, int(valeur) + int(difficulte(nom).get("niveau", 0)))
