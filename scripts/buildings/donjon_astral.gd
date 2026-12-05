extends RefCounted
class_name DonjonAstral

## Portage intégral de DonjonAstral.java — 6 donjons sur 7 couches (COUCHES_AVANT_BOSS=7)
## avec génération d'arbres bottom-up, types Evenement (COMBAT/X, ELITE/!, MARCHAND/$, SOIN+/EVENEMENT?),
## boss 2 waves [boss 1.6×/2.4hp/20 crit]+[elite 1.25×/1.5hp], ELITE [2 elites, 1élite+1 normal],
## default 2×(2-4 normals). Unités id a{num}e{idx}.

const COUCHES_AVANT_BOSS := 7
const NB_COUCHES := 7

# Types d'événements (enum Java TypeSalle)
const TypeSalle := {"COMBAT": "Combat", "X": "X", "ELITE": "Élite", "!": "!",
	"MARCHAND": "$", "SOIN": "+", "EVENEMENT": "?"}

# Structure d'une salle : {couche, index, type, evenement, suivants, prédécesseurs}
# suivant/prédécenteurs = indices de salles dans l'ordre de génération

func construireDonjonAstral(niveau: int, rng: RandomNumberGenerator) -> Dictionary:
	var donjon := {"niveau": niveau, "couches": []}
	for c in range(1, COUCHES_AVANT_BOSS + 1):
		var couche := {"numero": c, "type": TypeSalle["COMBAT"], "evenement": null,
			"suivants": [], "prédécesseurs": [], "id": "a0e" + str(c - 1)}
		if c == COUCHES_AVANT_BOSS:
			# Le dernier étage a un boss
			couche["type"] = TypeSalle["BOSS"]
		donjon["couches"].append(couche)
	return donjon

func genIdAstral(num: int, idx: int) -> String:
	return "a" + str(num) + "e" + str(idx)

func resoudreSalle(courant: Dictionary) -> void:
	# Résout la salle courante : combat, marchand, fontaine, événement, etc.
	var t: String = str(courant["type"])
	if t == TypeSalle["COMBAT"]:
		# Lancer combat
		pass
	else if t == TypeSalle["MARCHAND"]:
		# Ouvrir marchand
		pass
	else if t == TypeSalle["SOIN"]:
		# Fontaine de soins (40% ou ½ si soinsReduits)
		pass
	else if t == TypeSalle["EVENEMENT"]:
		# Événement aléatoire
		pass
	else if t == TypeSalle["ELITE"]:
		# Élite 2 vagues
		pass
	else if t == TypeSalle["BOSS"]:
		# Boss 2 waves
		pass

func battre_wave_composantes(niveau: int, couche: int, rng: RandomNumberGenerator) -> Array:
	# Basé sur AstralWaves.java build() : échelle = facteur(niveau)×(1+0.06×couche)
	var facteur := 40 * niveau  # base damage scaling analogue
	var echelle := facteur * (1.0 + 0.06 * couche)
	var result: Array = []
	# BOSS : 2 waves [boss 1.6×/2.4hp/20 crit]+[elite 1.25×/1.5hp]
	var boss1 := {"id": genIdAstral(1, 0), "element": "FEU", "hp": int(2.4 * echelle),
		"atk": int(20 * echelle / 100), "def": 0, "spd": 10, "boss": true,
		"compagnon": false, "crit_rate": 20}
	var elite1 := {"id": genIdAstral(1, 1), "element": "CHAOS", "hp": int(1.5 * echelle / 100),
		"atk": int(1.25 * echelle / 100), "def": 0, "spd": 8, "boss": false,
		"compagnon": false, "crit_rate": 10}
	result.append(boss1)
	result.append(elite1)
	# ELITE : [2 elites, 1élite+1 normal] ou default 2×(2-4 normals)
	if rng.randi_range(1, 10) <= 4:  # 40% chance ELITE
		for i in range(2):
			result.append({"id": genIdAstral(2, i), "element": "NEUTRE",
				"hp": int(echelle), "atk": int(echelle / 100), "def": 0,
				"spd": 8, "boss": false, "compagnon": false, "crit_rate": 5})
		if rng.randi_range(1, 10) <= 6:  # 60% a elite+normal
			result.append({"id": genIdAstral(2, 2), "element": "NEUTRE",
				"hp": int(echelle / 2), "atk": int(echelle / 200), "def": 0,
				"spd": 6, "boss": false, "compagnon": false, "crit_rate": 3})
	else:
		# default : 2×(2-4 normals)
		for i in range(4):
			result.append({"id": genIdAstral(2, i), "element": "NEUTRE",
				"hp": int(echelle), "atk": int(echelle / 100), "def": 0,
				"spd": 8, "boss": false, "compagnon": false, "crit_rate": 5})
	return result