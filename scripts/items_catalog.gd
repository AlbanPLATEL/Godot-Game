extends RefCounted
class_name ItemsCatalog

## Catalogue des objets du jeu (assets/data/items.json) :
## lookup par id ou par nom, prix, rareté, description, chemin d'icône.

const ITEMS_PATH := "res://assets/data/items.json"
const ICON_BASE := "res://assets/resources"

## Les 10 runes élémentaires (port de RuneElementaire.java). Prix de vente Java : 5 000 Or.
const RUNES: Array[Dictionary] = [
	{"id": "rune_feu", "nom": "Rune de Feu", "rarete": "RARE", "desc": "Un éclat de rubis incandescent entouré de flammes dansantes.", "effet": "Brûle l'ennemi à chaque frappe (dégâts sur la durée)."},
	{"id": "rune_givre", "nom": "Rune de Givre", "rarete": "RARE", "desc": "Un cristal de saphir pur sculpté en flocon pointu, émettant une brume givrante.", "effet": "Ralentit la cible : sa jauge d'action recule et elle agit plus lentement."},
	{"id": "rune_foudre", "nom": "Rune de Foudre", "rarete": "EPIC", "desc": "Une pierre topaze transpercée d'un éclair jaune vif crépitant.", "effet": "+10 % de critique ; un critique peut frapper un second ennemi en chaîne."},
	{"id": "rune_poison", "nom": "Rune de Poison", "rarete": "RARE", "desc": "Une émeraude sombre aux reflets toxiques gouttant de venin.", "effet": "Inflige un poison cumulable à chaque frappe (jusqu'à 5 charges)."},
	{"id": "rune_vampirique", "nom": "Rune Vampirique", "rarete": "EPIC", "desc": "Un rubis sombre en forme de cœur saignant.", "effet": "Convertit 8 % des dégâts infligés en PV."},
	{"id": "rune_stellaire", "nom": "Rune Stellaire", "rarete": "LEGENDAIRE", "desc": "Un cristal cosmique scintillant de poussière d'étoiles.", "effet": "+12 % de dégâts gravitationnels."},
	{"id": "rune_celeste", "nom": "Rune Céleste", "rarete": "LEGENDAIRE", "desc": "Une pierre nacrée surmontée d'une aura dorée et d'une mini-auréole.", "effet": "+30 % de dégâts sacrés contre les monstres des Ténèbres."},
	{"id": "rune_abysses", "nom": "Rune des Abysses", "rarete": "EPIC", "desc": "Un fragment de magma solidifié aux lueurs écarlates et de suie.", "effet": "Ignore 20 % de la défense de la cible."},
	{"id": "rune_vent", "nom": "Rune du Vent", "rarete": "RARE", "desc": "Une opale transparente traversée par des courants d'air tranchants.", "effet": "+8 de vitesse et 8 % d'esquive."},
	{"id": "rune_neant", "nom": "Rune du Néant", "rarete": "MYTHIQUE", "desc": "Un éclat violet sombre et ténébreux aspirant la lumière autour de lui.", "effet": "25 % de chance d'annuler les buffs de l'ennemi, sinon de le réduire au silence."},
]

const RUNE_PRIX := 5000

## Sigles de rareté dans l'ordre de l'enum Java (taux de drop cumulés : 100 %).
const RARETE_SIGLES: Array[String] = ["C", "UC", "R", "SR", "SSR", "SSR+", "L", "SL", "SSL", "SSL+", "UR", "EX"]
const RARETE_TAUX_DROP: Array[float] = [35.0, 25.0, 15.0, 10.0, 7.0, 4.0, 2.0, 1.0, 0.6, 0.3, 0.09, 0.01]
const RARETE_NOMS: Array[String] = ["Commun", "Peu commun", "Rare", "Épique", "Légendaire", "Mythique", "Céleste", "Démoniaque", "Gravitationnel", "Galactique", "Cosmique", "Astral"]
const RARETE_MULT: Array[float] = [1.0, 1.2, 1.5, 2.0, 2.8, 3.8, 5.0, 7.5, 10.0, 15.0, 25.0, 50.0]
const RARETE_HEX: Array[String] = ["#9E9E9E", "#4CAF50", "#2196F3", "#9C27B0", "#FF9800", "#F44336", "#E0F7FA", "#880E4F", "#4A148C", "#1A237E", "#C2185B", "#FFD700"]

const RARETE_NOM_HEX := {
	"COMMUN": "#9E9E9E", "PEU_COMMUN": "#4CAF50", "RARE": "#2196F3", "EPIC": "#9C27B0",
	"LEGENDAIRE": "#FF9800", "MYTHIQUE": "#F44336", "CELESTE": "#E0F7FA", "DEMONIAQUE": "#880E4F",
	"GRAVITATIONNEL": "#4A148C", "GALACTIQUE": "#1A237E", "COSMIQUE": "#C2185B", "ASTRAL": "#FFD700",
}

## Codes de rareté des items (items.json), dans l'ordre de l'échelle du catalogue.
const RARETE_CODES: Array[String] = ["COMMUN", "PEU_COMMUN", "RARE", "EPIC", "LEGENDAIRE", "MYTHIQUE",
	"CELESTE", "DEMONIAQUE", "GRAVITATIONNEL", "GALACTIQUE", "COSMIQUE", "ASTRAL"]

## Difficultés de campagne (port de DifficulteCampagne.java) : hp, atk, def, bonus vitesse, bonus niveau.
const DIFFICULTES: Array[Dictionary] = [
	{"key": "FACILE", "libelle": "Facile", "hp": 0.82, "atk": 0.85, "def": 0.90, "spd": 0, "niveau": 0},
	{"key": "MOYEN", "libelle": "Moyen", "hp": 1.00, "atk": 1.00, "def": 1.00, "spd": 0, "niveau": 0},
	{"key": "DIFFICILE", "libelle": "Difficile", "hp": 1.65, "atk": 1.45, "def": 1.30, "spd": 16, "niveau": 4},
	{"key": "DEMONIAQUE", "libelle": "Démoniaque", "hp": 2.15, "atk": 1.85, "def": 1.55, "spd": 28, "niveau": 9},
	{"key": "CRUEL", "libelle": "Cruel", "hp": 2.75, "atk": 2.20, "def": 1.85, "spd": 42, "niveau": 15},
	{"key": "INFERNAL", "libelle": "Infernal", "hp": 3.45, "atk": 2.70, "def": 2.15, "spd": 58, "niveau": 22},
]


static func _couleur(hex: String) -> Color:
	return Color(hex)


static var _by_id: Dictionary = {}
static var _by_nom: Dictionary = {}
static var _loaded: bool = false


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	
	if not FileAccess.file_exists(ITEMS_PATH):
		push_error("ItemsCatalog : fichier introuvable -> " + ITEMS_PATH)
		return
		
	var file: FileAccess = FileAccess.open(ITEMS_PATH, FileAccess.READ)
	if file == null:
		push_error("ItemsCatalog : impossible d'ouvrir le fichier -> " + ITEMS_PATH)
		return
		
	var json := JSON.new()
	var parse_result := json.parse(file.get_as_text())
	file.close()
	
	if parse_result != OK:
		push_error("ItemsCatalog : erreur de parsing JSON dans %s à la ligne %d : %s" % [
			ITEMS_PATH, json.get_error_line(), json.get_error_message()
		])
		return
		
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("ItemsCatalog : la racine du JSON doit être un Dictionnaire -> " + ITEMS_PATH)
		return
		
	var items: Array = (parsed as Dictionary).get("items", [])
	for entry: Variant in items:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry
		var id: String = str(item.get("id", ""))
		if id.is_empty():
			continue
		_by_id[id] = item
		var nom_item: String = str(item.get("nom de l'item", ""))
		if not nom_item.is_empty():
			_by_nom[nom_item] = item


static func count() -> int:
	_ensure()
	return _by_id.size()


static func get_by_id(id: String) -> Dictionary:
	_ensure()
	return _by_id.get(id, {})


static func get_by_nom(nom_item: String) -> Dictionary:
	_ensure()
	return _by_nom.get(nom_item, {})


static func nom(id: String) -> String:
	return str(get_by_id(id).get("nom", id))


static func prix(id: String) -> int:
	return int(get_by_id(id).get("prix", 0))


static func rarete(id: String) -> String:
	return str(get_by_id(id).get("rarete", "COMMUN"))


static func description(id: String) -> String:
	return str(get_by_id(id).get("description", ""))


static func icone_path(id: String) -> String:
	var item: Dictionary = get_by_id(id)
	var icone: String = str(item.get("icone", ""))
	if not icone.is_empty():
		var path: String = ICON_BASE + icone
		if ResourceLoader.exists(path) and load(path) != null:
			return path
	var par_id := ICON_BASE + id + ".png"
	if ResourceLoader.exists(par_id) and load(par_id) != null:
		return par_id
	return "res://assets/resources/Items/coffre.png"


static func runes_ids() -> Array[String]:
	var out: Array[String] = []
	for r: Dictionary in RUNES:
		out.append(str(r["id"]))
	return out


static func rune_par_id(id: String) -> Dictionary:
	for r: Dictionary in RUNES:
		if str(r["id"]) == id:
			return r
	return {}


## Rareté d'un objet : sigle de compagnon/familier ou nom d'item (items.json).
static func rarete_couleur(rarete_str: String) -> Color:
	var cle: String = str(rarete_str).to_upper()
	var idx: int = RARETE_SIGLES.find(cle)
	if idx >= 0:
		return _couleur(str(RARETE_HEX[idx]))
	if RARETE_NOM_HEX.has(cle):
		return _couleur(str(RARETE_NOM_HEX[cle]))
	return _couleur("#CBD5E1")


static func rarete_nom(rarete_str: String) -> String:
	var cle: String = str(rarete_str).to_upper()
	var idx: int = RARETE_SIGLES.find(cle)
	if idx >= 0:
		return str(RARETE_NOMS[idx])
	var idx_code: int = RARETE_CODES.find(cle)
	if idx_code >= 0:
		return str(RARETE_NOMS[idx_code])
	return cle.capitalize()


static func rarete_multiplicateur(sigle: String) -> float:
	var idx: int = RARETE_SIGLES.find(str(sigle).to_upper())
	if idx >= 0:
		return float(RARETE_MULT[idx])
	return 1.0


## Tirage selon les taux de drop de l'enum Rarete (cumul dans l'ordre de l'enum).
static func tirer_rarete(rng: RandomNumberGenerator) -> String:
	var tirage: float = rng.randf() * 100.0
	var cumul: float = 0.0
	for i: int in range(RARETE_SIGLES.size()):
		cumul += float(RARETE_TAUX_DROP[i])
		if tirage <= cumul:
			return str(RARETE_SIGLES[i])
	return "EX"


## Rang d'une rareté (sigle ou nom d'item items.json) : 0 Commun .. 11 Astral.
static func rarete_rang(rarete_str: String) -> int:
	var cle: String = str(rarete_str).to_upper()
	var idx: int = RARETE_SIGLES.find(cle)
	if idx >= 0:
		return idx
	var noms := {
		"COMMUN": 0, "PEU_COMMUN": 1, "RARE": 2, "EPIC": 3, "LEGENDAIRE": 4, "MYTHIQUE": 5,
		"CELESTE": 6, "DEMONIAQUE": 7, "GRAVITATIONNEL": 8, "GALACTIQUE": 9, "COSMIQUE": 10, "ASTRAL": 11,
	}
	return int(noms.get(cle, 0))


static func categorie(id: String) -> String:
	return str(get_by_id(id).get("categorie", ""))


## Normalisation pour la comparaison des noms (minuscules, accents pliés, alphanumérique).
static func normaliser(texte: String) -> String:
	var s: String = str(texte).to_lower()
	s = s.replace("é", "e").replace("è", "e").replace("ê", "e").replace("ë", "e")
	s = s.replace("à", "a").replace("â", "a").replace("ä", "a")
	s = s.replace("î", "i").replace("ï", "i")
	s = s.replace("ô", "o").replace("ö", "o")
	s = s.replace("ù", "u").replace("û", "u").replace("ü", "u")
	s = s.replace("ç", "c")
	s = s.replace("œ", "oe")
	var out := ""
	for i: int in range(s.length()):
		var c: String = s[i]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			out += c
	return out


## Trouve un objet par son nom d'inventaire : items.json d'abord, puis les runes.
static func trouver_par_nom(nom_item: String) -> Dictionary:
	var exact: Dictionary = get_by_nom(nom_item)
	if not exact.is_empty():
		return exact
	var cherche: String = normaliser(nom_item)
	if cherche.is_empty():
		return {}
	for id: String in _by_id.keys():
		if normaliser(str(_by_id[id].get("nom", ""))) == cherche:
			return _by_id[id]
	for r: Dictionary in RUNES:
		if normaliser(str(r["nom"])) == cherche:
			return {"id": str(r["id"]), "nom": str(r["nom"]), "categorie": "RUNE",
				"description": str(r["desc"]) + " " + str(r["effet"]), "prix": RUNE_PRIX,
				"rarete": str(r["rarete"]), "icone": rune_icone(str(r["id"]))}
	return {}


## Icône d'une rune : les fichiers portent les noms français (espaces inclus).
static func rune_icone(id: String) -> String:
	var fichiers := {
		"rune_feu": "rune de feu.png", "rune_givre": "rune de givre.png", "rune_foudre": "rune de foudre.png",
		"rune_poison": "rune de poison.png", "rune_vampirique": "rune vampirique.png", "rune_stellaire": "rune stellaire.png",
		"rune_celeste": "rune céleste.png", "rune_abysses": "rune des abysses.png", "rune_vent": "rune du vent.png",
		"rune_neant": "rune du néant.png",
	}
	if not fichiers.has(id):
		return ""
	var path: String = ICON_BASE + "/Items/" + str(fichiers[id])
	return path if ResourceLoader.exists(path) else ""


static func rune_prix(_id: String) -> int:
	return RUNE_PRIX


static func all_ids() -> Array[String]:
	_ensure()
	var keys: Array[String] = []
	for k: String in _by_id.keys():
		keys.append(k)
	return keys


static func boutiques_ids(cle: String) -> Array[String]:
	if not FileAccess.file_exists(ITEMS_PATH):
		return []
	var file: FileAccess = FileAccess.open(ITEMS_PATH, FileAccess.READ)
	if file == null:
		return []
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		file.close()
		return []
	file.close()
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	var boutiques: Dictionary = (parsed as Dictionary).get("boutiques", {})
	var liste: Array = boutiques.get(cle, [])
	var out: Array[String] = []
	for id: Variant in liste:
		out.append(str(id))
	return out
