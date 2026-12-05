extends RefCounted
class_name AventureAstrale

## Portage de AventureAstrale.java — RefCounted contenant :
## donjon, niveau, carte, rng, courant, salleResolue, orGagne, graineSalle, sortie Runnable.
## choix() = premieres si courant==null else courant.suivants.
## resoudreSalle() ; noterOr(int) .

var donjon: int
var niveau: int
var carte: Dictionary  # {numero, cx, cy, rayon} en espace source
var rng: RandomNumberGenerator
var courant: Dictionary  # {type, evenement, suivants, prédécesseurs} ou null
var salleResolue: int  # index dans l'arbre
var orGagne: int
var graineSalle: Dictionary  # {couche, type, evenement, id, paramètres}
var sortie: Runnable

func nouveau(donjon: int, niveau: int, carte: Dictionary, rng: RandomNumberGenerator) -> AventureAstrale:
	var a := AventureAstrale.new()
	a.donjon = donjon
	a.niveau = niveau
	a.carte = carte
	a.rng = rng
	a.courant = null
	a.salleResolue = 0
	a.orGagne = 0
	a.graineSalle = null
	a.sortie = null
	return a

func choix() -> Dictionary:
	# Retourne la prochaine salle disponible
	if courant == null:
		# Première salle : Début
		courant = {"type": "Combat", "evenement": null, "suivants": [], "id": "debut"}
		return courant
	# Sinon suivre la chaîne
	if courant.has("suivants") and courant["suivants"].size() > 0:
		var next_idx := rng.randi_range(0, courant["suivants"].size() - 1)
		courant = courant["suivants"][next_idx]
		return courant
	return {}

func resoudreSalle() -> void:
	# Résout la salle courante : combat, marchand, fontaine, événement, etc.
	var t: String = str(courant["type"])
	if t == "Combat":
		# Lancer combat
		pass
	else if t == "MARCHAND":
		# Ouvrir marchand
		pass
	else if t == "SOIN":
		# Fontaine de soins (40% ou ½ si soinsReduits)
		pass
	else if t == "EVENEMENT":
		# Événement aléatoire
		pass
	else if t == "Élite":
		# Élite 2 vagues
		pass
	else if t == "Boss":
		# Boss 2 waves
		pass

func noterOr(montant: int) -> void:
	# Note l'or trouvé dans cette salle
	orGagne += montant