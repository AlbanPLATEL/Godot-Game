extends RefCounted
class_name FamiliersData

# Port des pools de ModeleFamilier (Familier.java, creerFamilierAleatoire) :
# 30 modeles repartis sur les 12 raretes. Sprites : assets/resources/Familier/.
# NB : le fichier "fragement d'étoile cosmique.png" reprend la faute de frappe du Java.

const FAMILIERS := {
	"C": [
		{"nom": "Grisou", "espece": "Chien de Garde", "pv": 35, "atk": 7, "def": 3, "competence": "Morsure Rapide", "desc": "Un jeune limier fidèle et vif.", "sprite": "Loup.png"},
		{"nom": "Boulon", "espece": "Mini automate", "pv": 38, "atk": 7, "def": 5, "competence": "Charge mécanique", "desc": "Un petit automate robuste et serviable.", "sprite": "mini automate.png"},
		{"nom": "Pépite", "espece": "Golem de pièces d'or", "pv": 32, "atk": 8, "def": 4, "competence": "Pluie de monnaie", "desc": "Un golem animé par le tintement des pièces.", "sprite": "golem de pièces d'or.png"},
	],
	"UC": [
		{"nom": "Sylphe", "espece": "Fée Sylvestre", "pv": 42, "atk": 10, "def": 4, "competence": "Brise Végétale", "desc": "Une petite fée des bois qui insuffle l'énergie vitale.", "sprite": "Fée.png"},
		{"nom": "Volt", "espece": "Aigle mécanique", "pv": 40, "atk": 12, "def": 5, "competence": "Plongeon d'acier", "desc": "Un rapace mécanique aux serres précises.", "sprite": "aigle mécanique.png"},
		{"nom": "Chiron", "espece": "Centaure miniature", "pv": 48, "atk": 11, "def": 5, "competence": "Ruée", "desc": "Un centaure rapide et discipliné.", "sprite": "centaure miniature.png"},
	],
	"R": [
		{"nom": "Ignis", "espece": "Renard Flamboyant", "pv": 55, "atk": 14, "def": 6, "competence": "Flammèche Ardente", "desc": "Un renard à la queue enflammée dont la chaleur repousse les spectres.", "sprite": "Kitsune.png"},
		{"nom": "Maréa", "espece": "Kraken miniature", "pv": 58, "atk": 13, "def": 8, "competence": "Étreinte abyssale", "desc": "Un petit kraken au tempérament des grandes profondeurs.", "sprite": "kraken miniature.png"},
		{"nom": "Saurus", "espece": "Lézard titan miniature", "pv": 65, "atk": 15, "def": 8, "competence": "Morsure titanesque", "desc": "Un reptile antique à la peau épaisse.", "sprite": "Lézard titan miniature.png"},
	],
	"SR": [
		{"nom": "Gorgon", "espece": "Golemet Tellurique", "pv": 75, "atk": 18, "def": 12, "competence": "Éboulement", "desc": "Un colosse miniature façonné dans la roche de la tour.", "sprite": "Golem de pierre.png"},
		{"nom": "Méduse", "espece": "Gorgone", "pv": 68, "atk": 22, "def": 9, "competence": "Regard pétrifiant", "desc": "Une gorgone dont le regard ralentit ses ennemis.", "sprite": "gorgone.png"},
		{"nom": "Auréon", "espece": "Pégase", "pv": 72, "atk": 20, "def": 10, "competence": "Charge céleste", "desc": "Un pégase vif qui fend les vents de la Tour.", "sprite": "pégase.png"},
	],
	"SSR": [
		{"nom": "Tempête", "espece": "Faucon de Foudre", "pv": 95, "atk": 25, "def": 9, "competence": "Éclair Vengeur", "desc": "Un rapace majestueux capable de foudroyer ses proies en plein vol.", "sprite": "aigle mécanique.png"},
		{"nom": "Séléné", "espece": "Loup céleste miniature", "pv": 110, "atk": 27, "def": 12, "competence": "Hurlement lunaire", "desc": "Un loup céleste dont le pelage reflète les étoiles.", "sprite": "loup céleste miniature.png"},
		{"nom": "Hanuman", "espece": "Roi singe", "pv": 100, "atk": 30, "def": 10, "competence": "Bâton du ciel", "desc": "Un souverain malicieux et redoutable.", "sprite": "Roi singe.png"},
	],
	"SSR+": [
		{"nom": "Ombreval", "espece": "Panthère du Néant", "pv": 120, "atk": 32, "def": 12, "competence": "Griffe Spectrale", "desc": "Une prédatrice nocturne surgie des profondeurs du Tombeau.", "sprite": "l'oeil du néant.png"},
		{"nom": "Chiméros", "espece": "Chimère miniature", "pv": 130, "atk": 34, "def": 14, "competence": "Triple assaut", "desc": "Une chimère aux trois instincts parfaitement accordés.", "sprite": "chimère miniature.png"},
		{"nom": "Minos", "espece": "Minotaure miniature", "pv": 145, "atk": 30, "def": 18, "competence": "Charge labyrinthique", "desc": "Un gardien puissant issu des labyrinthes oubliés.", "sprite": "minotaure miniature.png"},
	],
	"L": [
		{"nom": "Aéris", "espece": "Griffon Blanc", "pv": 150, "atk": 40, "def": 16, "competence": "Plumes Célestes", "desc": "Une noble créature bénie par les cieux de l'étage céleste.", "sprite": "Griffon.png"},
		{"nom": "Sphérion", "espece": "Sphinx miniature", "pv": 160, "atk": 38, "def": 20, "competence": "Énigme solaire", "desc": "Un sphinx sage qui protège les secrets sacrés.", "sprite": "sphinx miniature.png"},
	],
	"SL": [
		{"nom": "Brimstone", "espece": "Molosse Infernal", "pv": 180, "atk": 50, "def": 18, "competence": "Flammes de l'Abîme", "desc": "Une bête redoutable crachant des braises maudites.", "sprite": "Cerbère miniature.png"},
		{"nom": "Noctis", "espece": "Épée flottante démoniaque", "pv": 165, "atk": 55, "def": 15, "competence": "Lame possédée", "desc": "Une arme vivante assoiffée de combat.", "sprite": "épée flottante éveillée démoniaque.png"},
	],
	"SSL": [
		{"nom": "Singularité", "espece": "Sphère du Trou Noir", "pv": 220, "atk": 62, "def": 22, "competence": "Onde Gravitationnelle", "desc": "Un orbe mystique qui plie la pesanteur autour de son maître.", "sprite": "météorite vivante.png"},
		{"nom": "Météor", "espece": "Météorite vivante", "pv": 235, "atk": 58, "def": 28, "competence": "Impact orbital", "desc": "Une météorite consciente née au cœur d'une tempête cosmique.", "sprite": "météorite vivante.png"},
	],
	"SSL+": [
		{"nom": "Andromède", "espece": "Serpent Stellaire", "pv": 260, "atk": 75, "def": 26, "competence": "Nova Boréale", "desc": "Une constellation vivante ondulant dans le vide spatial.", "sprite": "serpent-monde cosmique.png"},
		{"nom": "Cosma", "espece": "Fragment d'étoile cosmique", "pv": 250, "atk": 82, "def": 24, "competence": "Éclat de supernova", "desc": "Un fragment d'étoile qui pulse au rythme des galaxies.", "sprite": "fragement d'étoile cosmique.png"},
	],
	"UR": [
		{"nom": "Chronos", "espece": "Dragonnet Cosmique", "pv": 310, "atk": 90, "def": 30, "competence": "Souffle du Temps", "desc": "Un jeune dragon issu des étoiles qui tord la réalité.", "sprite": "Dragon.png"},
		{"nom": "Jörmungandr", "espece": "Serpent-monde cosmique", "pv": 330, "atk": 88, "def": 35, "competence": "Spirale infinie", "desc": "Un serpent gigantesque qui enlace les mondes.", "sprite": "serpent-monde cosmique.png"},
	],
	"EX": [
		{"nom": "Aethelgard", "espece": "Phénix Divin Astral", "pv": 400, "atk": 120, "def": 40, "competence": "Jugement Doré", "desc": "Le souverain suprême des familiers baigné d'une clarté éternelle.", "sprite": "Phénix.png"},
		{"nom": "Néant", "espece": "Œil du Néant", "pv": 390, "atk": 125, "def": 38, "competence": "Regard d'annihilation", "desc": "Un œil ancien dont la magie dépasse les frontières du réel.", "sprite": "l'oeil du néant.png"},
	],
}

const SIGLES: Array = ["C", "UC", "R", "SR", "SSR", "SSR+", "L", "SL", "SSL", "SSL+", "UR", "EX"]


static func sigles_roulette() -> Array:
	return ["C", "UC", "R", "SR", "SSR"]


## Port de creerFamilierRoulette : 40 / 25 / 17 / 12 / 11 %.
static func tirer_sigle_roulette(rng: RandomNumberGenerator) -> String:
	var tirage: float = rng.randf() * 100.0
	if tirage <= 40.0:
		return "C"
	if tirage <= 65.0:
		return "UC"
	if tirage <= 82.0:
		return "R"
	if tirage <= 94.0:
		return "SR"
	return "SSR"


## Port de determinerElement : mots-cles sur l'espece + la capacite, raretes cosmiques.
static func determiner_element(espece: String, competence: String, sigle: String) -> String:
	var base: String = (str(espece) + " " + str(competence)).to_lower()
	if base.contains("flamme") or base.contains("feu") or base.contains("ardent"):
		return "Feu"
	if base.contains("eau") or base.contains("kraken") or base.contains("abyss") or base.contains("marée"):
		return "Eau"
	if base.contains("vent") or base.contains("brise") or base.contains("griffon") or base.contains("foudre"):
		return "Vent"
	if base.contains("terre") or base.contains("golem") or base.contains("roche") or base.contains("tellur"):
		return "Terre"
	if base.contains("céleste") or base.contains("divin") or base.contains("solaire") or base.contains("doré"):
		return "Lumière"
	if base.contains("néant") or base.contains("démon") or base.contains("spectr") or base.contains("ombre"):
		return "Ténèbres"
	if base.contains("gravitation") or base.contains("cosmi") or base.contains("étoile") or base.contains("nova") or SIGLES.find(sigle) >= 8:
		return "Chaos"
	return "Neutre"


## Port de creerFamilierInedit : raretés voisines par distance ordinale
## (stabilité du tri Java : ordinale inférieure d'abord), noms déjà possédés exclus.
## Renvoie {"modele": ..., "sigle": ...} ou {} si la collection est complète.
static func tirer_inedit(sigle_cible: String, possedes_noms: Array, rng: RandomNumberGenerator) -> Dictionary:
	var centre: int = SIGLES.find(sigle_cible)
	if centre < 0:
		centre = 0
	for distance: int in range(SIGLES.size()):
		var candidats: Array = []
		var plus_pres: int = centre - distance
		var plus_loin: int = centre + distance
		if plus_pres >= 0:
			candidats.append(SIGLES[plus_pres])
		if distance > 0 and plus_loin < SIGLES.size():
			candidats.append(SIGLES[plus_loin])
		for sigle: String in candidats:
			var pool: Array = FAMILIERS.get(sigle, [])
			var disponibles: Array = []
			for m: Dictionary in pool:
				if not possedes_noms.has(str(m.get("nom", ""))):
					disponibles.append(m)
			if disponibles.size() > 0:
				return {"modele": disponibles[rng.randi_range(0, disponibles.size() - 1)], "sigle": sigle}
	return {}


## Construit l'état persistant du familier (port du constructeur Familier +
## ajusterStatistiquesSelonRarete + initialiserBonusJoueur).
static func construire(modele: Dictionary, sigle: String) -> Dictionary:
	var nom: String = str(modele.get("nom", "Familier"))
	var espece: String = str(modele.get("espece", "Créature"))
	var competence: String = str(modele.get("competence", "Frappe Secrète"))
	var desc: String = str(modele.get("desc", "Un familier fidèle."))
	var element: String = determiner_element(espece, competence, sigle)
	var ItemsCatalogScript := preload("res://scripts/items_catalog.gd")
	var mult: float = ItemsCatalogScript.rarete_multiplicateur(sigle)
	return {
		"nom": nom, "espece": espece, "rarete": sigle, "element": element,
		"niveau": 1, "xp": 0, "loyaute": 50,
		"pv": int(int(modele.get("pv", 30)) * mult), "atk": int(int(modele.get("atk", 6)) * mult),
		"def": int(int(modele.get("def", 2)) * mult),
		"competence": competence, "desc": desc,
		"sprite": sprite_path(str(modele.get("sprite", ""))),
		"actif": true,
		"bonus_degats": maxi(1, int(2.0 * mult)), "bonus_def": maxi(1, int(1.0 * mult)),
		"bonus_hp": maxi(5, int(10.0 * mult)),
		"competences": competences_naturelles(competence, 1, 50, sigle),
	}


## Port de actualiserCompetencesNaturelles : signature + Instinct Protecteur (niv. 4),
## Morsure Astrale (niv. 8), Lien Vital (loyauté 70), Aura du Gardien (rarete >= RARE).
static func competences_naturelles(competence_signature: String, niveau: int, loyaute: int, sigle: String) -> Array:
	var out: Array = [{"nom": str(competence_signature), "desc": "Capacité signature du familier.", "cooldown": 3}]
	if niveau >= 4:
		out.append({"nom": "Instinct Protecteur", "desc": "Le familier protège son maître.", "cooldown": 0})
	if niveau >= 8:
		out.append({"nom": "Morsure Astrale", "desc": "Morsure nourrie d'énergie astrale.", "cooldown": 0})
	if loyaute >= 70:
		out.append({"nom": "Lien Vital", "desc": "Le lien avec son maître le fortifie.", "cooldown": 0})
	if SIGLES.find(sigle) >= 2:
		out.append({"nom": "Aura du Gardien", "desc": "Aura protectrice des raretés supérieures.", "cooldown": 0})
	return out


## Port de calculerXpRequis.
static func xp_requis(niveau: int) -> int:
	return int(niveau) * (30 + int(niveau) * 15)


static func sprite_path(fichier: String) -> String:
	return "res://assets/resources/Familier/" + str(fichier)


static func couleur(sigle: String) -> Color:
	var ItemsCatalogScript := preload("res://scripts/items_catalog.gd")
	return ItemsCatalogScript.rarete_couleur(sigle)


static func nom_rarete(sigle: String) -> String:
	var ItemsCatalogScript := preload("res://scripts/items_catalog.gd")
	return ItemsCatalogScript.rarete_nom(sigle)
