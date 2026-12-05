extends Panel
class_name EndViewUI

## Écran de fin de combat — port de battle/ui/BattleEndPanel.java.
## Deux montages :
##  - setup_combat(victory, stars, members, has_next, on_replay, on_next, on_map) :
##    le constructeur campagne (Victoire/Défaite, étoiles, PV des membres,
##    Rejouer / Niveau suivant / Retour carte — ou Réessayer / Quitter).
##  - setup_generic(heading, lines, stars, close_label, on_close,
##    retry_label, on_retry) : port de BattleSetup.EndView (étoiles >= 0
##    affichées ; boutons Recommencer+Fermer ou Fermer seul).
## Adaptations documentées : les étoiles ne sont pas animées une par une
## (le Java utilise les actions LibGDX) ; les étoiles et le voile sont
## procéduraux (resources/Icons est vide dans le projet Godot).

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const ROUGE := Color(1.0, 0.45, 0.45, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const FOND_PLEIN := Color(0.0, 0.0, 0.0, 0.72)
const FOND_BLOC := Color(0.07, 0.09, 0.15, 0.98)
const BORDURE := Color(0.29, 0.29, 0.42, 1.0)

var _heading := ""
var _lines: Array = []
var _stars := 0
var _show_stars := false
var _buttons: Array = []
var _built := false


## Constructeur campagne de BattleEndPanel(result, stars, hasNext, onReplay, onNext, onMap).
func setup_combat(victory: bool, stars: int, members: Array, has_next: bool,
		on_replay: Callable, on_next: Callable, on_map: Callable) -> void:
	_heading = "Victoire" if victory else "Défaite"
	_show_stars = victory
	_stars = stars
	_lines = []
	for m: Dictionary in members:
		var hp: int = int(m.get("hp", 0))
		var mx: int = int(m.get("max_hp", 0))
		if hp > 0:
			_lines.append(str(m.get("name", "?")) + " : " + str(hp) + "/" + str(mx))
		else:
			_lines.append(str(m.get("name", "?")) + " : K.O.")
	_buttons = []
	if victory:
		_buttons.append({"label": "Rejouer", "callable": on_replay, "enabled": true})
		_buttons.append({"label": "Niveau suivant", "callable": on_next, "enabled": bool(has_next)})
		_buttons.append({"label": "Retour carte", "callable": on_map, "enabled": true})
	else:
		_buttons.append({"label": "Réessayer", "callable": on_replay, "enabled": true})
		_buttons.append({"label": "Quitter", "callable": on_map, "enabled": true})


## Constructeur EndView générique (modes hors campagne, port de BattleSetup.EndView).
func setup_generic(heading: String, lines: Array, stars: int,
		close_label: String, on_close: Callable,
		retry_label: String = "", on_retry: Callable = Callable()) -> void:
	_heading = str(heading)
	_lines = []
	for l: Variant in lines:
		_lines.append(str(l))
	_show_stars = stars >= 0
	_stars = stars
	_buttons = []
	if on_retry.is_valid():
		_buttons.append({"label": str(retry_label), "callable": on_retry, "enabled": true})
	_buttons.append({"label": str(close_label), "callable": on_close, "enabled": true})


func open() -> void:
	_ensure_built()
	visible = true


func close() -> void:
	visible = false
	queue_free()


func esc() -> bool:
	close()
	return true


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var voile := StyleBoxFlat.new()
	voile.bg_color = FOND_PLEIN
	add_theme_stylebox_override("panel", voile)

	var bloc := PanelContainer.new()
	bloc.anchor_left = 0.5
	bloc.anchor_right = 0.5
	bloc.anchor_top = 0.5
	bloc.anchor_bottom = 0.5
	bloc.offset_left = -280.0
	bloc.offset_top = -215.0
	bloc.offset_right = 280.0
	bloc.offset_bottom = 215.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = FOND_BLOC
	sb.border_color = CADRE
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	bloc.add_theme_stylebox_override("panel", sb)
	add_child(bloc)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	bloc.add_child(box)

	box.add_child(_label(_heading, 34, (OR if _show_stars else ROUGE), HORIZONTAL_ALIGNMENT_CENTER))
	if _show_stars:
		var rang := HBoxContainer.new()
		rang.alignment = BoxContainer.ALIGNMENT_CENTER
		rang.add_theme_constant_override("separation", 24)
		for i in range(3):
			var tx := TextureRect.new()
			tx.custom_minimum_size = Vector2(64, 64)
			tx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tx.texture = _etoile_texture((OR if i < _stars else GRIS), 96)
			if i >= _stars:
				tx.modulate = Color(1, 1, 1, 0.6)
			rang.add_child(tx)
		box.add_child(rang)
	var detail := _label("\n".join(_lines), 15, TEXTE, HORIZONTAL_ALIGNMENT_CENTER)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(detail)
	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 18)
	for b: Dictionary in _buttons:
		var btn: Button = _button(str(b.get("label", "")), Vector2(200, 50), bool(b.get("enabled", true)))
		btn.pressed.connect(b.get("callable") as Callable)
		boutons.add_child(btn)
	box.add_child(boutons)


func _label(texte: String, taille: int, couleur: Color, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l


func _button(texte: String, taille: Vector2, active: bool) -> Button:
	var btn := Button.new()
	btn.text = texte
	btn.custom_minimum_size = taille
	btn.focus_mode = Control.FOCUS_NONE
	btn.disabled = not active
	var bg := Color(0.09, 0.11, 0.22, 1.0)
	var bord: Color = (OR if active else GRIS)
	btn.add_theme_stylebox_override("normal", _boite(bg, bord))
	btn.add_theme_stylebox_override("hover", _boite(bg.lightened(0.12), bord))
	btn.add_theme_stylebox_override("pressed", _boite(bg.darkened(0.10), bord))
	btn.add_theme_stylebox_override("focus", _boite(bg, bord))
	btn.add_theme_stylebox_override("disabled", _boite(Color(0.07, 0.08, 0.13, 1.0), GRIS))
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", TEXTE)
	btn.add_theme_color_override("font_disabled_color", GRIS)
	btn.add_theme_font_size_override("font_size", 16)
	return btn


func _boite(fond: Color, bordure: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fond
	sb.border_color = bordure
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


## Étoile à 5 branches en texture procédurale (port du makeStar Pixmap du Java).
func _etoile_texture(couleur: Color, taille: int) -> ImageTexture:
	var img := Image.create(taille, taille, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var pts: PackedVector2Array = _points_etoile(float(taille))
	for y in range(taille):
		for x in range(taille):
			if _dans_polygone(pts, Vector2(x + 0.5, y + 0.5)):
				img.set_pixel(x, y, couleur)
	return ImageTexture.create_from_image(img)


static func _points_etoile(taille: float) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	var cx: float = taille / 2.0
	var r_ext: float = taille * 0.46
	var r_int: float = r_ext * 0.42
	for i in range(10):
		var ang: float = -PI / 2.0 + i * PI / 5.0
		var r: float = r_ext if i % 2 == 0 else r_int
		pts.append(Vector2(cx + cos(ang) * r, cx + sin(ang) * r))
	return pts


## Ray-casting (port de BattleEndPanel.inside).
static func _dans_polygone(pts: PackedVector2Array, p: Vector2) -> bool:
	var dedans := false
	var j: int = pts.size() - 1
	for i in range(pts.size()):
		var pi: Vector2 = pts[i]
		var pj: Vector2 = pts[j]
		if (pi.y > p.y) != (pj.y > p.y):
			var x_int: float = (pj.x - pi.x) * (p.y - pi.y) / (pj.y - pi.y) + pi.x
			if p.x < x_int:
				dedans = not dedans
		j = i
	return dedans
