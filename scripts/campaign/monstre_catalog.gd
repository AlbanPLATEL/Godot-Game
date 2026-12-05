extends RefCounted
class_name MonstreCatalog

## Catalogue des monstres de campagne (système B) lu dans res://assets/data/monstres.json
## (copie conforme du monstres.json Java : planètes × 8 monstres, indexés par
## planète et position — chef d'indice 3, colosse d'indice 7).
## Port de battle/bridge/MonsterCatalog.java.

const MONSTRES_PATH := "res://assets/data/monstres.json"

const INDEX_CHEF := 3
const INDEX_COLOSSE := 7

static var _planets: Array = []


static func _ensure() -> void:
	if not _planets.is_empty():
		return
	if not FileAccess.file_exists(MONSTRES_PATH):
		return
	var file: FileAccess = FileAccess.open(MONSTRES_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_planets = []
	for p: Variant in parsed.get("planetes", []):
		var d: Dictionary = p
		var monstres: Array = []
		for m: Variant in d.get("monstres", []):
			var md: Dictionary = m
			var traits: Array = []
			for t: Variant in md.get("traits", []):
				traits.append(str(t))
			monstres.append({
				"nom": str(md.get("nom", "")),
				"sprite": str(md.get("sprite", "")),
				"competence": str(md.get("competence", "")),
				"couleur": str(md.get("couleur", "")),
				"traits": traits,
				"pv": int(md.get("pv", 0)),
				"attaque": int(md.get("attaque", 0)),
				"defense": int(md.get("defense", 0)),
				"vitesse": int(md.get("vitesse", 0)),
			})
		_planets.append(monstres)


## Nombre de planètes du catalogue.
static func planet_count() -> int:
	_ensure()
	return _planets.size()


## Nombre de monstres d'une planète (0 si inconnue).
static func effectifs(planet: int) -> int:
	_ensure()
	if _planets.is_empty():
		return 0
	var liste: Array = _planets[posmod(int(planet) - 1, _planets.size())]
	return liste.size()


## Monstre d'indice 0..7 de la planète (au-delà de la dernière planète : cycle ;
## indice hors bornes : clampé) — MonsterCatalog.monster(planet, index).
static func monster(planet: int, index: int) -> Dictionary:
	_ensure()
	if _planets.is_empty():
		return {"nom": "Inconnu", "sprite": "", "competence": "Attaque", "couleur": "#888888",
			"traits": [], "pv": 50, "attaque": 10, "defense": 5, "vitesse": 50}
	var liste: Array = _planets[posmod(int(planet) - 1, _planets.size())]
	if liste.is_empty():
		liste = _planets[0]
	var idx: int = mini(maxi(0, int(index)), liste.size() - 1)
	return liste[idx]


## Chemin de sprite Java ("/Mob/x.png", "/Boss/x.png") -> Godot
## ("res://assets/resources/Mob/PNG/x.png", "res://assets/resources/Boss/x.png").
static func sprite_path(sprite: String) -> String:
	var s: String = str(sprite)
	if s.is_empty():
		return ""
	if s.begins_with("/"):
		s = s.substr(1)
	if s.begins_with("Boss/"):
		return "res://assets/resources/Boss/" + s.substr(5)
	var sans_mob: String = s.replace("Mob/", "")
	return "res://assets/resources/Mob/PNG/" + sans_mob


## Chemin du fond de planète Java ("resources/Paysage/x.png") -> Godot.
static func fond_path(chemin: String) -> String:
	var c: String = str(chemin)
	if c.is_empty():
		return ""
	return c.replace("resources/", "res://assets/resources/")
