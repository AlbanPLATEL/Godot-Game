extends Control
class_name Hud

## HUD RPG (maquette utilisateur) :
##  - haut gauche  : cadre joueur = portrait (buste du héros), nom, niveau, barres PV / Mana / XP
##  - haut droite  : compteurs OR et rubis (icône + texte à la française)
##  - haut centre  : étage courant du hub
## Style : fond bleu royal #2B4ACB, bordure jaune néon #FFEB00, PV rouge #E52521,
##         Mana cyan #00A2FF, XP or. Actualisation par sondage toutes les 0,25 s.
## Tout le HUD est en mouse_filter IGNORE : les clics passent sur la carte en dessous.

const BLUE := Color(0.169, 0.290, 0.798, 1.0)
const YELLOW := Color(1.0, 0.922, 0.0, 1.0)
const HP_RED := Color(0.898, 0.145, 0.129, 1.0)
const MP_CYAN := Color(0.0, 0.635, 1.0, 1.0)
const XP_GOLD := Color(1.0, 0.820, 0.310, 1.0)
const DARK := Color(0.055, 0.065, 0.120, 1.0)
const WHITE := Color(1, 1, 1, 1)

const XP_PER_LEVEL := 100
const PM_MAX := 100
const LEADER_SPRITE := "res://assets/generated/hero_base.png"
const GOLD_ICON := "res://assets/generated/alchemist_items/autres_lingot_d_or.png"
const RUBY_ICON := "res://assets/generated/alchemist_items/autres_rubis.png"

const ProfileScript := preload("res://scripts/profile.gd")
const WalletScript := preload("res://scripts/wallet.gd")
const BattleDataScript := preload("res://scripts/battle/battle_data.gd")

var _name_label: Label
var _level_label: Label
var _hp_fill: Panel
var _mp_fill: Panel
var _xp_fill: Panel
var _gold_label: Label
var _ruby_label: Label
var _stage_label: Label
var _stage_box: Panel
var _gold_box: Panel
var _ruby_box: Panel
var _bar_w: float = 464.0
var _leader_hp: int = 6800
var _cache: Dictionary = {}


func _ready() -> void:
	_load_leader_hp()
	_build()
	_refresh()
	var timer := Timer.new()
	timer.wait_time = 0.25
	timer.timeout.connect(_refresh)
	timer.autostart = true
	add_child(timer)


## PV max du chef d'équipe (premier héros de team.json) depuis monsters.json.
func _load_leader_hp() -> void:
	var bd := BattleDataScript.new()
	if bd.load_from_directory():
		var team: Array = bd.default_team()
		if team.size() > 0:
			var hero: Dictionary = bd.monster(str(team[0]))
			_leader_hp = int(hero.get("stats", {}).get("hp", 6800))


func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var vs := get_viewport_rect().size

	# ---------------- cadre joueur (haut gauche) ----------------
	var frame := _panel(0.0, 0.0, 660.0, 172.0, BLUE, YELLOW, 4, 14)
	frame.position = Vector2(24.0, 20.0)
	add_child(frame)

	var portrait := _panel(512.0, 20.0, 132.0, 132.0, DARK, YELLOW, 2, 10)
	frame.add_child(portrait)
	var portrait_tex: Texture2D = load(LEADER_SPRITE)
	if portrait_tex != null:
		var bust := Sprite2D.new()
		bust.texture = portrait_tex
		bust.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var bust_scale: float = 120.0 / float(portrait_tex.get_height())
		bust.scale = Vector2(bust_scale, bust_scale)
		bust.position = Vector2(66.0, 66.0)
		portrait.add_child(bust)

	_name_label = _label(str(ProfileScript.get_nom()), 26, WHITE)
	_name_label.position = Vector2(18.0, 14.0)
	_name_label.size = Vector2(400.0, 36.0)
	frame.add_child(_name_label)

	_level_label = _label("Nv. " + str(ProfileScript.get_niveau_heros()), 18, YELLOW)
	_level_label.position = Vector2(360.0, 20.0)
	_level_label.size = Vector2(140.0, 28.0)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	frame.add_child(_level_label)

	_hp_fill = _bar(frame, 18.0, 60.0, _bar_w, 26.0, HP_RED)
	_mp_fill = _bar(frame, 18.0, 94.0, _bar_w, 26.0, MP_CYAN)
	_xp_fill = _bar(frame, 18.0, 130.0, _bar_w, 14.0, XP_GOLD)

	# ---------------- compteurs (haut droite, flush au bord de la fenêtre) ----------------
	_gold_box = _panel(0.0, 20.0, 330.0, 76.0, BLUE, YELLOW, 4, 12)
	_ruby_box = _panel(0.0, 104.0, 330.0, 76.0, BLUE, YELLOW, 4, 12)
	_gold_box.position = Vector2(vs.x - 24.0 - 330.0, 20.0)
	_ruby_box.position = Vector2(vs.x - 24.0 - 330.0, 104.0)
	add_child(_gold_box)
	add_child(_ruby_box)

	_gold_label = _label("", 24, WHITE)
	_gold_label.position = Vector2(58.0, 18.0)
	_gold_label.size = Vector2(260.0, 40.0)
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gold_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_gold_box.add_child(_gold_label)
	var gi := _icon(GOLD_ICON)
	gi.position = Vector2(34.0, 38.0)
	_gold_box.add_child(gi)

	_ruby_label = _label("", 24, WHITE)
	_ruby_label.position = Vector2(58.0, 18.0)
	_ruby_label.size = Vector2(260.0, 40.0)
	_ruby_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ruby_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ruby_box.add_child(_ruby_label)
	var ri := _icon(RUBY_ICON)
	ri.position = Vector2(34.0, 38.0)
	_ruby_box.add_child(ri)

	# ---------------- étage courant (haut centre) ----------------
	_stage_box = _panel(0.0, 16.0, 400.0, 44.0, BLUE, YELLOW, 3, 22)
	# Centrée entre le cadre joueur (24 + 660 = 684) et les compteurs (vs.x - 354) : aucun chevauchement.
	var stage_cx: float = (684.0 + (vs.x - 354.0)) / 2.0
	_stage_box.position = Vector2(stage_cx - 200.0, 16.0)
	add_child(_stage_box)
	_stage_label = _label("", 18, WHITE)
	_stage_label.position = Vector2(8.0, 4.0)
	_stage_label.size = Vector2(384.0, 36.0)
	_stage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stage_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stage_box.add_child(_stage_label)


func _refresh() -> void:
	var nom := str(ProfileScript.get_nom())
	if _cache.get("nom", "") != nom:
		_cache["nom"] = nom
		_name_label.text = nom

	var lvl := int(ProfileScript.get_niveau_heros())
	if _cache.get("lvl", -1) != lvl:
		_cache["lvl"] = lvl
		_level_label.text = "Nv. " + str(lvl)

	var xp := int(ProfileScript.get_xp())
	var within := xp - (lvl - 1) * XP_PER_LEVEL
	var pct := clampf(float(within) / float(XP_PER_LEVEL), 0.0, 1.0)
	_xp_fill.size.x = (_bar_w - 6.0) * pct

	# PV du chef d'équipe (plein hors combat) et mana du hub (pas de stat PM dans les données).
	_hp_fill.size.x = _bar_w - 6.0
	_mp_fill.size.x = _bar_w - 6.0

	var gold := int(WalletScript.get_gold())
	if _cache.get("gold", -1) != gold:
		_cache["gold"] = gold
		_gold_label.text = _fmt(gold) + " OR"

	var rubis := int(ProfileScript.get_rubis())
	if _cache.get("rubis", -1) != rubis:
		_cache["rubis"] = rubis
		_ruby_label.text = _fmt(rubis) + " rubis"

	var maps_node := get_node_or_null("../../Maps")
	if maps_node != null:
		var cid := int(maps_node.get("current_map"))
		if _cache.get("map", -1) != cid:
			_cache["map"] = cid
			var titles: Array = MapManager.MAP_TITLES
			var idx := clampi(cid - 1, 0, titles.size() - 1)
			_stage_label.text = "Étage " + str(cid) + " · " + str(titles[idx])


## Panneau arrondi aux couleurs de la maquette.
func _panel(x: float, y: float, w: float, h: float, bg: Color, border: Color, bw: int, radius: int) -> Panel:
	var p := Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", _flat(bg, border, bw, radius))
	return p


func _flat(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left = bw
	s.border_width_right = bw
	s.border_width_top = bw
	s.border_width_bottom = bw
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	return s


## Barre capsule : fond sombre + remplissage coloré redimensionnable. Renvoie le panneau de remplissage.
func _bar(parent: Control, x: float, y: float, w: float, h: float, color: Color) -> Panel:
	var bg := _panel(x, y, w, h, DARK, Color(0, 0, 0, 0), 0, int(h / 2.0))
	var fill := _panel(3.0, 3.0, w - 6.0, h - 6.0, color, Color(0, 0, 0, 0), 0, int((h - 6.0) / 2.0))
	bg.add_child(fill)
	parent.add_child(bg)
	return fill


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _icon(path: String) -> Sprite2D:
	var s := Sprite2D.new()
	var tex: Texture2D = load(path)
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var icon_scale: float = 48.0 / 128.0
	s.scale = Vector2(icon_scale, icon_scale)
	return s


## Espace fin comme séparateur de milliers (ex. 1 023 500).
func _fmt(n: int) -> String:
	var s := str(n)
	var out := ""
	var c := 0
	var i := s.length() - 1
	while i >= 0:
		out = s[i] + out
		c += 1
		if c % 3 == 0 and i > 0:
			out = " " + out
		i -= 1
	return out
