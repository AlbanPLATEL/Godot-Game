extends RefCounted
class_name AstralWaves

## Portage d'AstralWaves.java — build(donjon, niveau, couche, type, rng).
## Composé : BOSS [boss 1.6×/2.4hp/20 crit]+[elite 1.25×/1.5hp],
## ELITE [2 elites, 1élite+1 normal], default 2×(2-4 normals).
## Unités id a{num}e{idx}. Facteur échelle = DonjonAstral.facteur(niveau)×(1+0.06×couche).

const MAX_ENEMIES := 4
const EXTRA_PLANET_SCALING := 0.5

func build(donjon: int, niveau: int, couche: int, type: Dictionary, rng: RandomNumberGenerator) -> Array:
	var echelle := 40 * niveau * (1.0 + 0.06 * couche)
	var ennemis: Array = []
	
	match type.get("profil", ""):
		"BOSS":
			# Boss 1 : 1.6× dégâts, 2.4× PV, 20% critique
			var boss1 := {"id": "a1e0", "element": "FEU", "hp": int(2.4 * echelle),
				"atk": int(1.6 * echelle / 100), "def": 0, "spd": 10,
				"boss": true, "compagnon": false, "crit_rate": 20, "name": "Boss primordial"}
			var elite1 := {"id": "a1e1", "element": "CHAOS", "hp": int(1.5 * echelle / 100),
				"atk": int(1.25 * echelle / 100), "def": 0, "spd": 8,
				"boss": false, "compagnon": false, "crit_rate": 10, "name": "Élite boss"}
			ennemis.append(boss1)
			ennemis.append(elite1)
		"ELITE":
			# 2 elites + 1élite + 1 normal (3 unités)
			for i in range(2):
				ennemis.append({"id": "a2e" + str(i), "element": "NEUTRE",
					"hp": int(echelle), "atk": int(echelle / 100), "def": 0,
					"spd": 8, "boss": false, "compagnon": false, "crit_rate": 5,
					"name": "Élite " + str(i)})
			# 1 elite + 1 normal
			ennemis.append({"id": "a2e2", "element": "NEUTRE",
				"hp": int(echelle / 2), "atk": int(echelle / 200), "def": 0,
				"spd": 6, "boss": false, "compagnon": false, "crit_rate": 3,
				"name": "Élite supérieure"})
		_:
			# default : 2×(2-4 normals)
			var nNormales := rng.randi_range(2, 4)
			for i in range(nNormales):
				ennemis.append({"id": "a3e" + str(i), "element": "NEUTRE",
					"hp": int(echelle), "atk": int(echelle / 100), "def": 0,
					"spd": 8, "boss": false, "compagnon": false, "crit_rate": 5,
					"name": "Monstre " + str(i)})
			if nNormales < 4:
				for i in range(4 - nNormales):
					ennemis.append({"id": "a3e" + str(nNormales + i),
						"element": "NEUTRE", "hp": int(echelle), "atk": int(echelle / 100),
						"def": 0, "spd": 8, "boss": false, "compagnon": false, "crit_rate": 5,
						"name": "Monstre supplémentaire " + str(i)})
	
	return ennemis