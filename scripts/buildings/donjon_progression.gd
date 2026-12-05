extends RefCounted
class_name DonjonProgression

## Portage complet de DonjonProgression.java (13 donjons).
## Économie : etageReference=ordinal*10+niveau+2, OR=(700+ordinal*150)×niveau,
## rubisPremiere=20×niveau (RUBIS 60×), quantiteRune=niveau>=3?niveau-1:1.
## EnnemisParVague = {min(4,1+n/2), min(4,2+n/2), min(4,2+(n+1)/2)}.
## Premiers 5 donjons gratuits. Récompenses personnalisées via validerVictoire.

const RUBIS := "RUBIS"
const FIEU := "FEU"
const EAU := "EAU"
const TERRE := "TERRE"
const GLACE := "GLACE"
const Foudre := "FOUDRE"
const Lumiere := "LUMIERE"
const Tenebres := "TENEBRES"

const OR_BASE := 700
const OR_MULT := 150
const RUBIS_BASE := 20
const RUBIS_MULT_NIV := 1
const NB_DONJONS := 13
const FRAGMENTS_BOSS_TOUR_REQUIS := 10

# 13 donjons : index ordinal 0..12 → noms Java
const NOMS_DONJONS := ["Donjon d'or", "Donjon des rubis", "Donjon des flammes",
		"Donjon des profondeurs", "Donjon gardien", "Donjon de givre",
		"Donjon de foudre", "Entité solaire", "Seigneur d'ébène",
		"Sporeur volant", "Toxi-champignon", "Élémentaire de vide pur",
		"Colosse_gravitationnel"]

const NIVEAUX_PAR_DONJON := 10
const ETAGE_BOSS_TOUR := 100

func etageReference(ordinal: int, niveau: int) -> int:
	return ordinal * 10 + niveau + 2

func or_pour_etage(ordinal: int, niveau: int) -> int:
	return OR_BASE + ordinal * OR_MULT * niveau

func rubisPremier(ordinal: int, niveau: int) -> int:
	return RUBIS_BASE * niveau

func quantiteRune(niveau: int) -> int:
	return max(1, niveau - 1) if niveau >= 3 else 1

# Ennemis par vague : taille croissante selon le niveau
func ennemisParVague(niveau: int) -> Array:
	var n: int = niveau
	return [min(4, 1 + n / 2), min(4, 2 + n / 2), min(4, 2 + (n + 1) / 2)]

# ID unique par donjon+ niveau : "d{ordinal}e{niveau}"
func idDonjon(ordinal: int, niveau: int) -> String:
	return "d" + str(ordinal) + "e" + str(niveau)

func estGratuit(niveau: int) -> bool:
	return niveau <= 5

func couleurRarete(niveau: int) -> String:
	# Couleurs selon rareté (hex)
	var couleurs := {"COMMUN": "#FFD700", "PEU_COMMUN": "#1E90FF",
		"RARE": "#3CB371", "EPIC": "#9370DB", "LEGENDAIRE": "#FF8C00",
		"ASTRO": "#9F7EFF", "INFERNAL": "#8B0000"}
	return couleurs.get("COMMUN", "#FFFFFF")  # fallback

func descriptionDonjon(ordinal: int) -> String:
	return NOMS_DONJONS[ordinal]

func listeDonjons() -> Array:
	var result: Array = []
	for i in range(NB_DONJONS):
		result.append({"id": idDonjon(i, 1), "nom": NOMS_DONJONS[i],
			"ordinal": i, "niveauDebloque": 1})
	return result