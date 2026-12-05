extends RefCounted
class_name TourInfinieRecompenses

## Portage de TourInfinieRecompenses.java — 14 matieres + 14 ressources + paliers défis.
## MATERIAUX[14] = cuir,bois,cuivre,fer,or,diamant,adamantine,etherium,celestial,infernal,astral,sinaris,nerarium,galactite
## RESSOURCES[14] = peau_tannee,morceau_bois,lingot_cuivre,lingot_fer,lingot_or,eclat_diamant,
##	fragment_adamantine,cristal_etherium,eclat_celestial,noyau_infernal,poussiere_astrale,
##	cristal_sinaris,alliage_nerarium,fragment_galactite
## MONSTRES_PAR_PALIER_DEFIS=10 ; attribuerPaliersDefis : paliers=monstres/10, rubisTotal+=5×p, rune on even p
## orPour = n×2500+n²×150

const MATERIAUX := ["cuir", "bois", "cuivre", "fer", "or", "diamant", "adamantine",
	"etherium", "celestial", "infernal", "astral", "sinaris", "nerarium", "galactite"]
const RESSOURCES := ["peau_tannee", "morceau_bois", "lingot_cuivre", "lingot_fer",
	"lingot_or", "eclat_diamant", "fragment_adamantine", "cristal_etherium",
	"eclat_celestial", "noyau_infernal", "poussiere_astrale", "cristal_sinaris",
	"alliage_nerarium", "fragment_galactite"]
const MONSTRES_PAR_PALIER_DEFIS := 10

func attribuerPaliersDefis(monstresVaincus: int) -> Array:
	var out: Array = []
	var rubisTotal: int = 0
	var paliers: int = monstresVaincus / MONSTRES_PAR_PALIER_DEFIS
	for p in range(paliers + 1):
		if p > 0:
			rubisTotal += 5 * p
	out.append("Rubis cumulés : +" + str(rubisTotal))
	# Rune toutes les 5 palier pairs (pairs = 0,2,4...)
	if paliers % 2 == 0:
		out.append("Rune : +1 (palier pair)")
	out.append("Monstres vaincus : " + str(monstresVaincus))
	return out

func orPour(n: int) -> int:
	return min(2147483647, n * 2500 + n * n * 150)

func attributer(n: int) -> Array:
	var out: Array = []
	if n <= 0:
		out.append("Aucun monstre vaincu : aucune récompense.")
		return out
	var or_gain: int = orPour(n)
	out.append("Or : +" + str(or_gain))
	var rubis: int = maxi(1, int(n / 5.0))
	out.append("Rubis : +" + str(rubis))
	var tier_max: int = min(13, int(n / 10.0))
	out.append("Tier maximal atteint : " + str(tier_max))
	return out