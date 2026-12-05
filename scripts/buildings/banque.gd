extends Panel
class_name BanqueUI

## Banque Royale (map 2) — port de BanqueDialogue.java.
## Transfert d'or (montant) et d'objets (1 unité par clic) entre l'inventaire
## du joueur (Wallet) et le coffre bancaire (Profile). Capacité inventaire : 36.

const CAPACITE_INVENTAIRE := 36

const TITRE := Color(1.0, 0.86, 0.35, 1.0)
const TEXTE := Color(0.92, 0.94, 1.0, 1.0)
const OR := Color(1.0, 0.82, 0.25, 1.0)
const CYAN := Color(0.45, 0.85, 0.95, 1.0)
const ROUGE := Color(0.95, 0.35, 0.35, 1.0)
const BORDURE := Color(0.35, 0.45, 0.75, 1.0)

var _lbl_or_porte: Label
var _lbl_or_coffre: Label
var _lbl_objets: Label
var _champ_montant: LineEdit
var _lbl_message: Label
var _col_inventaire: VBoxContainer
var _col_coffre: VBoxContainer


func _ready() -> void:
	_construire()
	visible = false


func _construire() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -440.0
	offset_top = -330.0
	offset_right = 440.0
	offset_bottom = 330.0
	_build_style()

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 20.0
	root.offset_top = 16.0
	root.offset_right = -20.0
	root.offset_bottom = -16.0
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	header.add_child(_label("BANQUE ROYALE", 26, TITRE))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var fermer: Button = _button("Fermer", Vector2(130, 38))
	fermer.pressed.connect(_fermer)
	header.add_child(fermer)
	root.add_child(header)

	root.add_child(_label("Déposez ou retirez de l'or et des objets en toute sécurité.", 14, TEXTE))

	var resume := HBoxContainer.new()
	resume.add_theme_constant_override("separation", 28)
	_lbl_or_porte = _label("", 16, TEXTE)
	_lbl_or_coffre = _label("", 16, OR)
	_lbl_objets = _label("", 16, CYAN)
	resume.add_child(_lbl_or_porte)
	resume.add_child(_lbl_or_coffre)
	resume.add_child(_lbl_objets)
	root.add_child(resume)

	var ligne_or := HBoxContainer.new()
	ligne_or.add_theme_constant_override("separation", 10)
	_champ_montant = LineEdit.new()
	_champ_montant.placeholder_text = "Montant à transférer"
	_champ_montant.custom_minimum_size = Vector2(140, 36)
	_champ_montant.max_length = 12
	_champ_montant.text_changed.connect(_on_montant_changed)
	ligne_or.add_child(_champ_montant)
	var deposer: Button = _button("Déposer", Vector2(130, 38))
	deposer.pressed.connect(_on_deposer_or)
	ligne_or.add_child(deposer)
	var retirer: Button = _button("Retirer", Vector2(130, 38))
	retirer.pressed.connect(_on_retirer_or)
	ligne_or.add_child(retirer)
	root.add_child(ligne_or)

	_lbl_message = _label("", 14, ROUGE)
	root.add_child(_lbl_message)

	var colonnes := HBoxContainer.new()
	colonnes.add_theme_constant_override("separation", 16)
	colonnes.add_child(_colonne("Inventaire", true))
	colonnes.add_child(_colonne("Coffre de la banque", false))
	root.add_child(colonnes)

	var bas := HBoxContainer.new()
	var retour: Button = _button("Retour", Vector2(130, 38))
	retour.pressed.connect(_fermer)
	bas.add_child(retour)
	root.add_child(bas)
	rafraichir()


func open() -> void:
	if _col_inventaire == null:
		_construire()
	visible = true
	rafraichir()


func close() -> void:
	visible = false


func esc() -> bool:
	return false


func rafraichir() -> void:
	if _lbl_or_porte == null:
		return
	_lbl_or_porte.text = "Or porté : " + str(Wallet.get_gold())
	_lbl_or_coffre.text = "Or au coffre : " + str(Profile.get_banque_or())
	var coffre: Dictionary = Profile.get_coffre()
	_lbl_objets.text = "Objets au coffre : " + str(coffre.size())
	_remplir_colonne(_col_inventaire, Wallet.get_inventory(), true)
	_remplir_colonne(_col_coffre, coffre, false)


func _colonne(titre: String, est_inventaire: bool) -> VBoxContainer:
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 6)
	colonne.add_child(_label(titre, 15, OR))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(360, 300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 4)
	scroll.add_child(liste)
	colonne.add_child(scroll)
	if est_inventaire:
		_col_inventaire = liste
	else:
		_col_coffre = liste
	return colonne


func _remplir_colonne(cible: VBoxContainer, contenu: Dictionary, est_inventaire: bool) -> void:
	if cible == null:
		return
	for child: Node in cible.get_children():
		cible.remove_child(child)
		child.queue_free()
	if contenu.is_empty():
		cible.add_child(_label("Vide.", 14, Color(0.55, 0.55, 0.60, 1.0)))
		return
	var noms: Array = contenu.keys()
	noms.sort()
	for nom: Variant in noms:
		var qty: int = int(contenu[nom])
		var ligne := Button.new()
		ligne.text = str(nom) + " ×" + str(qty)
		ligne.custom_minimum_size = Vector2(340, 30)
		ligne.focus_mode = Control.FOCUS_NONE
		ligne.add_theme_font_size_override("font_size", 14)
		ligne.add_theme_color_override("font_color", TEXTE)
		ligne.add_theme_color_override("font_hover_color", OR)
		ligne.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if est_inventaire:
			ligne.pressed.connect(_deposer_item.bind(str(nom)))
		else:
			ligne.pressed.connect(_retirer_item.bind(str(nom)))
		cible.add_child(ligne)


func _montant() -> int:
	var texte: String = _champ_montant.text.strip_edges()
	if texte.is_empty() or not texte.is_valid_int():
		return 0
	return maxi(0, int(texte))


func _on_montant_changed(nouveau: String) -> void:
	var filtre := ""
	for c: String in nouveau:
		if c >= "0" and c <= "9":
			filtre += c
	if filtre != nouveau:
		_champ_montant.text = filtre
		_champ_montant.caret_column = filtre.length()


func _on_deposer_or() -> void:
	var montant: int = _montant()
	if montant <= 0:
		_lbl_message.text = "Montant invalide."
		return
	if Wallet.get_gold() < montant:
		_lbl_message.text = "Dépôt refusé : or insuffisant."
		return
	Wallet.add_gold(-montant)
	Profile.set_banque_or(Profile.get_banque_or() + montant)
	_lbl_message.text = ""
	rafraichir()


func _on_retirer_or() -> void:
	var montant: int = _montant()
	if montant <= 0:
		_lbl_message.text = "Montant invalide."
		return
	if Profile.get_banque_or() < montant:
		_lbl_message.text = "Retrait refusé : coffre insuffisant."
		return
	Profile.set_banque_or(Profile.get_banque_or() - montant)
	Wallet.add_gold(montant)
	_lbl_message.text = ""
	rafraichir()


func _deposer_item(nom: String) -> void:
	var inventaire: Dictionary = Wallet.get_inventory()
	if not inventaire.has(nom):
		return
	Wallet.add_item(nom, -1)
	Profile.coffre_add(nom, 1)
	_lbl_message.text = ""
	rafraichir()


func _retirer_item(nom: String) -> void:
	var coffre: Dictionary = Profile.get_coffre()
	if not coffre.has(nom):
		return
	var inventaire: Dictionary = Wallet.get_inventory()
	if not inventaire.has(nom) and inventaire.size() >= CAPACITE_INVENTAIRE:
		_lbl_message.text = "Retrait refusé : inventaire plein (36 emplacements)."
		return
	Profile.coffre_remove(nom, 1)
	Wallet.add_item(nom, 1)
	_lbl_message.text = ""
	rafraichir()


func _fermer() -> void:
	Buildings.close_all()


func _build_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.13, 0.98)
	sb.border_color = BORDURE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	add_theme_stylebox_override("panel", sb)


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, min_size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.13, 0.24, 1.0)
	sb.border_color = BORDURE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", TITRE)
	btn.add_theme_font_size_override("font_size", 15)
	return btn
