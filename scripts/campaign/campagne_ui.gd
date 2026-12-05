extends Panel
class_name CampagneUI

## Carte stellaire de la campagne — port de campagne/CampaignScreen.java
## (système A : 14 planètes × 10 niveaux, 2 pages, fonds réels par planète via
## la clé "image" de campaign.json, étoiles par niveau, déblocage progressif).
## Combats de planète : comme le Java (DataRepository.newBattle), les 4 héros
## de team.json UNIQUEMENT — aucun compagnon ni familier en système A.
## Présentation : résolution auto par le moteur puis EndView (BattleEndPanel).
## Adaptations documentées : les planètes "ring" reçoivent une ellipse procédurale
## (le Java dessine une texture d'anneau) ; le raccourci debug Ctrl/Clic-Shift
## du Java (terminer un niveau avec 3 étoiles) est conservé comme fonction
## cachée de développement.

const CampagneData := preload("res://scripts/campaign/campagne_data.gd")
const ProgressionScript := preload("res://scripts/campaign/progression_campagne.gd")
const CampagneFlow := preload("res://scripts/campaign/campaign_flow.gd")
const EndViewUIScript := preload("res://scripts/campaign/end_view.gd")

const LARGEUR := 1100.0
const HAUTEUR := 640.0

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const ROUGE := Color(1.0, 0.45, 0.45, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const JAUNE := Color(0.96, 0.78, 0.42, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const FOND_PLEIN := Color(0.03, 0.04, 0.08, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)
const COULEUR_BOSSE := Color(0.898, 0.2, 0.24, 1.0)     # E5533D
const COULEUR_DIAMANT := Color(1.0, 0.784, 0.29, 1.0)   # FFC84A
const COULEUR_NUMERO := Color(0.227, 0.165, 0.0, 1.0)   # 3A2A00

var _built: bool = false
var _page := 1
var _mode := "carte"              # "carte" | "niveaux"
var _planete_courante: Dictionary = {}
var _refs: Dictionary = {}
var _planetes_labels: Dictionary = {}   # id -> Label "N / 30"
var _total_label: Label = null
var _liens: Array = []             # [{"a": Vector2, "b": Vector2}]
var _anneaux: Array = []           # [{"cx": float, "cy": float, "rx": float, "ry": float}]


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


func open() -> void:
	_ensure_built()
	visible = true
	_mode = "carte"
	_page = 1
	_construire_carte()
	_refs["niveaux"].visible = false


func close() -> void:
	visible = false


func esc() -> bool:
	if _mode == "niveaux":
		_fermer_niveaux()
		return true
	close()
	return true


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.06, 0.11, 0.98)
	bg.border_color = CADRE
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(4)
	add_theme_stylebox_override("panel", bg)

	var racine := Control.new()
	racine.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(racine)

	# Titre (haut gauche) et sous-titre de page
	var titre := _label("CAMPAGNE STELLAIRE", 28, OR, HORIZONTAL_ALIGNMENT_LEFT)
	titre.position = Vector2(36.0, 22.0)
	titre.size = Vector2(700.0, 36.0)
	racine.add_child(titre)
	_refs["sous_titre"] = _label("", 16, JAUNE, HORIZONTAL_ALIGNMENT_LEFT)
	_refs["sous_titre"].position = Vector2(38.0, 60.0)
	_refs["sous_titre"].size = Vector2(700.0, 24.0)
	racine.add_child(_refs["sous_titre"])

	# Pastille du total d'étoiles (haut droite)
	var pastille := PanelContainer.new()
	pastille.position = Vector2(LARGEUR - 190.0, 16.0)
	pastille.custom_minimum_size = Vector2(160.0, 48.0)
	pastille.add_theme_stylebox_override("panel", _boite(Color(0.05, 0.07, 0.16, 0.85), JAUNE))
	var ph := HBoxContainer.new()
	ph.alignment = BoxContainer.ALIGNMENT_CENTER
	ph.add_theme_constant_override("separation", 8)
	pastille.add_child(ph)
	ph.add_child(_etoile_texture_rect(JAUNE, 22))
	_total_label = _label("0 / 420", 18, OR, HORIZONTAL_ALIGNMENT_LEFT)
	ph.add_child(_total_label)
	racine.add_child(pastille)

	# Boutons de page (bas centre) et retour (bas gauche)
	_refs["pages"] = []
	for i in range(2):
		var bp: Button = _button(str(i + 1), Vector2(50.0, 44.0), false)
		bp.position = Vector2(494.0 + i * 62.0, HAUTEUR - 64.0)
		bp.pressed.connect(_changer_page.bind(i + 1))
		racine.add_child(bp)
		_refs["pages"].append(bp)
	var retour: Button = _button("< Retour", Vector2(110.0, 40.0), false)
	retour.position = Vector2(30.0, HAUTEUR - 62.0)
	retour.pressed.connect(close)
	racine.add_child(retour)

	# Couches
	_refs["carte"] = Control.new()
	_refs["carte"].set_anchors_preset(Control.PRESET_FULL_RECT)
	racine.add_child(_refs["carte"])
	_refs["niveaux"] = Control.new()
	_refs["niveaux"].set_anchors_preset(Control.PRESET_FULL_RECT)
	_refs["niveaux"].visible = false
	racine.add_child(_refs["niveaux"])


# ------------------------------------------------------------------ carte (planètes)


func _construire_carte() -> void:
	var carte: Control = _refs["carte"]
	for child: Node in carte.get_children():
		carte.remove_child(child)
		child.queue_free()
	_planetes_labels.clear()
	_liens = []
	_anneaux = []
	_refs["sous_titre"].text = _sous_titre_page(_page)

	var fond := TextureRect.new()
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var chemin_fond := CampagneData.background_path()
	if not chemin_fond.is_empty() and ResourceLoader.exists(chemin_fond):
		fond.texture = load(chemin_fond)
	carte.add_child(fond)

	var voile := ColorRect.new()
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)
	voile.color = Color(0.0, 0.0, 0.0, 0.35)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carte.add_child(voile)

	var planetes := CampagneData.planets_of_page(_page)
	planetes.sort_custom(func(a, b): return int(a.get("id", 0)) < int(b.get("id", 0)))

	# Liens pointillés entre planètes consécutives de la page
	for i in range(planetes.size() - 1):
		var pa: Dictionary = planetes[i]
		var pb: Dictionary = planetes[i + 1]
		_liens.append({"a": Vector2(float(pa.get("x", 0.0)), _haut(float(pa.get("y", 0.0)))),
			"b": Vector2(float(pb.get("x", 0.0)), _haut(float(pb.get("y", 0.0))))})

	var dessin := Control.new()
	dessin.set_anchors_preset(Control.PRESET_FULL_RECT)
	dessin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dessin.draw.connect(_on_dessin_carte)
	carte.add_child(dessin)

	for p: Dictionary in planetes:
		_construire_planete(carte, p)

	_rafraichir_carte()
	_rafraichir_pages()


func _construire_planete(carte: Control, p: Dictionary) -> void:
	var id := int(p.get("id", 0))
	var x := float(p.get("x", 0.0))
	var y := _haut(float(p.get("y", 0.0)))
	var rayon := float(p.get("radius", 44.0))
	var d := rayon * 2.0
	var chemin := CampagneData.planet_image_path(p)

	if bool(p.get("ring", false)):
		_anneaux.append({"cx": x, "cy": y, "rx": d * 1.05, "ry": d * 0.42})

	var sphere := Button.new()
	sphere.focus_mode = Control.FOCUS_NONE
	sphere.position = Vector2(x - d / 2.0, y - d / 2.0)
	sphere.custom_minimum_size = Vector2(d, d)
	sphere.size = Vector2(d, d)
	sphere.pivot_offset = Vector2(d / 2.0, d / 2.0)
	var vide := StyleBoxEmpty.new()
	sphere.add_theme_stylebox_override("normal", vide)
	sphere.add_theme_stylebox_override("hover", vide)
	sphere.add_theme_stylebox_override("pressed", vide)
	sphere.add_theme_stylebox_override("focus", vide)
	sphere.add_theme_stylebox_override("disabled", vide)
	var icone := TextureRect.new()
	icone.set_anchors_preset(Control.PRESET_FULL_RECT)
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not chemin.is_empty() and ResourceLoader.exists(chemin):
		icone.texture = load(chemin)
	else:
		icone.texture = _texture_plate(_couleur_hex(str(p.get("color", "FFFFFF"))))
	sphere.add_child(icone)
	sphere.mouse_entered.connect(func(): _tween_echelle(sphere, 1.1))
	sphere.mouse_exited.connect(func(): _tween_echelle(sphere, 1.0))
	sphere.pressed.connect(_afficher_niveaux.bind(p))
	carte.add_child(sphere)

	# Badge du numéro de planète (en bas à gauche de la sphère)
	var badge := PanelContainer.new()
	badge.position = Vector2(x - rayon * 0.9 - 6.0, y + rayon * 0.55)
	badge.custom_minimum_size = Vector2(30.0, 24.0)
	badge.add_theme_stylebox_override("panel", _boite(Color(0.04, 0.06, 0.15, 0.9), JAUNE))
	var bl := _label(str(id), 13, JAUNE, HORIZONTAL_ALIGNMENT_CENTER)
	badge.add_child(bl)
	carte.add_child(badge)

	# Table d'infos sous la planète : nom + étoiles
	var infos := PanelContainer.new()
	infos.position = Vector2(x - 90.0, y + rayon + 12.0)
	infos.custom_minimum_size = Vector2(180.0, 58.0)
	infos.add_theme_stylebox_override("panel", _boite(Color(0.04, 0.06, 0.15, 0.82), Color(0.2, 0.25, 0.45, 1.0)))
	var ib := VBoxContainer.new()
	ib.alignment = BoxContainer.ALIGNMENT_CENTER
	ib.add_theme_constant_override("separation", 2)
	infos.add_child(ib)
	ib.add_child(_label(str(p.get("name", "?")), 15, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	var rang := HBoxContainer.new()
	rang.alignment = BoxContainer.ALIGNMENT_CENTER
	rang.add_theme_constant_override("separation", 6)
	rang.add_child(_etoile_texture_rect(JAUNE, 16))
	var etoiles_label := _label("0 / 30", 14, JAUNE, HORIZONTAL_ALIGNMENT_LEFT)
	_planetes_labels[str(id)] = etoiles_label
	rang.add_child(etoiles_label)
	ib.add_child(rang)
	carte.add_child(infos)


func _on_dessin_carte() -> void:
	for lien: Dictionary in _liens:
		var a: Vector2 = lien.get("a", Vector2.ZERO)
		var b: Vector2 = lien.get("b", Vector2.ZERO)
		var dir: Vector2 = b - a
		var dist: float = dir.length()
		if dist <= 0.0:
			continue
		var pas := 14.0
		var n := int(dist / pas)
		for i in range(n + 1):
			var pos: Vector2 = a + dir.normalized() * (pas * float(i))
			draw_circle(pos, 2.0, Color(JAUNE.r, JAUNE.g, JAUNE.b, 0.7))
	for anneau: Dictionary in _anneaux:
		var pts: PackedVector2Array = []
		for i in range(64):
			var ang: float = i * TAU / 64.0
			pts.append(Vector2(float(anneau.get("cx", 0.0)) + cos(ang) * float(anneau.get("rx", 0.0)),
				float(anneau.get("cy", 0.0)) + sin(ang) * float(anneau.get("ry", 0.0))))
		draw_polyline(pts, Color(JAUNE.r, JAUNE.g, JAUNE.b, 0.75), 2.0, true)


func _rafraichir_carte() -> void:
	for id_s: String in _planetes_labels.keys():
		var label: Label = _planetes_labels[id_s]
		if is_instance_valid(label):
			label.text = str(ProgressionScript.etoiles_planete(int(id_s))) + " / 30"
	if _total_label != null:
		_total_label.text = str(ProgressionScript.etoiles_total()) + " / 420"


func _rafraichir_pages() -> void:
	for i in range(_refs.get("pages", []).size()):
		var bp: Button = _refs["pages"][i]
		var actif := (i + 1 == _page)
		var bord: Color = (OR if actif else ZONE_BORDER)
		bp.add_theme_stylebox_override("normal", _boite(Color(0.09, 0.11, 0.22, 1.0), bord))
		bp.add_theme_stylebox_override("hover", _boite(Color(0.12, 0.14, 0.26, 1.0), bord))
		bp.add_theme_stylebox_override("pressed", _boite(Color(0.16, 0.14, 0.08, 1.0), OR))
		bp.add_theme_stylebox_override("focus", _boite(Color(0.09, 0.11, 0.22, 1.0), bord))


func _changer_page(page: int) -> void:
	if page == _page:
		return
	_page = page
	_construire_carte()


func _sous_titre_page(page: int) -> String:
	var pages: Array = CampagneData.pages()
	var idx := clampi(page - 1, 0, pages.size() - 1)
	return str(pages[idx].get("title", "")) if pages.size() > idx else ""


# ------------------------------------------------------------------ niveaux d'une planète


func _afficher_niveaux(p: Dictionary) -> void:
	_planete_courante = p
	_mode = "niveaux"
	var couche: Control = _refs["niveaux"]
	for child: Node in couche.get_children():
		couche.remove_child(child)
		child.queue_free()

	var fond := TextureRect.new()
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var chemin := CampagneData.planet_image_path(p)
	if not chemin.is_empty() and ResourceLoader.exists(chemin):
		fond.texture = load(chemin)
	couche.add_child(fond)

	var retour: Button = _button("< Retour", Vector2(108.0, 40.0), false)
	retour.position = Vector2(28.0, 20.0)
	retour.pressed.connect(_fermer_niveaux)
	couche.add_child(retour)

	# Pastille du total de la planète (haut droite)
	var badge := PanelContainer.new()
	badge.position = Vector2(LARGEUR - 170.0, 20.0)
	badge.custom_minimum_size = Vector2(150.0, 54.0)
	badge.add_theme_stylebox_override("panel", _boite(Color(0.05, 0.07, 0.16, 0.85), JAUNE))
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	bh.add_theme_constant_override("separation", 8)
	badge.add_child(bh)
	bh.add_child(_etoile_texture_rect(JAUNE, 24))
	bh.add_child(_label(str(ProgressionScript.etoiles_planete(int(p.get("id", 0)))) + " / 30", 18, OR, HORIZONTAL_ALIGNMENT_LEFT))
	couche.add_child(badge)

	var debloque := ProgressionScript.niveau_debloque(int(p.get("id", 0)))
	var niveaux: Array = p.get("levels", [])
	for niveau in range(1, CampagneData.NB_NIVEAUX + 1):
		if niveau > niveaux.size():
			break
		var pt: Array = niveaux[niveau - 1]
		if pt.size() < 2:
			continue
		var cx := float(pt[0])
		var cy := _haut(float(pt[1]))
		var boss := (niveau == CampagneData.NB_NIVEAUX)
		var ouvert := niveau <= debloque
		if not ouvert:
			continue
		var taille := (82.0 if boss else 66.0)
		var diamant := Button.new()
		diamant.focus_mode = Control.FOCUS_NONE
		diamant.position = Vector2(cx - taille / 2.0, cy - taille / 2.0)
		diamant.custom_minimum_size = Vector2(taille, taille)
		diamant.size = Vector2(taille, taille)
		var gemme := TextureRect.new()
		gemme.set_anchors_preset(Control.PRESET_FULL_RECT)
		gemme.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gemme.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		gemme.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gemme.texture = _diamant_texture((COULEUR_BOSSE if boss else COULEUR_DIAMANT), 96)
		diamant.add_child(gemme)
		var vide := StyleBoxEmpty.new()
		diamant.add_theme_stylebox_override("normal", vide)
		diamant.add_theme_stylebox_override("hover", vide)
		diamant.add_theme_stylebox_override("pressed", vide)
		diamant.add_theme_stylebox_override("focus", vide)
		diamant.pressed.connect(_clic_niveau.bind(p, niveau))
		couche.add_child(diamant)
		var num := _label(str(niveau), (22 if boss else 18), COULEUR_NUMERO, HORIZONTAL_ALIGNMENT_CENTER)
		num.position = Vector2(cx - taille / 2.0, cy - taille / 2.0)
		num.size = Vector2(taille, taille)
		num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(num)
		# Étoiles gagnées au-dessus du losange
		var gagnees := ProgressionScript.etoiles_planete_niveau(int(p.get("id", 0)), niveau)
		var es := (18.0 if boss else 15.0)
		var ecart := (23.0 if boss else 18.0)
		var dy := (68.0 if boss else 52.0)
		for s in range(gagnees):
			var st := _etoile_texture_rect(OR, es)
			st.position = Vector2(cx + float(s - 1) * ecart - es / 2.0, cy - dy - es / 2.0)
			st.mouse_filter = Control.MOUSE_FILTER_IGNORE
			couche.add_child(st)

	couche.visible = true


func _clic_niveau(p: Dictionary, niveau: int) -> void:
	# Raccourci debug conservé du Java (Ctrl / Shift + clic = 3 étoiles).
	if Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_SHIFT):
		ProgressionScript.terminer_niveau(int(p.get("id", 0)), niveau, 3)
		_afficher_niveaux(p)
		return
	_lancer_niveau(p, niveau)


func _fermer_niveaux() -> void:
	var couche: Control = _refs["niveaux"]
	for child: Node in couche.get_children():
		couche.remove_child(child)
		child.queue_free()
	couche.visible = false
	_mode = "carte"
	_rafraichir_carte()


# ------------------------------------------------------------------ combat (système A)


func _lancer_niveau(p: Dictionary, niveau: int) -> void:
	var id_planete := int(p.get("id", 0))
	var seed := Time.get_ticks_msec()
	var engine: Variant = CampagneFlow.nouveau_combat_planete(id_planete, niveau, seed)
	if engine == null:
		push_error("CampagneUI : niveau inconnu " + str(id_planete) + "-" + str(niveau))
		return
	engine.run_to_end()
	var res: Dictionary = engine.result()
	var victory: bool = bool(res.get("victory", false))
	var etoiles := CampagneFlow.terminer_niveau_planete(id_planete, niveau, victory,
		res.get("members", []))
	var membres: Array = res.get("members", [])
	var has_next := bool(victory and niveau < CampagneData.NB_NIVEAUX)
	var ev := EndViewUIScript.new()
	ev.setup_combat(victory, etoiles, membres, has_next,
		func(): _rejouer_niveau(p, niveau, ev),
		func(): _niveau_suivant(p, niveau, ev),
		func(): _retour_apres_combat(ev))
	var BuildingsScript := preload("res://scripts/buildings.gd")
	BuildingsScript.open_overlay(ev)


func _rejouer_niveau(p: Dictionary, niveau: int, ev: Panel) -> void:
	ev.close()
	_lancer_niveau(p, niveau)


func _niveau_suivant(p: Dictionary, niveau: int, ev: Panel) -> void:
	ev.close()
	if niveau < CampagneData.NB_NIVEAUX:
		_lancer_niveau(p, niveau + 1)


func _retour_apres_combat(ev: Panel) -> void:
	ev.close()
	if _mode == "niveaux":
		_afficher_niveaux(_planete_courante)
	else:
		_rafraichir_carte()


# ------------------------------------------------------------------ helpers


static func _haut(y: float) -> float:
	return HAUTEUR - y


func _tween_echelle(c: Control, echelle: float) -> void:
	var t := create_tween()
	t.tween_property(c, "scale", Vector2(echelle, echelle), 0.12)


func _label(texte: String, taille: int, couleur: Color, align: HorizontalAlignment) -> Label:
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
	var bord: Color = (OR if actif else CADRE)
	btn.add_theme_stylebox_override("normal", _boite(bg, bord))
	btn.add_theme_stylebox_override("hover", _boite(bg.lightened(0.12), bord))
	btn.add_theme_stylebox_override("pressed", _boite(bg.darkened(0.10), OR))
	btn.add_theme_stylebox_override("focus", _boite(bg, bord))
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", TEXTE)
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


func _etoile_texture_rect(couleur: Color, taille: float) -> TextureRect:
	var tx := TextureRect.new()
	tx.custom_minimum_size = Vector2(taille, taille)
	tx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tx.texture = _etoile_texture(couleur, 96)
	tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tx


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


## Losange de niveau (port du dessin Java) : carré tourné à 45°.
func _diamant_texture(couleur: Color, taille: int) -> ImageTexture:
	var img := Image.create(taille, taille, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := taille / 2.0
	var r := taille * 0.44
	for y in range(taille):
		for x in range(taille):
			var dx: float = absf(x + 0.5 - c)
			var dy: float = absf(y + 0.5 - c)
			if dx + dy <= r:
				img.set_pixel(x, y, couleur)
	return ImageTexture.create_from_image(img)


func _texture_plate(couleur: Color) -> ImageTexture:
	var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	img.fill(couleur)
	return ImageTexture.create_from_image(img)


static func _couleur_hex(hex: String) -> Color:
	var s: String = str(hex).replace("#", "")
	if s.length() == 6:
		return Color(s)
	return Color.WHITE
