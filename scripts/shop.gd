extends Panel
class_name ShopUI

## Boutique générique (maquettes Boutique / Alchimiste) :
## en-tête (titre + or), onglets de catégories, grille de cartes colorées par rareté
## (icône, nom, rareté, description, prix, quantité, Acheter).
## Les achats débitent le portefeuille partagé (Wallet) et ajoutent les objets à l'inventaire.

@export var manifest_path: String = "res://assets/generated/shop_items/manifest.json"
@export var store_title: String = "Boutique"
@export var category_order: PackedStringArray = PackedStringArray(["armes", "casques", "plastrons", "jambieres", "bottes", "outils", "utilitaires"])
@export var category_labels: PackedStringArray = PackedStringArray(["Armes", "Casque", "Plastron", "Jambières", "Bottes", "Outils", "Utilitaires"])
@export var columns: int = 4

const FRAME_COLOR := Color(0.95, 0.66, 0.22, 1.0)
const TITLE_COLOR := Color(1.0, 0.86, 0.35, 1.0)
const GOLD_COLOR := Color(1.0, 0.82, 0.25, 1.0)
const PRICE_COLOR := Color(0.35, 0.90, 0.45, 1.0)
const TEXT_COLOR := Color(0.92, 0.94, 1.0, 1.0)
const MUTED_COLOR := Color(0.62, 0.66, 0.78, 1.0)
const TAB_BORDER := Color(0.25, 0.38, 0.66, 1.0)
const BUY_BORDER := Color(0.95, 0.80, 0.20, 1.0)

## Raretés officielles du catalogue (Commun → Astral), résolues par le nom de l'objet :
## items.json / runes d'abord, puis l'échelle des matériaux du catalogue, puis
## (repli) le prix pour les objets hors catalogue (œufs, clés, utilitaires…).
const ItemsCatalogScript := preload("res://scripts/items_catalog.gd")

## Catégories d'items.json dont la rareté est certifiée par le catalogue.
const RESOLVED_CATEGORIES: Array = [
	"ARME", "TETE", "TORSE", "JAMBES", "BOTTES", "BOUCLIER", "CONSOMMABLE", "OUTIL", "RUNE",
]

## Échelle des matériaux du catalogue (du plus commun au plus rare).
const MATERIAL_RARITY: Array = [
	{"keys": ["enfers"], "code": "DEMONIAQUE"},
	{"keys": ["infernal"], "code": "DEMONIAQUE"},
	{"keys": ["celest", "cieux"], "code": "CELESTE"},
	{"keys": ["adamantine"], "code": "LEGENDAIRE"},
	{"keys": ["etherium"], "code": "MYTHIQUE"},
	{"keys": ["diamant"], "code": "EPIC"},
	{"keys": ["or"], "code": "RARE"},
	{"keys": ["cuivre", "fer"], "code": "PEU_COMMUN"},
	{"keys": ["astral"], "code": "GRAVITATIONNEL"},
	{"keys": ["sinaris"], "code": "GALACTIQUE"},
	{"keys": ["nerarium"], "code": "COSMIQUE"},
	{"keys": ["galactite"], "code": "ASTRAL"},
	{"keys": ["cuir", "bois"], "code": "COMMUN"},
]

## Repli : rareté déduite du prix (objets hors catalogue : œufs, clés…).
const RARITY_TIERS: Array = [
	{"max": 100, "label": "Commun", "color": Color(0.62, 0.62, 0.62, 1.0)},
	{"max": 600, "label": "Peu commun", "color": Color(0.35, 0.80, 0.40, 1.0)},
	{"max": 2000, "label": "Rare", "color": Color(0.30, 0.60, 1.00, 1.0)},
	{"max": 6000, "label": "Épique", "color": Color(0.70, 0.35, 0.95, 1.0)},
	{"max": 15000, "label": "Légendaire", "color": Color(1.00, 0.60, 0.15, 1.0)},
	{"max": 999999999, "label": "Mythique", "color": Color(0.95, 0.25, 0.25, 1.0)},
]

var _gold_label: Label
var _feedback: Label
var _tab_bar: HBoxContainer
var _grid: GridContainer
var _tab_buttons: Array = []
var _data: Dictionary = {}
var _current: String = ""
var _built: bool = false


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -555.0
	offset_top = -315.0
	offset_right = 555.0
	offset_bottom = 315.0
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_update_gold()


func close() -> void:
	visible = false


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	_build_style()
	_build_layout()
	_load_manifest()
	_build_tabs()
	if category_order.size() > 0:
		_show_category(str(category_order[0]))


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
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 22)
	root.add_child(header)
	header.add_child(_label(store_title.to_upper(), 30, TITLE_COLOR))
	_gold_label = _label("", 18, GOLD_COLOR)
	_gold_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(_gold_label)
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var close_btn: Button = _button("Fermer", Vector2(120, 40), FRAME_COLOR)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	_tab_bar = HBoxContainer.new()
	_tab_bar.add_theme_constant_override("separation", 8)
	root.add_child(_tab_bar)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = maxi(1, columns)
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_grid)

	_feedback = _label("", 15, MUTED_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	root.add_child(_feedback)


func _load_manifest() -> void:
	if not FileAccess.file_exists(manifest_path):
		push_error("Manifeste boutique introuvable : " + manifest_path)
		return
	var file: FileAccess = FileAccess.open(manifest_path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_data = parsed


func _build_tabs() -> void:
	for i: int in range(category_order.size()):
		var key: String = str(category_order[i])
		var tab_text: String = str(category_labels[i]) if i < category_labels.size() else key
		var btn: Button = _button(tab_text, Vector2(0, 42), TAB_BORDER)
		btn.toggle_mode = true
		btn.pressed.connect(_show_category.bind(key))
		_tab_bar.add_child(btn)
		_tab_buttons.append(btn)


func _show_category(key: String) -> void:
	_current = key
	for i: int in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		var is_current: bool = str(category_order[i]) == key
		btn.set_pressed_no_signal(is_current)
		_apply_button_style(btn, BUY_BORDER if is_current else TAB_BORDER, is_current)
	_fill_grid(key)


func _fill_grid(key: String) -> void:
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	if not _data.has(key):
		return
	var items: Array = _data[key]
	for item: Dictionary in items:
		_grid.add_child(_build_card(item))


func _build_card(item: Dictionary) -> PanelContainer:
	var price: int = int(item.get("price", 0))
	var rarity: Dictionary = _rarity_for_item(item)
	var rarity_color: Color = rarity["color"]

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(252, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.13, 0.20, 1.0)
	sb.border_color = rarity_color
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

	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(112, 112)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_path: String = str(item.get("icon", ""))
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path)
	box.add_child(icon)

	var name_label: Label = _label(str(item.get("name", "")), 17, GOLD_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(name_label)

	box.add_child(_label(str(rarity["label"]).to_upper(), 13, rarity_color, HORIZONTAL_ALIGNMENT_CENTER))

	var desc: Label = _label(str(item.get("desc", "")), 14, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(228, 72)
	box.add_child(desc)

	box.add_child(_label(str(price) + " Or", 17, PRICE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))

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
	buy.pressed.connect(_on_buy.bind(item, spin))
	box.add_child(buy)
	return card


func _on_buy(item: Dictionary, spin: SpinBox) -> void:
	var qty: int = maxi(1, int(spin.value))
	var item_name: String = str(item.get("name", ""))
	var total: int = int(item.get("price", 0)) * qty
	if not Wallet.spend_gold(total):
		_feedback.text = "Or insuffisant : " + item_name + " coûte " + str(total) + " Or."
	else:
		Wallet.add_item(item_name, qty)
		var qty_text: String = " ×" + str(qty) if qty > 1 else ""
		_feedback.text = "Acheté : " + item_name + qty_text + " pour " + str(total) + " Or."
	_update_gold()


func _rarity_for(price: int) -> Dictionary:
	for tier: Dictionary in RARITY_TIERS:
		if price <= int(tier["max"]):
			return tier
	return RARITY_TIERS[RARITY_TIERS.size() - 1]


## Rareté officielle d'une carte : catalogue (items.json / runes) d'abord,
## puis l'échelle des matériaux du catalogue, puis le prix en repli.
func _rarity_for_item(item: Dictionary) -> Dictionary:
	var nom: String = str(item.get("name", ""))
	var trouve: Dictionary = ItemsCatalogScript.trouver_par_nom(nom)
	if not trouve.is_empty() and RESOLVED_CATEGORIES.has(str(trouve.get("categorie", "")).to_upper()):
		return _rarity_from_code(str(trouve.get("rarete", "COMMUN")))
	for token: String in _material_tokens(nom):
		for tier: Dictionary in MATERIAL_RARITY:
			for cle: String in tier["keys"]:
				if token.begins_with(str(cle)):
					return _rarity_from_code(str(tier["code"]))
	return _rarity_for(int(item.get("price", 0)))


func _rarity_from_code(code: String) -> Dictionary:
	return {"label": ItemsCatalogScript.rarete_nom(code), "color": _readable_rarity(ItemsCatalogScript.rarete_couleur(code))}


## Palette à 12 paliers : les teintes trop sombres sont éclaircies pour le fond sombre des cartes.
func _readable_rarity(couleur: Color) -> Color:
	if couleur.get_luminance() < 0.25:
		return couleur.lightened(0.55)
	return couleur


## Mots du nom d'un objet (accents pliés, minuscules) pour la correspondance de matériau.
func _material_tokens(nom: String) -> Array:
	var s: String = str(nom).to_lower()
	s = s.replace("é", "e").replace("è", "e").replace("ê", "e").replace("ë", "e")
	s = s.replace("à", "a").replace("â", "a").replace("ä", "a")
	s = s.replace("î", "i").replace("ï", "i")
	s = s.replace("ô", "o").replace("ö", "o")
	s = s.replace("ù", "u").replace("û", "u").replace("ü", "u")
	s = s.replace("ç", "c").replace("œ", "oe")
	var tokens: Array = []
	var courant := ""
	for i: int in range(s.length()):
		var c: String = s[i]
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9"):
			courant += c
		elif not courant.is_empty():
			tokens.append(courant)
			courant = ""
	if not courant.is_empty():
		tokens.append(courant)
	return tokens


func _update_gold() -> void:
	_gold_label.text = "Or : " + str(Wallet.get_gold())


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


func _button(text: String, min_size: Vector2, border: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	_apply_button_style(btn, border, false)
	return btn


func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
