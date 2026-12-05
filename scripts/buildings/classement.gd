extends Panel
class_name ClassementUI

## Classement local (port de ClassementLocalScreen + ClassementLocalManager) :
## top 30 local — score (= étage atteint), difficulté, niveau héros, or max, date, pseudo.
## L'entrée courante est insérée à l'ouverture (le Java l'enregistre à la sauvegarde).

const ProfileScript := preload("res://scripts/profile.gd")

const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)           # FFD700
const TEXTE := Color(0.84, 0.82, 0.89, 1.0)       # D5D0E4
const GRIS := Color(0.48, 0.51, 0.58, 1.0)        # 7A8394
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)
const TETE_BG := Color(0.23, 0.16, 0.09, 1.0)     # 3A2A18
const RANG_1 := Color(0.36, 0.29, 0.07, 1.0)      # 5C4A12
const RANG_2 := Color(0.27, 0.29, 0.32, 1.0)      # 454A52
const RANG_3 := Color(0.35, 0.22, 0.13, 1.0)      # 5A3820
const LIGNE := Color(0.15, 0.11, 0.07, 1.0)       # 261C13

const COLONNES := [48, 170, 250, 130, 110, 140, 180]

var _built: bool = false
var _refs: Dictionary = {}


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -520.0
	offset_top = -300.0
	offset_right = 520.0
	offset_bottom = 300.0
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_inserer_entree_courante()
	_remplir()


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
	_refs["titre"] = _label("CLASSEMENT LOCAL", 28, OR)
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
	_refs["contenu"].add_theme_constant_override("separation", 10)
	scroll.add_child(_refs["contenu"])
	_remplir()


func _inserer_entree_courante() -> void:
	ProfileScript.classement_local_inserer({
		"pseudo": ProfileScript.get_nom(),
		"score": ProfileScript.get_etage_atteint(),
		"difficulte": ProfileScript.get_difficulte_max_terminee(),
		"niveau_personnage": ProfileScript.get_niveau_heros(),
		"or_maximal": ProfileScript.get_or_maximal_reunie(),
		"date": int(Time.get_unix_time_from_system() * 1000.0),
	})


func _remplir() -> void:
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()
	contenu.add_child(_label("Centre-Ville — les meilleurs aventuriers", 16, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	var cadre := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = ZONE_BG
	sb.border_color = ZONE_BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	cadre.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	cadre.add_child(box)

	box.add_child(_rangee_header())
	var entrees: Array = ProfileScript.get_classement_local()
	if entrees.is_empty():
		box.add_child(_label("Aucun score enregistré pour le moment.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var i: int = 0
		for e: Dictionary in entrees:
			i += 1
			var fond: Color = LIGNE
			if i == 1:
				fond = RANG_1
			elif i == 2:
				fond = RANG_2
			elif i == 3:
				fond = RANG_3
			box.add_child(_rangee_entree(i, e, fond))
	contenu.add_child(cadre)
	contenu.add_child(_label("Le classement est local (hors ligne) : il ne contient que vos parties sur cette machine.", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))


func _rangee_header() -> PanelContainer:
	var cadre := PanelContainer.new()
	cadre.add_theme_stylebox_override("panel", _fond(TETE_BG))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var titres := ["#", "Pseudo", "Progression", "Difficulté", "Niv. héros", "Or max", "Date"]
	for i: int in range(titres.size()):
		row.add_child(_cellule(str(titres[i]), COLONNES[i], OR, HORIZONTAL_ALIGNMENT_CENTER))
	cadre.add_child(row)
	return cadre


func _rangee_entree(rang: int, e: Dictionary, fond: Color) -> PanelContainer:
	var cadre := PanelContainer.new()
	cadre.add_theme_stylebox_override("panel", _fond(fond))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var moi: bool = _est_moi(str(e.get("pseudo", "")))
	var pseudo: String = str(e.get("pseudo", "?"))
	if moi:
		pseudo += " (vous)"
	var score: int = int(e.get("score", 0))
	row.add_child(_cellule(str(rang), COLONNES[0], OR if rang <= 3 else TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(_cellule(pseudo, COLONNES[1], TEXTE, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(_cellule(_progression(score), COLONNES[2], TEXTE, HORIZONTAL_ALIGNMENT_LEFT))
	row.add_child(_cellule(str(e.get("difficulte", "Aucune")), COLONNES[3], TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(_cellule(str(int(e.get("niveau_personnage", 1))), COLONNES[4], TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	row.add_child(_cellule(_format_entier(int(e.get("or_maximal", 0))), COLONNES[5], TEXTE, HORIZONTAL_ALIGNMENT_RIGHT))
	row.add_child(_cellule(_format_date(int(e.get("date", 0))), COLONNES[6], TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	cadre.add_child(row)
	return cadre


## Progression "Étage X • Secteur Y-Z" (10 niveaux par secteur, 10 secteurs).
func _progression(score: int) -> String:
	if score <= 0:
		return "Aucune progression"
	var secteur: int = mini(10, int((score - 1) / 10) + 1)
	var niveau: int = score % 10
	if niveau == 0:
		niveau = 10
	return "Étage " + str(score) + " • Secteur " + str(secteur) + "-" + str(niveau)


func _cellule(texte: String, largeur: int, couleur: Color, align: HorizontalAlignment) -> Label:
	var lbl := Label.new()
	lbl.text = texte
	lbl.horizontal_alignment = align
	lbl.custom_minimum_size = Vector2(largeur, 0)
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", couleur)
	return lbl


func _fond(couleur: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = couleur
	sb.set_border_width_all(0)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 3.0
	return sb


func _est_moi(pseudo: String) -> bool:
	return str(pseudo).strip_edges().to_lower() == str(ProfileScript.get_nom()).strip_edges().to_lower()


func _format_entier(n: int) -> String:
	var s: String = str(maxi(0, n))
	var out: String = ""
	var compteur: int = 0
	for i: int in range(s.length() - 1, -1, -1):
		if compteur == 3:
			out = " " + out
			compteur = 0
		out = s[i] + out
		compteur += 1
	return out


func _format_date(ms: int) -> String:
	if ms <= 0:
		return "—"
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(int(ms / 1000))
	return "%02d/%02d/%04d %02d:%02d" % [int(d.get("day", 1)), int(d.get("month", 1)), int(d.get("year", 2026)), int(d.get("hour", 0)), int(d.get("minute", 0))]


func _button(text: String, min_size: Vector2, border: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	if min_size != Vector2.ZERO:
		btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.11, 0.22, 1.0)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_font_size_override("font_size", 16)
	return btn


func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
