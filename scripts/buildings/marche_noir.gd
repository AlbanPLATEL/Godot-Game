extends Panel
class_name MarcheNoirUI

## Marché Noir (port de BoutiqueScreen, type MARCHE_NOIR) :
## - onglets Reliques / Bijoux interdits / Ressources cosmiques / Troc (8 échanges) ;
## - revente des minerais et runes à 70 % du prix d'achat (TAUX_REVENTE 0.7).
## Achats débités à l'or brut (setOR Java). Le suivi des succès ("Marchand Fidèle",
## "Troqueur", "Client du Marché Noir") n'est pas filé dans cette adaptation.

const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const WalletScript := preload("res://scripts/wallet.gd")

const FRAME_COLOR := Color(0.95, 0.66, 0.22, 1.0)
const TITLE_COLOR := Color(1.0, 0.86, 0.35, 1.0)
const GOLD_COLOR := Color(1.0, 0.82, 0.25, 1.0)
const PRICE_COLOR := Color(0.35, 0.90, 0.45, 1.0)
const TEXT_COLOR := Color(0.92, 0.94, 1.0, 1.0)
const MUTED_COLOR := Color(0.62, 0.66, 0.78, 1.0)
const TAB_BORDER := Color(0.25, 0.38, 0.66, 1.0)
const BUY_BORDER := Color(0.95, 0.80, 0.20, 1.0)
const VERT := Color(0.45, 1.0, 0.55, 1.0)
const SAUMON := Color(1.0, 0.45, 0.35, 1.0)
const VERT_CLAIR := Color(0.54, 0.94, 0.67, 1.0)   # 86EFAC
const CBD5E1 := Color(0.79, 0.83, 0.88, 1.0)
const TROC_PURPLE := Color(0.49, 0.23, 0.93, 1.0)  # 7C3AED

const RELIQUES := ["bouclier_athena", "bottes_hermes", "dague_vol_or", "cape_aventurier_dechu"]
const BIJOUX_INTERDITS := [
	"bague_celestial", "collier_celestial", "bague_infernal", "collier_infernal",
	"bague_astral", "collier_astral", "bague_sinaris", "collier_sinaris",
	"bague_nerarium", "collier_nerarium", "bague_galactite", "collier_galactite",
]
const RESSOURCES_COSMIQUES := ["noyau_infernal", "poussiere_astrale", "cristal_sinaris", "alliage_nerarium", "fragment_galactite"]
const REVENDABLES := [
	"lingot_cuivre", "lingot_fer", "lingot_or", "eclat_diamant", "fragment_adamantine",
	"cristal_etherium", "eclat_celestial", "noyau_infernal", "poussiere_astrale",
	"cristal_sinaris", "alliage_nerarium", "fragment_galactite",
]
const TAUX_REVENTE := 0.7

## Échanges du troc (port du record Troc de BoutiqueScreen).
const TROC_DEFS := [
	{"q": 1, "lib": "Rune élémentaire (au choix)", "runes": true, "recu": "poussiere_astrale", "n": 5},
	{"q": 2, "lib": "Runes élémentaires (au choix)", "runes": true, "recu": "alliage_nerarium", "n": 3},
	{"q": 3, "lib": "Runes élémentaires (au choix)", "runes": true, "recu": "fragment_galactite", "n": 150},
	{"q": 100, "lib": "Lingots d'Or", "ids": ["lingot_or"], "recu": "eclat_diamant", "n": 10},
	{"q": 50, "lib": "Éclats de Diamant", "ids": ["eclat_diamant"], "recu": "cristal_etherium", "n": 5},
	{"q": 100, "lib": "Cristaux d'Etherium", "ids": ["cristal_etherium"], "recu": "noyau_infernal", "n": 10},
	{"q": 100, "lib": "Noyaux Infernaux", "ids": ["noyau_infernal"], "recu": "poussiere_astrale", "n": 10},
	{"q": 200, "lib": "Cristaux de Sinaris", "ids": ["cristal_sinaris"], "recu": "alliage_nerarium", "n": 10},
]

var _built: bool = false
var _current_tab: String = ""
var _gold_label: Label
var _message: Label
var _grid: GridContainer
var _troc_box: VBoxContainer
var _ventes_box: VBoxContainer
var _tab_buttons: Array = []
var _tabs: Array = []


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -560.0
	offset_top = -350.0
	offset_right = 560.0
	offset_bottom = 350.0
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_update_gold()
	_refresh_ventes()
	if _current_tab.is_empty():
		_show_tab("Reliques")


func close() -> void:
	visible = false


func esc() -> bool:
	return false


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	_build_style()
	_build_layout()
	_build_tabs()


func _build_style() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	bg.border_color = FRAME_COLOR
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)


func _build_layout() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 22.0
	root.offset_top = 18.0
	root.offset_right = -22.0
	root.offset_bottom = -16.0
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 22)
	root.add_child(header)
	header.add_child(_label("MARCHÉ NOIR", 30, TITLE_COLOR))
	_gold_label = _label("", 18, GOLD_COLOR)
	_gold_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_gold_label)
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var close_btn: Button = _button("Fermer", Vector2(120, 40), FRAME_COLOR)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 8)
	root.add_child(tab_bar)
	tab_bar.add_child(_label("Onglets :", 15, MUTED_COLOR))
	_tabs = [
		{"key": "Reliques", "label": "Reliques"},
		{"key": "Bijoux interdits", "label": "Bijoux interdits"},
		{"key": "Ressources cosmiques", "label": "Ressources cosmiques"},
		{"key": "Troc", "label": "Troc"},
	]
	for t: Dictionary in _tabs:
		var btn: Button = _button(str(t["label"]), Vector2(0, 42), TAB_BORDER)
		btn.toggle_mode = true
		btn.pressed.connect(_show_tab.bind(str(t["key"])))
		tab_bar.add_child(btn)
		_tab_buttons.append(btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_troc_box = VBoxContainer.new()
	_troc_box.add_theme_constant_override("separation", 6)
	_troc_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_troc_box.visible = false
	scroll.add_child(_troc_box)

	var ventes_titre := _label("Revendre minerais et runes (contre de l'or)", 16, TITLE_COLOR)
	root.add_child(ventes_titre)
	var ventes_scroll := ScrollContainer.new()
	ventes_scroll.custom_minimum_size = Vector2(0, 108)
	ventes_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(ventes_scroll)
	_ventes_box = VBoxContainer.new()
	_ventes_box.add_theme_constant_override("separation", 4)
	ventes_scroll.add_child(_ventes_box)

	_message = _label("", 15, MUTED_COLOR)
	root.add_child(_message)


func _build_tabs() -> void:
	pass


func _show_tab(key: String) -> void:
	_current_tab = key
	for i: int in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		var est_actif: bool = str(_tabs[i]["key"]) == key
		btn.set_pressed_no_signal(est_actif)
		_apply_button_style(btn, BUY_BORDER if est_actif else TAB_BORDER, est_actif)
	_message.text = ""
	if key == "Troc":
		_grid.visible = false
		_troc_box.visible = true
		_fill_troc()
	else:
		_troc_box.visible = false
		_grid.visible = true
		_fill_grid(key)
	_refresh_ventes()
	_update_gold()


func _ids_pour_onglet(key: String) -> Array:
	if key == "Reliques":
		return RELIQUES
	if key == "Bijoux interdits":
		return BIJOUX_INTERDITS
	if key == "Ressources cosmiques":
		return RESSOURCES_COSMIQUES
	return []


func _fill_grid(key: String) -> void:
	for child: Node in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for id: String in _ids_pour_onglet(key):
		if ItemsCatalog.get_by_id(id).is_empty():
			continue
		_grid.add_child(_build_card(id))


func _build_card(id: String) -> PanelContainer:
	var rarete: String = ItemsCatalog.rarete(id)
	var couleur: Color = ItemsCatalog.rarete_couleur(rarete)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(252, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.13, 0.20, 1.0)
	sb.border_color = couleur
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	card.add_theme_stylebox_override("panel", sb)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)

	var icone: TextureRect = _icone(id, 80)
	box.add_child(icone)

	var nom_label: Label = _label(ItemsCatalog.nom(id), 17, GOLD_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	nom_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(nom_label)

	box.add_child(_label(ItemsCatalog.rarete_nom(rarete), 13, couleur, HORIZONTAL_ALIGNMENT_CENTER))

	var desc: Label = _label(ItemsCatalog.description(id), 14, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(228, 72)
	box.add_child(desc)

	box.add_child(_label(str(ItemsCatalog.prix(id)) + " Or", 17, PRICE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))

	var qty_row := HBoxContainer.new()
	qty_row.alignment = BoxContainer.ALIGNMENT_CENTER
	qty_row.add_theme_constant_override("separation", 8)
	qty_row.add_child(_label("Qté :", 15, TEXT_COLOR))
	var spin := SpinBox.new()
	spin.min_value = 1
	spin.max_value = 99
	spin.step = 1
	spin.value = 1
	spin.rounded = true
	spin.custom_minimum_size = Vector2(96, 34)
	spin.get_line_edit().alignment = HORIZONTAL_ALIGNMENT_CENTER
	qty_row.add_child(spin)
	box.add_child(qty_row)

	var buy: Button = _button("Acheter", Vector2(150, 40), BUY_BORDER)
	buy.pressed.connect(_on_buy.bind(id, spin))
	box.add_child(buy)
	return card


func _on_buy(id: String, spin: SpinBox) -> void:
	var qty: int = maxi(1, int(spin.value))
	var cout: int = ItemsCatalog.prix(id) * qty
	var nom: String = ItemsCatalog.nom(id)
	if cout > int(WalletScript.get_gold()):
		_message.text = "Vous n'avez pas assez d'or pour cet achat."
		_message.add_theme_color_override("font_color", SAUMON)
		return
	var nouvel_emplacement: bool = int(WalletScript.get_item_quantite(nom)) == 0
	if nouvel_emplacement and WalletScript.inventory_slots() >= WalletScript.inventory_cap():
		_message.text = "Votre inventaire est plein."
		_message.add_theme_color_override("font_color", SAUMON)
		return
	WalletScript.spend_gold(cout)
	WalletScript.add_item(nom, qty)
	_message.text = "Achat effectué : " + str(qty) + " x " + nom + "."
	_message.add_theme_color_override("font_color", VERT)
	_update_gold()
	_refresh_ventes()


# ------------------------------------------------------------------ troc

func _fill_troc() -> void:
	for child: Node in _troc_box.get_children():
		_troc_box.remove_child(child)
		child.queue_free()
	for def: Dictionary in TROC_DEFS:
		_troc_box.add_child(_build_troc_line(def))


func _build_troc_line(def: Dictionary) -> PanelContainer:
	var recu_id: String = str(def["recu"])
	var recu_nom: String = _id_nom(recu_id)
	var possede: int = _quantite_totale(def)

	var ligne := PanelContainer.new()
	ligne.custom_minimum_size = Vector2(0, 64)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.13, 0.20, 1.0)
	sb.border_color = TROC_PURPLE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	ligne.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	ligne.add_child(row)
	row.add_child(_icone(recu_id, 48))
	var texte := _label(
		str(int(def["q"])) + " " + str(def["lib"]) + "  ->  " + str(int(def["n"])) + " " + recu_nom
		+ "  (vous : " + str(possede) + ")", 15, TEXT_COLOR)
	texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texte)
	var echange: Button = _button("Échanger", Vector2(140, 40), TROC_PURPLE)
	echange.disabled = possede < int(def["q"])
	echange.pressed.connect(_on_troc.bind(def))
	row.add_child(echange)
	return ligne


func _on_troc(def: Dictionary) -> void:
	var recu_id: String = str(def["recu"])
	var recu_nom: String = _id_nom(recu_id)
	if _quantite_totale(def) < int(def["q"]):
		_message.text = "Ressources insuffisantes pour ce troc."
		_message.add_theme_color_override("font_color", SAUMON)
		return
	var restante: int = int(def["q"])
	if bool(def.get("runes", false)):
		for id_rune: String in ItemsCatalog.runes_ids():
			if restante <= 0:
				break
			var nom_rune: String = ItemsCatalog.rune_par_id(id_rune).get("nom", "")
			if nom_rune.is_empty():
				continue
			var prise: int = mini(restante, int(WalletScript.get_item_quantite(nom_rune)))
			if prise > 0:
				WalletScript.add_item(nom_rune, -prise)
				restante -= prise
	else:
		for id_src: String in def.get("ids", []):
			if restante <= 0:
				break
			var nom_src: String = _id_nom(id_src)
			var prise: int = mini(restante, int(WalletScript.get_item_quantite(nom_src)))
			if prise > 0:
				WalletScript.add_item(nom_src, -prise)
				restante -= prise
	if restante <= 0:
		if ItemsCatalog.get_by_id(recu_id).is_empty() and ItemsCatalog.rune_par_id(recu_id).is_empty():
			restante = int(def["n"])
		else:
			WalletScript.add_item(recu_nom, int(def["n"]))
			restante = 0
	_message.text = "Troc effectué : " + str(int(def["n"])) + " x " + recu_nom + "."
	_message.add_theme_color_override("font_color", VERT)
	_fill_troc()
	_refresh_ventes()
	_update_gold()


# ------------------------------------------------------------------ revente

func _refresh_ventes() -> void:
	for child: Node in _ventes_box.get_children():
		_ventes_box.remove_child(child)
		child.queue_free()
	var inventaire: Dictionary = WalletScript.get_inventory()
	var lignes: Array = []
	for nom_item: Variant in inventaire.keys():
		var entry: Dictionary = ItemsCatalog.trouver_par_nom(str(nom_item))
		if entry.is_empty():
			continue
		var id: String = str(entry.get("id", ""))
		var est_rune: bool = str(entry.get("categorie", "")) == "RUNE"
		if not est_rune and not REVENDABLES.has(id):
			continue
		lignes.append({"nom": str(nom_item), "qty": int(inventaire[nom_item]), "prix": _prix_vente(entry)})
	if lignes.is_empty():
		_ventes_box.add_child(_label("Rien à revendre.", 15, CBD5E1))
		return
	for l: Dictionary in lignes:
		_ventes_box.add_child(_build_vente_row(str(l["nom"]), int(l["qty"]), int(l["prix"])))


func _build_vente_row(nom: String, qty: int, prix_vente: int) -> HBoxContainer:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 12)
	ligne.add_child(_label(nom + " x" + str(qty), 15, TEXT_COLOR))
	var prix_label: Label = _label(str(prix_vente) + " Or / unité", 15, VERT_CLAIR)
	prix_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ligne.add_child(prix_label)
	var tout: Button = _button("Vendre tout", Vector2(120, 34), TAB_BORDER)
	tout.pressed.connect(_on_vendre.bind(nom, qty, prix_vente, true))
	ligne.add_child(tout)
	var un: Button = _button("Vendre 1", Vector2(100, 34), TAB_BORDER)
	un.pressed.connect(_on_vendre.bind(nom, 1, prix_vente, false))
	ligne.add_child(un)
	return ligne


func _on_vendre(nom: String, qty: int, prix_vente: int, tout: bool) -> void:
	var disponible: int = int(WalletScript.get_item_quantite(nom))
	if tout:
		qty = disponible
	if qty <= 0 or disponible <= 0:
		return
	WalletScript.add_item(nom, -qty)
	var gain: int = prix_vente * qty
	WalletScript.add_gold_gain(gain)
	if tout:
		_message.text = "Vendu : " + str(qty) + " x " + nom + " pour " + str(gain) + " Or."
	else:
		_message.text = "Vendu : " + nom + " pour " + str(prix_vente) + " Or."
	_message.add_theme_color_override("font_color", VERT)
	_update_gold()
	_refresh_ventes()


func _prix_vente(entry: Dictionary) -> int:
	var prix: int = int(entry.get("prix", 0))
	return maxi(1, int(round(float(prix) * TAUX_REVENTE)))


# ------------------------------------------------------------------ helpers ids

## Nom d'affichage d'un identifiant (objet ou rune).
func _id_nom(id: String) -> String:
	var rune: Dictionary = ItemsCatalog.rune_par_id(id)
	if not rune.is_empty():
		return str(rune.get("nom", id))
	return ItemsCatalog.nom(id)


## Quantité totale possédée pour une liste d'identifiants (port de getQuantiteTotale).
func _quantite_totale(def: Dictionary) -> int:
	var total: int = 0
	if bool(def.get("runes", false)):
		for id_rune: String in ItemsCatalog.runes_ids():
			total += int(WalletScript.get_item_quantite(ItemsCatalog.rune_par_id(id_rune).get("nom", "")))
	else:
		for id_src: String in def.get("ids", []):
			total += int(WalletScript.get_item_quantite(_id_nom(id_src)))
	return total


func _icone(id: String, taille: int) -> TextureRect:
	var icone := TextureRect.new()
	icone.custom_minimum_size = Vector2(taille, taille)
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chemin: String = ItemsCatalog.icone_path(id)
	if chemin.is_empty():
		chemin = ItemsCatalog.rune_icone(id)
	if not chemin.is_empty() and ResourceLoader.exists(chemin):
		icone.texture = load(chemin)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.14, 0.22, 1.0)
		sb.border_color = Color(0.35, 0.38, 0.50, 1.0)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		icone.add_theme_stylebox_override("panel", sb)
	return icone


func _update_gold() -> void:
	if _gold_label != null:
		_gold_label.text = "Or : " + str(WalletScript.get_gold())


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
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	_apply_button_style(btn, border, false)
	return btn


func _btn_box(border: Color, bg: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb


func _apply_button_style(btn: Button, border: Color, selected: bool) -> void:
	var bg: Color = Color(0.14, 0.18, 0.34, 1.0) if selected else Color(0.09, 0.11, 0.22, 1.0)
	btn.add_theme_stylebox_override("normal", _btn_box(border, bg))
	btn.add_theme_stylebox_override("hover", _btn_box(border, bg.lightened(0.12)))
	btn.add_theme_stylebox_override("pressed", _btn_box(border, bg.darkened(0.10)))
	btn.add_theme_stylebox_override("focus", _btn_box(border, bg))
	btn.add_theme_stylebox_override("disabled", _btn_box(Color(0.25, 0.27, 0.33, 1.0), Color(0.07, 0.08, 0.13, 1.0)))
	var font_color: Color = GOLD_COLOR if selected else TEXT_COLOR
	btn.add_theme_color_override("font_color", font_color)
	btn.add_theme_color_override("font_hover_color", font_color)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.55, 1.0))
	btn.add_theme_font_size_override("font_size", 16)
