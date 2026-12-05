extends Panel
class_name DonjonsProgression

## Écran Donjons de Progression — port de DonjonsProgressionScreen.java.
## Affiche la liste 13 donjons × 10 niveaux avec économie OR/rubis/rune.
## Dongeons 1-5 gratuits. Progression : etageReference=ordinal*10+niveau+2.

const LARGEUR := 940.0
const HAUTEUR := 600.0
const NB_DONJONS := 13

const TITLE := "Donjons de Progression"
const NOMS_DONJONS := ["Donjon d'or", "Donjon des rubis", "Donjon des flammes", "Donjon des profondeurs", "Donjon gardien", "Donjon de givre", "Donjon de foudre", "Entité solaire", "Seigneur d'ébène", "Sporeur volant", "Toxi-champignon", "Élémentaire de vide pur", "Colosse_gravitationnel"]

func etageReference(ordinal: int, niveau: int) -> int:
	return ordinal * 10 + niveau + 2

func orPourEtage(ordinal: int, niveau: int) -> int:
	return 700 + ordinal * 150 * niveau

func rubisPremier(ordinal: int, niveau: int) -> int:
	return 20 * niveau

func quantiteRune(niveau: int) -> int:
	var r: int
	if niveau >= 3:
		r = niveau - 1
	else:
		r = 1
	return r

func ennemisParVague(niveau: int) -> Array:
	var a: Array = []
	var n: int = niveau
	a.append(min(4, 1 + n / 2))
	a.append(min(4, 2 + n / 2))
	a.append(min(4, 2 + (n + 1) / 2))
	return a

func estGratuit(niveau: int) -> bool:
	return niveau <= 5

func _ready() -> void:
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
	var _built: bool = false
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
	header.add_child(_label(TITLE, 24, Color(1.0, 0.84, 0.38, 1.0), HORIZONTAL_ALIGNMENT_CENTER))

	var contenu := HBoxContainer.new()
	contenu.add_theme_constant_override("separation", 12)
	root.add_child(contenu)

	# En-tête du tableau
	var en_tete := HBoxContainer.new()
	en_tete.add_theme_constant_override("separation", 8)
	contenu.add_child(en_tete)
	en_tete.add_child(_label("Donjon", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("Niveau", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("OR", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("Rubis (1er)", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("Rune", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("Gratuit", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))
	en_tete.add_child(_label("Ennemis/vague", 14, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER))

	# Donjons
	var y: float = 0
	for ordinal in range(NB_DONJONS):
		var niveauDebloque := 1
		var orVal := orPourEtage(ordinal, niveauDebloque)
		var rubisVal := rubisPremier(ordinal, niveauDebloque)
		var runeVal := quantiteRune(niveauDebloque)
		var ennemis := ennemisParVague(niveauDebloque)
		var gratuit := estGratuit(niveauDebloque)

		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 6)
		contenu.add_child(ligne)

		var donjonLab := _label(NOMS_DONJONS[ordinal], 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
		donjonLab.set_position(Vector2(0, y))
		ligne.add_child(donjonLab)

		var nivLab := _label(str(niveauDebloque), 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		nivLab.set_position(Vector2(0, y))
		ligne.add_child(nivLab)

		var orLab := _label(str(orVal), 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		orLab.set_position(Vector2(0, y))
		ligne.add_child(orLab)

		var rubisLab := _label(str(rubisVal), 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		rubisLab.set_position(Vector2(0, y))
		ligne.add_child(rubisLab)

		var runeLab := _label(str(runeVal), 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		runeLab.set_position(Vector2(0, y))
		ligne.add_child(runeLab)

		var gratText: String
		if gratuit:
			gratText = "Oui"
		else:
			gratText = "Non"
		var gratLab := _label(gratText, 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		gratLab.set_position(Vector2(0, y))
		ligne.add_child(gratLab)

		var envLab := _label(str(ennemis.size()) + " types", 12, Color(0.84, 0.82, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
		envLab.set_position(Vector2(0, y))
		ligne.add_child(envLab)

		y += 28

	var retour := _button("Retour", Vector2(120, 44), true)
	retour.pressed.connect(_on_retour)
	root.add_child(retour)

func _label(texte: String, taille: int, couleur: Color, align: int) -> Label:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l

func _button(texte: String, taille: Vector2, actif: bool) -> Button:
	var btn := Button.new()
	btn.text = texte
	if taille != Vector2.ZERO:
		btn.custom_minimum_size = taille
	btn.focus_mode = Control.FOCUS_NONE
	var bg := Color(0.09, 0.11, 0.22, 1.0)
	var bord: Color = (Color(1.0, 0.84, 0.38, 1.0) if actif else Color(0.29, 0.29, 0.42, 1.0))
	btn.add_theme_stylebox_override("normal", _boite(bg, bord))
	btn.add_theme_stylebox_override("hover", _boite(bg.lightened(0.12), bord))
	btn.add_theme_stylebox_override("pressed", _boite(bg.darkened(0.10), Color(1.0, 0.65, 0.0, 1.0)))
	btn.add_theme_stylebox_override("focus", _boite(bg, bord))
	btn.add_theme_color_override("font_color", Color(0.84, 0.82, 0.89, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.84, 0.82, 0.89, 1.0))
	btn.add_theme_font_size_override("font_size", 15)
	return btn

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

func _on_retour() -> void:
	queue_free()
