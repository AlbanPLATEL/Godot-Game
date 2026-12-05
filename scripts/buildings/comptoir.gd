extends Panel
class_name ComptoirUI

## Comptoir des Recyclages (port de ComptoirRecyclagesScreen) :
## désassemblage d'équipement — 1 matériau par pièce (×2 à partir de Légendaire),
## 35 % de fragment d'adamantine à partir de Rare, 18 % de cristal d'etherium à
## partir d'Épique ; conversions de matériaux 10:1 en chaîne.
## Adaptations documentées : les runes serties ne sont pas modélisées (aucune
## extraction) ; l'inventaire du hub est indexé par nom d'objet (un nom = un slot).

const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const WalletScript := preload("res://scripts/wallet.gd")

const MATERIAUX := {
	"cuir": "peau_tannee", "bois": "morceau_bois", "cuivre": "lingot_cuivre",
	"fer": "lingot_fer", "or": "lingot_or", "diamant": "eclat_diamant",
	"adamantine": "fragment_adamantine", "etherium": "cristal_etherium",
	"celestial": "eclat_celestial", "infernal": "noyau_infernal",
	"astral": "poussiere_astrale", "sinaris": "cristal_sinaris",
	"nerarium": "alliage_nerarium", "galactite": "fragment_galactite",
	"cieux": "eclat_celestial", "enfers": "noyau_infernal",
}
const CONVERSIONS := [
	{"source": "morceau_bois", "dest": "planche_bois", "texte": "10 morceaux de bois -> 1 planche"},
	{"source": "lingot_cuivre", "dest": "lingot_fer", "texte": "10 lingots de cuivre -> 1 lingot de fer"},
	{"source": "lingot_fer", "dest": "lingot_or", "texte": "10 lingots de fer -> 1 lingot d'or"},
	{"source": "lingot_or", "dest": "eclat_diamant", "texte": "10 lingots d'or -> 1 éclat de diamant"},
	{"source": "eclat_diamant", "dest": "fragment_adamantine", "texte": "10 éclats de diamant -> 1 fragment d'adamantine"},
	{"source": "fragment_adamantine", "dest": "cristal_etherium", "texte": "10 fragments d'adamantine -> 1 cristal d'etherium"},
]
const RECYCLABLE := ["ARME", "BOUCLIER", "TETE", "TORSE", "JAMBES", "BOTTES", "BAGUE", "COLLIER"]

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _selection: Array = []
var _refs: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -560.0
	offset_top = -390.0
	offset_right = 560.0
	offset_bottom = 390.0
	_rng.seed = Time.get_ticks_msec()
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_selection = []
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
	root.offset_top = 18.0
	root.offset_right = -22.0
	root.offset_bottom = -16.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)
	_refs["titre"] = _label("COMPTOIR DES RECYCLAGES", 26, OR)
	header.add_child(_refs["titre"])
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var close_btn: Button = _button("Fermer", Vector2(120, 40), CADRE)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_refs["contenu"] = VBoxContainer.new()
	_refs["contenu"].add_theme_constant_override("separation", 8)
	scroll.add_child(_refs["contenu"])
	_refs["info"] = _label("", 14, VERT)
	root.add_child(_refs["info"])
	_rafraichir()


# ------------------------------------------------------------------ vue

func _rafraichir() -> void:
	if not _built:
		return
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()

	contenu.add_child(_label("Désassemblage d'équipement — 1 matériau par pièce (×2 Légendaire), \
35 % de fragment d'adamantine dès Rare, 18 % de cristal d'etherium dès Épique.", 14, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	var noms: Array = []
	var entries := {}
	for nom: Variant in WalletScript.get_inventory().keys():
		var entry: Dictionary = ItemsCatalog.trouver_par_nom(str(nom))
		if entry.is_empty():
			continue
		if not RECYCLABLE.has(str(entry.get("categorie", "")).to_upper()):
			continue
		noms.append(str(nom))
		entries[str(nom)] = entry
	noms.sort()

	if noms.is_empty():
		contenu.add_child(_label("Aucun équipement à recycler dans votre sac.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var scroll_eq := ScrollContainer.new()
		scroll_eq.custom_minimum_size = Vector2(0, 220)
		scroll_eq.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var liste := VBoxContainer.new()
		liste.add_theme_constant_override("separation", 4)
		for nom: String in noms:
			var entry: Dictionary = entries[nom]
			var ligne := HBoxContainer.new()
			ligne.add_theme_constant_override("separation", 10)
			var toggle := Button.new()
			toggle.text = str(entry.get("nom", nom)) + " [" + ItemsCatalog.rarete_nom(str(entry.get("rarete", "C"))) + "]"
			toggle.toggle_mode = true
			toggle.button_pressed = _selection.has(nom)
			toggle.focus_mode = Control.FOCUS_NONE
			toggle.custom_minimum_size = Vector2(430, 38)
			toggle.add_theme_stylebox_override("normal", _boite(Color(0.09, 0.11, 0.22, 1.0), ZONE_BORDER))
			toggle.add_theme_stylebox_override("hover", _boite(Color(0.12, 0.14, 0.26, 1.0), ZONE_BORDER))
			toggle.add_theme_stylebox_override("pressed", _boite(Color(0.16, 0.14, 0.08, 1.0), OR))
			toggle.add_theme_stylebox_override("focus", _boite(Color(0.09, 0.11, 0.22, 1.0), ZONE_BORDER))
			toggle.add_theme_color_override("font_color", TEXTE)
			toggle.add_theme_color_override("font_hover_color", TEXTE)
			toggle.add_theme_color_override("font_pressed_color", OR)
			toggle.add_theme_font_size_override("font_size", 14)
			toggle.toggled.connect(_toggle_item.bind(nom))
			ligne.add_child(toggle)
			var fond := Control.new()
			fond.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ligne.add_child(fond)
			liste.add_child(ligne)
		scroll_eq.add_child(liste)
		contenu.add_child(scroll_eq)

	var barre := HBoxContainer.new()
	barre.alignment = BoxContainer.ALIGNMENT_CENTER
	barre.add_theme_constant_override("separation", 20)
	var tout: Button = _button("Tout sélectionner", Vector2(0, 42), CADRE)
	tout.pressed.connect(_tout_selectionner)
	barre.add_child(tout)
	var recycler: Button = _button("Recycler la sélection (" + str(_selection.size()) + ")", Vector2(0, 42), OR)
	recycler.disabled = _selection.is_empty()
	recycler.pressed.connect(_recycler)
	barre.add_child(recycler)
	contenu.add_child(barre)
	contenu.add_child(_label("Les runes serties ne sont pas extraites (non modélisé dans le hub).", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	contenu.add_child(_label("Conversion de matériaux (10 unités -> 1 unité de palier supérieur)", 18, OR))
	for conv: Dictionary in CONVERSIONS:
		var source: String = str(conv["source"])
		var dest: String = str(conv["dest"])
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var textes := VBoxContainer.new()
		textes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textes.add_child(_label(str(conv["texte"]), 15, TEXTE))
		textes.add_child(_label("En stock : " + str(WalletScript.get_item_quantite(ItemsCatalog.nom(source))), 13, GRIS))
		ligne.add_child(textes)
		var btn: Button = _button("Convertir", Vector2(130, 40), CADRE)
		btn.pressed.connect(_convertir.bind(source, dest))
		ligne.add_child(btn)
		contenu.add_child(ligne)


# ------------------------------------------------------------------ actions

func _toggle_item(actif: bool, nom: String) -> void:
	if actif:
		if not _selection.has(nom):
			_selection.append(nom)
	else:
		_selection.erase(nom)


func _tout_selectionner() -> void:
	_selection = []
	for nom: Variant in WalletScript.get_inventory().keys():
		var entry: Dictionary = ItemsCatalog.trouver_par_nom(str(nom))
		if entry.is_empty():
			continue
		if RECYCLABLE.has(str(entry.get("categorie", "")).to_upper()):
			_selection.append(str(nom))
	_rafraichir()


## Port du désassemblage : matériau du palier de l'objet (×2 Légendaire),
## 35 % de fragment d'adamantine dès Rare, 18 % de cristal d'etherium dès Épique.
func _recycler() -> void:
	if _selection.is_empty():
		_info("Sélectionnez au moins un équipement.")
		return
	var total: int = 0
	for nom: String in _selection.duplicate():
		if WalletScript.get_item_quantite(nom) <= 0:
			continue
		var entry: Dictionary = ItemsCatalog.trouver_par_nom(nom)
		if entry.is_empty():
			continue
		var rang: int = ItemsCatalog.rarete_rang(str(entry.get("rarete", "C")))
		WalletScript.add_item(nom, -1)
		_donner(_materiau(str(entry.get("id", ""))), 2 if rang >= 4 else 1)
		if rang >= 2 and _rng.randf() < 0.35:
			_donner("fragment_adamantine", 1)
		if rang >= 3 and _rng.randf() < 0.18:
			_donner("cristal_etherium", 1)
		total += 1
	_selection = []
	_info(str(total) + " équipement(s) recyclé(s).")
	_rafraichir()


func _materiau(id: String) -> String:
	var tokens: PackedStringArray = str(id).split("_")
	for t: String in tokens:
		if MATERIAUX.has(t):
			return str(MATERIAUX[t])
	return "peau_tannee"


func _donner(id: String, quantite: int) -> void:
	var entry: Dictionary = ItemsCatalog.get_by_id(id)
	if entry.is_empty():
		return
	WalletScript.add_item(str(entry.get("nom", "")), quantite)


## Port des conversions 10:1 (la source est retirée avant l'ajout de la destination).
func _convertir(source: String, dest: String) -> void:
	var dest_entry: Dictionary = ItemsCatalog.get_by_id(dest)
	var source_nom: String = ItemsCatalog.nom(source)
	if dest_entry.is_empty() or WalletScript.get_item_quantite(source_nom) < 10:
		_info("Il faut 10 unités pour convertir.")
		return
	var dest_nom: String = str(dest_entry.get("nom", ""))
	if not WalletScript.inventaire_peut_ajouter(dest_nom):
		_info("Inventaire plein.")
		return
	WalletScript.add_item(source_nom, -10)
	WalletScript.add_item(dest_nom, 1)
	_info("Conversion réussie : +1 " + dest_nom + ".")
	_rafraichir()


func _info(t: String) -> void:
	if _refs.has("info"):
		_refs["info"].text = t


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
