extends Panel
class_name FichePersonnage

## Fiche personnage — port Java InfosJoueurScreen (touche I).
## 3 onglets : Personnage, Arbre de Compétences, Familiers.

const LARGEUR := 500.0
const HAUTEUR := 400.0
const NOMBRE_ONGLETS := 3

var _built: bool = false
var _onglet_actuel: int = 0
var _feedback: Label

func _ready() -> void:
	_feedback = Label.new()
	_feedback.horizontal_alignment = 1
	_feedback.anchor_top = 1.0
	_feedback.offset_top = -20.0
	_feedback.offset_left = 0.0
	_feedback.offset_right = 0.0
	_feedback.size = Vector2(LARGEUR, 40.0)
	add_child(_feedback)

	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -LARGEUR / 2.0
	offset_top = -HAUTEUR / 2.0
	offset_right = LARGEUR / 2.0
	offset_bottom = HAUTEUR / 2.0
	_ensure_built()
	visible = false

func _ensure_built() -> void:
	if _built:
		return
	_built = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	bg.border_color = Color(0.29, 0.29, 0.42, 1.0)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18.0
	root.offset_top = 14.0
	root.offset_right = -18.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)
	header.add_child(_label("Fiche Personnage", 24, Color(1.0, 0.84, 0.38, 1.0), 1))

	var onglet_barre := HBoxContainer.new()
	onglet_barre.add_theme_constant_override("separation", 6)
	root.add_child(onglet_barre)
	for i in range(NOMBRE_ONGLETS):
		var btn := _button_onglet(i)
		onglet_barre.add_child(btn)

	var contenu := HBoxContainer.new()
	contenu.add_theme_constant_override("separation", 12)
	root.add_child(contenu)

	# Zone d'affichage selon l'onglet
	var affichage := HBoxContainer.new()
	affichage.add_theme_constant_override("separation", 6)
	contenu.add_child(affichage)

	_rafraichir_onglet(0)

	var retour = _button("Retour", Vector2(100, 44), true)
	retour.pressed.connect(_on_retour)
	root.add_child(retour)

func _button_onglet(idx: int) -> Button:
	var txts = ["Personnage", "Arbre de Compétences", "Familiers"]
	var btn := Button.new()
	btn.text = txts[idx]
	btn.focus_mode = Control.FOCUS_NONE
	var bd = Color(0.09, 0.11, 0.22, 1.0)
	var bord: Color = (Color(1.0, 0.84, 0.38, 1.0) if idx == _onglet_actuel else Color(0.29, 0.29, 0.42, 1.0))
	btn.add_theme_stylebox_override("normal", _boite(bd, bord))
	btn.add_theme_stylebox_override("hover", _boite(bd.lightened(0.12), bord))
	btn.add_theme_stylebox_override("pressed", _boite(bd.darkened(0.10), Color(1.0, 0.65, 0.0, 1.0)))
	btn.add_theme_stylebox_override("focus", _boite(bd, bord))
	btn.add_theme_color_override("font_color", Color(0.84, 0.82, 0.89, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.84, 0.82, 0.89, 1.0))
	btn.add_theme_font_size_override("font_size", 14)
	btn.pressed.connect(_on_onglet_press.bind(idx))
	return btn

func _on_onglet_press(idx: int) -> void:
	_onglet_actuel = idx
	_rafraichir_onglet(idx)

func _rafraichir_onglet(idx: int) -> void:
	# Nettoyer l'affichage précédent
	for child in contenu.get_children():
		child.queue_free()

	affichage = contenu.get_child(0)

	if idx == 0:
		# Onglet Personnage
		var lbl_niv = _label("Niveau : " + str(Profile.get_niveau_heros()), 14, Color(0.84, 0.82, 0.89, 1.0), 1)
		var lbl_xp = _label("XP : " + str(Profile.get_xp()), 14, Color(0.84, 0.82, 0.89, 1.0), 1)
		var lbl_rubis = _label("Rubis : " + str(Profile.get_rubis()), 14, Color(0.84, 0.82, 0.89, 1.0), 1)
		var lbl_formation = _label("Formation : " + str(Profile.get_formation()), 14, Color(0.84, 0.82, 0.89, 1.0), 1)
		affichage.add_child(lbl_niv)
		affichage.add_child(lbl_xp)
		affichage.add_child(lbl_rubis)
		affichage.add_child(lbl_formation)
	elif idx == 1:
		# Onglet Arbre de Compétences
		var lbl_arb = _label("Arbre de Compétences", 18, Color(1.0, 0.84, 0.38, 1.0), 1)
		affichage.add_child(lbl_arb)
		var lbl_desc = _label("Compétences débloquées : niveau dépendant", 12, Color(0.84, 0.82, 0.89, 1.0), 1)
		affichage.add_child(lbl_desc)
	elif idx == 2:
		# Onglet Familiers
		var lbl_fam = _label("Familiers", 18, Color(1.0, 0.84, 0.38, 1.0), 1)
		affichage.add_child(lbl_fam)
		var comps := Profile.get_compagnons()
		var lbl_comps = _label("Nombre : " + str(comps.size()), 12, Color(0.84, 0.82, 0.89, 1.0), 1)
		affichage.add_child(lbl_comps)

func _on_retour() -> void:
	queue_free()

func _label(texte: String, taille: int, couleur: Color, align: int) -> Label:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l

func _boite(fond: Color, bordure: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fond
	sb.border_color = bordure
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	return sb
