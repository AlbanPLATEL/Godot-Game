extends Panel
class_name BourseUI

## Bourse des Échanges (port de BourseScreen + PlayerEconomie bourse) :
## placements or (24h +10 %, 3 jours +18 %, 7 jours +25 %), versement
## (int)min(MAX, round(montant*(1+taux))) ; cours des ressources rafraîchi toutes
## les 12h (achat/vente à 70 % de l'achat) ; emprunts de secours 5k/20k/50k avec
## dette (25 % de retenue sur les gains d'or via WalletScript.add_gold_gain).
## Adaptation documentée : le Java tire ses cours de son économie de marché — le hub
## les simule de façon déterministe par bucket de 12h (seed = bucket + hash du nom).

const ProfileScript := preload("res://scripts/profile.gd")
const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const WalletScript := preload("res://scripts/wallet.gd")

const HEURE := 3600000
const MAX_OR := 2147483647
const PLACEMENTS := [
	{"libelle": "24h", "duree_ms": 86400000, "taux": 0.10},
	{"libelle": "3 jours", "duree_ms": 259200000, "taux": 0.18},
	{"libelle": "7 jours", "duree_ms": 604800000, "taux": 0.25},
]
const RESSOURCES := ["peau_tannee", "morceau_bois", "lingot_cuivre", "lingot_fer",
	"lingot_or", "eclat_diamant", "fragment_adamantine", "cristal_etherium", "eclat_celestial",
	"noyau_infernal", "poussiere_astrale", "cristal_sinaris", "alliage_nerarium", "fragment_galactite"]
const BASES := {"peau_tannee": 5, "morceau_bois": 5, "lingot_cuivre": 12, "lingot_fer": 25,
	"lingot_or": 60, "eclat_diamant": 150, "fragment_adamantine": 400, "cristal_etherium": 900,
	"eclat_celestial": 2000, "noyau_infernal": 2600, "poussiere_astrale": 3200,
	"cristal_sinaris": 4200, "alliage_nerarium": 5500, "fragment_galactite": 8000}
const EMPRUNTS := [5000, 20000, 50000]

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const ROUGE := Color(1.0, 0.45, 0.45, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _refs: Dictionary = {}
var _montant: SpinBox


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -520.0
	offset_top = -410.0
	offset_right = 520.0
	offset_bottom = 410.0
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_rafraichir()


func close() -> void:
	visible = false


func esc() -> bool:
	return false


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	bg.border_color = CADRE
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 22.0
	root.offset_top = 16.0
	root.offset_right = -22.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)
	_refs["titre"] = _label("BOURSE DES ÉCHANGES", 26, OR)
	header.add_child(_refs["titre"])
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var close_btn: Button = _button("Fermer", Vector2(120, 40), CADRE)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	root.add_child(_label("Placez votre or, tradez des ressources (cours rafraîchis toutes les 12h) \
et empruntez en cas d'urgence.", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_refs["contenu"] = VBoxContainer.new()
	_refs["contenu"].add_theme_constant_override("separation", 8)
	scroll.add_child(_refs["contenu"])
	_refs["info"] = _label("", 14, VERT, HORIZONTAL_ALIGNMENT_CENTER)
	root.add_child(_refs["info"])
	_rafraichir()


func _rafraichir() -> void:
	if not _built:
		return
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()

	# --- or disponible + placements
	var or_ligne := HBoxContainer.new()
	or_ligne.alignment = BoxContainer.ALIGNMENT_CENTER
	or_ligne.add_child(_label("Or disponible : " + str(WalletScript.get_gold()), 18, OR))
	contenu.add_child(or_ligne)

	contenu.add_child(_label("Placements financiers (Livret d'Or)", 18, OR, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("Déposez de l'or pour 24h, 3 jours ou 7 jours : intérêts de 10 %, 18 % ou 25 %.", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	var depot := HBoxContainer.new()
	depot.alignment = BoxContainer.ALIGNMENT_CENTER
	depot.add_theme_constant_override("separation", 10)
	depot.add_child(_label("Montant :", 15, TEXTE))
	_montant = SpinBox.new()
	_montant.min_value = 1.0
	_montant.max_value = float(maxi(1, WalletScript.get_gold()))
	_montant.step = 100.0
	_montant.value = float(mini(1000, WalletScript.get_gold()))
	_montant.custom_minimum_size = Vector2(130, 0)
	_montant.allow_greater = false
	depot.add_child(_montant)
	for p: Dictionary in PLACEMENTS:
		var btn: Button = _button(str(p["libelle"]), Vector2(0, 40), CADRE)
		btn.pressed.connect(_placer.bind(float(p["taux"]), int(p["duree_ms"]), str(p["libelle"])))
		depot.add_child(btn)
	contenu.add_child(depot)

	var placements: Array = ProfileScript.get_placements()
	if placements.is_empty():
		contenu.add_child(_label("Aucun placement actif.", 14, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var maintenant: int = _maintenant()
		for i in range(placements.size()):
			var pl: Dictionary = placements[i]
			var fin: int = int(pl.get("debut_ms", 0)) + maxi(0, int(pl.get("duree_ms", 0)))
			var dispo: bool = maintenant >= fin
			var ligne := HBoxContainer.new()
			ligne.add_theme_constant_override("separation", 12)
			var txt := String(str(pl.get("libelle", "Placement"))) + " — " + str(int(pl.get("montant", 0))) + " or — "
			txt += ("disponible" if dispo else "reste " + _duree(fin - maintenant))
			txt += " — rapport : " + str(_versement(int(pl.get("montant", 0)), float(pl.get("taux", 0.0)))) + " or"
			ligne.add_child(_label(txt, 14, (VERT if dispo else TEXTE)))
			var fond := Control.new()
			fond.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ligne.add_child(fond)
			var encaisser: Button = _button("Encaisser", Vector2(0, 36), OR)
			encaisser.disabled = not dispo
			encaisser.pressed.connect(_encaisser.bind(i))
			ligne.add_child(encaisser)
			contenu.add_child(ligne)

	contenu.add_child(_label("Cours des ressources (bucket 12h)", 18, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var bucket: int = int(_maintenant() / (12 * HEURE))
	var scroll_cours := ScrollContainer.new()
	scroll_cours.custom_minimum_size = Vector2(0, 190)
	scroll_cours.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var table := VBoxContainer.new()
	table.add_theme_constant_override("separation", 4)
	for rid: String in RESSOURCES:
		var nom: String = ItemsCatalog.nom(rid)
		var cours: Dictionary = _cours(rid, bucket)
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var textes := VBoxContainer.new()
		textes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textes.add_child(_label(nom + "  (stock : " + str(WalletScript.get_item_quantite(nom)) + ")", 14, TEXTE))
		ligne.add_child(textes)
		ligne.add_child(_label("Achat " + str(int(cours["achat"])), 14, BLEU))
		ligne.add_child(_label("Vente " + str(int(cours["vente"])), 14, VERT))
		var acheter: Button = _button("Acheter", Vector2(95, 34), CADRE)
		acheter.pressed.connect(_acheter.bind(rid, int(cours["achat"])))
		ligne.add_child(acheter)
		var vendre: Button = _button("Vendre", Vector2(95, 34), CADRE)
		vendre.pressed.connect(_vendre.bind(rid, int(cours["vente"])))
		ligne.add_child(vendre)
		table.add_child(ligne)
	scroll_cours.add_child(table)
	contenu.add_child(scroll_cours)

	# --- emprunts
	contenu.add_child(_label("Emprunts de secours", 18, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var dette: int = ProfileScript.get_dette_secours()
	if dette > 0:
		contenu.add_child(_label("Dette en cours : " + str(dette) + " or — 25 % de vos gains d'or servent à la rembourser.", 14, ROUGE, HORIZONTAL_ALIGNMENT_CENTER))
		var remb := HBoxContainer.new()
		remb.alignment = BoxContainer.ALIGNMENT_CENTER
		var somme: int = mini(dette, WalletScript.get_gold())
		var btn_remb: Button = _button("Rembourser " + str(somme) + " or", Vector2(0, 42), OR)
		btn_remb.disabled = somme <= 0
		btn_remb.pressed.connect(_rembourser.bind(somme))
		remb.add_child(btn_remb)
		contenu.add_child(remb)
	else:
		var rangee := HBoxContainer.new()
		rangee.alignment = BoxContainer.ALIGNMENT_CENTER
		rangee.add_theme_constant_override("separation", 16)
		for montant: int in EMPRUNTS:
			var btn: Button = _button(str(montant) + " or", Vector2(0, 42), CADRE)
			btn.pressed.connect(_emprunter.bind(montant))
			rangee.add_child(btn)
		contenu.add_child(rangee)


# ------------------------------------------------------------------ placements

func _placer(taux: float, duree_ms: int, libelle: String) -> void:
	var montant: int = int(_montant.value)
	if montant <= 0:
		_info("Montant invalide.")
		return
	if not WalletScript.spend_gold(montant):
		_info("Or insuffisant.")
		return
	ProfileScript.add_placement({"libelle": libelle, "montant": montant,
		"debut_ms": _maintenant(), "duree_ms": maxi(0, duree_ms), "taux": taux})
	_info("Placement de " + str(montant) + " or enregistré (" + libelle + ").")
	_rafraichir()


func _encaisser(index: int) -> void:
	var placements: Array = ProfileScript.get_placements()
	if index < 0 or index >= placements.size():
		return
	var pl: Dictionary = placements[index]
	var versement: int = _versement(int(pl.get("montant", 0)), float(pl.get("taux", 0.0)))
	ProfileScript.remove_placement(index)
	WalletScript.add_gold_gain(versement)
	_info("Placement encaissé : +" + str(versement) + " or.")
	_rafraichir()


func _versement(montant: int, taux: float) -> int:
	return int(mini(MAX_OR, roundi(float(montant) * (1.0 + taux))))


func _duree(ms: int) -> String:
	var total_min: int = int(ms / 60000)
	var heures: int = int(total_min / 60)
	var minutes: int = total_min % 60
	if heures > 0:
		return str(heures) + "h" + str(minutes) + "m"
	return str(minutes) + "m"


# ------------------------------------------------------------------ cours

func _cours(id_ressource: String, bucket: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = bucket * 2654435761 + str(id_ressource).hash()
	var base: float = float(int(BASES.get(id_ressource, 10)))
	var facteur: float = 0.7 + rng.randf() * 0.7
	var achat: int = maxi(1, int(roundi(base * facteur)))
	var vente: int = maxi(1, int(achat * 0.7))
	return {"achat": achat, "vente": vente}


func _acheter(id_ressource: String, prix: int) -> void:
	var nom: String = ItemsCatalog.nom(id_ressource)
	if not WalletScript.spend_gold(prix):
		_info("Or insuffisant pour acheter 1 " + nom + ".")
		return
	if not WalletScript.inventaire_peut_ajouter(nom):
		WalletScript.add_gold(prix)
		_info("Inventaire plein.")
		return
	WalletScript.add_item(nom, 1)
	_info("Acheté : 1 " + nom + " pour " + str(prix) + " or.")
	_rafraichir()


func _vendre(id_ressource: String, prix: int) -> void:
	var nom: String = ItemsCatalog.nom(id_ressource)
	if WalletScript.get_item_quantite(nom) <= 0:
		_info("Aucun stock de " + nom + ".")
		return
	WalletScript.add_item(nom, -1)
	WalletScript.add_gold_gain(prix)
	_info("Vendu : 1 " + nom + " pour " + str(prix) + " or.")
	_rafraichir()


# ------------------------------------------------------------------ emprunts

func _emprunter(montant: int) -> void:
	if ProfileScript.get_dette_secours() > 0:
		_info("Vous avez déjà une dette en cours.")
		return
	WalletScript.add_gold(montant)
	ProfileScript.set_dette_secours(montant)
	_info("Emprunt de " + str(montant) + " or contracté.")
	_rafraichir()


func _rembourser(somme: int) -> void:
	if somme <= 0:
		_info("Or insuffisant pour rembourser.")
		return
	if not WalletScript.spend_gold(somme):
		_info("Or insuffisant pour rembourser.")
		return
	ProfileScript.set_dette_secours(maxi(0, ProfileScript.get_dette_secours() - somme))
	_info("Remboursement de " + str(somme) + " or.")
	_rafraichir()


func _info(t: String) -> void:
	if _refs.has("info"):
		_refs["info"].text = t


func _maintenant() -> int:
	return Time.get_ticks_msec()


# ------------------------------------------------------------------ helpers

func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, min_size: Vector2, border: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	if min_size != Vector2.ZERO:
		btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var bg: Color = Color(0.09, 0.11, 0.22, 1.0)
	btn.add_theme_stylebox_override("normal", _boite(bg, border))
	btn.add_theme_stylebox_override("hover", _boite(bg.lightened(0.12), border))
	btn.add_theme_stylebox_override("pressed", _boite(bg.darkened(0.10), border))
	btn.add_theme_stylebox_override("focus", _boite(bg, border))
	btn.add_theme_stylebox_override("disabled", _boite(Color(0.07, 0.08, 0.13, 1.0), Color(0.25, 0.27, 0.33, 1.0)))
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", TEXTE)
	btn.add_theme_color_override("font_disabled_color", GRIS)
	btn.add_theme_font_size_override("font_size", 16)
	return btn


func _boite(fond: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fond
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb
