extends RefCounted
class_name CarteAstrale

## Portage de CarteAstrale.java — map 1100×560, LARGEUR_CARTE=1100/HAUTEUR=560/TAILLE_NOEUD=62.
## Nœuds positionnés x=550+(idx-(n-1)/2)*230, y=40+c*80, lien manhattan 46.5.
## Survol hover; retour bouton.

const LARGEUR_CARTE := 1100
const HAUTEUR_CARTE := 560
const TAILLE_NOEUD := 62
const DEPL_X_BASE := 550
const DEPL_Y_BASE := 40
const PAS_X := 230
const PAS_Y := 80
const LIEN_MANHATTAN := 46.5

func positionNoeud(idx: int, n: int, couche: int) -> Vector2:
	var nbDonjons: int = n
	var idxCentral: float = idx - (nbDonjons - 1) / 2.0
	return Vector2(DEPL_X_BASE + idxCentral * PAS_X, DEPL_Y_BASE + couche * PAS_Y)

func positionNoeudRelatif(idx: int, n: int, couche: int) -> Vector2:
	# Renvoie la position relative au centre de la carte
	var pos := positionNoeud(idx, n, couche)
	return pos - Vector2(LARGEUR_CARTE / 2.0, HAUTEUR_CARTE / 2.0)