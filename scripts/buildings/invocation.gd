extends Panel
class_name InvocationUI

## Autel d'Invocation (port d'InvocationScreen + InvocationCompagnonsScreen +
## InvocationFamiliersScreen) : hub → compagnons (100 Or, rareté selon les taux
## de drop, sans doublon, vitesse tirée) ou familiers (par Clés d'Invocation,
## créés inactifs, statistiques pondérées par la rareté).

const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const WalletScript := preload("res://scripts/wallet.gd")
const ProfileScript := preload("res://scripts/profile.gd")
const CompagnonsData := preload("res://scripts/buildings/compagnons_data.gd")
const FamiliersData := preload("res://scripts/buildings/familiers_data.gd")

const COUT_COMPAGNON := 100
const CLE_FAMILIER_ID := "cle_invocation_familier"

const FRAME_COLOR := Color(0.95, 0.66, 0.22, 1.0)
const TITLE_COLOR := Color(1.0, 0.86, 0.35, 1.0)
const GOLD_COLOR := Color(1.0, 0.82, 0.25, 1.0)
const TEXT_COLOR := Color(0.92, 0.94, 1.0, 1.0)
const MUTED_COLOR := Color(0.62, 0.66, 0.78, 1.0)
const STATS_COLOR := Color(0.80, 0.80, 0.80, 1.0)
const BUY_BORDER := Color(0.95, 0.80, 0.20, 1.0)
const VERT := Color(0.27, 1.0, 0.27, 1.0)     # 44FF44
const ROUGE := Color(1.0, 0.27, 0.27, 1.0)    # FF4444
const JAUNE := Color(1.0, 0.80, 0.27, 1.0)    # FFCC44
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _view: String = "hub"
var _refs: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _contenu: VBoxContainer


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -470.0
	offset_top = -340.0
	offset_right = 470.0
	offset_bottom = 340.0
	_rng.seed = Time.get_ticks_msec()
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_show_view(_view)


func close() -> void:
	visible = false


func esc() -> bool:
	if _view != "hub":
		_show_view("hub")
		return true
	return false


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.07, 0.09, 0.15, 0.98)
	bg.border_color = FRAME_COLOR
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
	var back: Button = _button("← Retour", Vector2(130, 40), FRAME_COLOR)
	back.pressed.connect(_show_view.bind("hub"))
	header.add_child(back)
	header.add_child(_label("INVOCATION", 28, TITLE_COLOR))
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)
	var close_btn: Button = _button("Fermer", Vector2(120, 40), FRAME_COLOR)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	_contenu = VBoxContainer.new()
	_contenu.add_theme_constant_override("separation", 10)
	scroll.add_child(_contenu)
	_show_view("hub")


func _show_view(view: String) -> void:
	_view = view
	for child: Node in _contenu.get_children():
		_contenu.remove_child(child)
		child.queue_free()
	_refs = {}
	if view == "compagnons":
		_build_compagnons()
	elif view == "familiers":
		_build_familiers()
	else:
		_build_hub()


# ------------------------------------------------------------------ hub

func _build_hub() -> void:
	var cadre := _panel(Color(0.10, 0.10, 0.18, 1.0), FRAME_COLOR)
	var box: VBoxContainer = _panel_box(cadre)
	box.add_child(_label("INVOCATION", 30, TITLE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("Invoquez des alliés pour grossir vos rangs.", 15, MUTED_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("", 8, MUTED_COLOR))
	var b1: Button = _button("Invoquer un compagnon (100 Or)", Vector2(380, 54), BUY_BORDER)
	b1.pressed.connect(_show_view.bind("compagnons"))
	box.add_child(b1)
	var b2: Button = _button("Invoquer un familier (clés)", Vector2(380, 54), BUY_BORDER)
	b2.pressed.connect(_show_view.bind("familiers"))
	box.add_child(b2)
	var centrer := CenterContainer.new()
	centrer.add_child(cadre)
	_contenu.add_child(centrer)


# ------------------------------------------------------------------ compagnons

func _build_compagnons() -> void:
	_contenu.add_child(_label("INVOCATION DE COMPAGNONS", 26, TITLE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	_contenu.add_child(_label("Tentez votre chance pour invoquer de puissants alliés !", 15, MUTED_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	_refs["or"] = _label("", 18, GOLD_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	_contenu.add_child(_refs["or"])

	var zone := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(zone)
	box.add_child(_nouveau_resultat("Cliquez sur 'INVOQUER' pour commencer", MUTED_COLOR))
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(200, 200)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.visible = false
	box.add_child(portrait)
	_refs["portrait"] = portrait
	_refs["nom"] = _label("", 22, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_refs["nom"])
	_refs["rarete"] = _label("", 17, TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_refs["rarete"])
	_refs["stats"] = _label("", 15, STATS_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_refs["stats"])
	var liste_scroll := ScrollContainer.new()
	liste_scroll.custom_minimum_size = Vector2(0, 120)
	liste_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 3)
	liste_scroll.add_child(liste)
	box.add_child(liste_scroll)
	_refs["liste"] = liste
	_contenu.add_child(zone)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var b1: Button = _button("INVOQUER x1 (" + str(COUT_COMPAGNON) + " Or)", Vector2(0, 44), BUY_BORDER)
	b1.pressed.connect(_invoquer_compagnons.bind(1))
	boutons.add_child(b1)
	var b2: Button = _button("INVOQUER x10 (" + str(COUT_COMPAGNON * 10) + " Or)", Vector2(0, 44), BUY_BORDER)
	b2.pressed.connect(_invoquer_compagnons.bind(10))
	boutons.add_child(b2)
	var bf: Button = _button("Fermer", Vector2(0, 44), FRAME_COLOR)
	bf.pressed.connect(close)
	boutons.add_child(bf)
	_contenu.add_child(boutons)
	_maj_or()


func _invoquer_compagnons(nombre: int) -> void:
	var besoin: int = COUT_COMPAGNON * nombre
	if int(WalletScript.get_gold()) < besoin:
		_resultat("Pas assez d'or ! (Besoin : " + str(besoin) + ")", ROUGE)
		return
	var obtenus: Array = []
	for i: int in range(nombre):
		var sigle: String = ItemsCatalog.tirer_rarete(_rng)
		var tire: Dictionary = CompagnonsData.tirer_inedit(sigle, ProfileScript.compagnon_noms(), _rng)
		if tire.is_empty():
			break
		var instance: Dictionary = _instancier_compagnon(tire)
		ProfileScript.ajouter_compagnon(instance)
		obtenus.append(instance)
	if obtenus.is_empty():
		_resultat("Vous possédez déjà tous les compagnons !", JAUNE)
		return
	WalletScript.spend_gold(COUT_COMPAGNON * obtenus.size())
	if nombre == 1:
		_afficher_compagnon(obtenus[0])
	else:
		_afficher_liste_compagnons(obtenus, nombre)
	_maj_or()


func _instancier_compagnon(modele: Dictionary) -> Dictionary:
	var vit_base: int = int(modele.get("vit", 80))
	var vitesse: int = maxi(70, int(vit_base / 2) + _rng.randi_range(0, 9) + 50)
	return {
		"id": str(modele.get("id", "")), "nom": str(modele.get("nom", "")),
		"rarete": str(modele.get("rarete", "C")), "element": str(modele.get("element", "Neutre")),
		"role": str(modele.get("role", "Attaquant")), "sprite": str(modele.get("sprite", "")),
		"competence": str(modele.get("competence", "")), "desc": str(modele.get("desc", "")),
		"niveau": 1, "xp": 0,
		"pv": int(modele.get("pv", 80)), "atk": int(modele.get("atk", 10)),
		"def": int(modele.get("def", 10)), "vit": vitesse,
		"cooldown": int(modele.get("cooldown", 2)),
	}


func _afficher_compagnon(c: Dictionary) -> void:
	_resultat("Nouveau compagnon obtenu !", VERT)
	var portrait: TextureRect = _refs.get("portrait")
	var chemin: String = CompagnonsData.sprite_path(str(c.get("sprite", "")))
	if portrait != null:
		if not chemin.is_empty() and ResourceLoader.exists(chemin):
			portrait.texture = load(chemin)
			portrait.visible = true
		else:
			portrait.visible = false
	_refs["nom"].text = str(c.get("nom", ""))
	var rarete_lbl: Label = _refs["rarete"]
	rarete_lbl.text = "Rareté : " + str(c.get("rarete", "")) + " | Élément : " + str(c.get("element", "")) + " | Rôle : " + str(c.get("role", ""))
	rarete_lbl.add_theme_color_override("font_color", CompagnonsData.couleur(str(c.get("rarete", "C"))))
	_refs["stats"].text = "Niveau : " + str(int(c.get("niveau", 1))) + " | ATK : " + str(int(c.get("atk", 0))) \
		+ " | DEF : " + str(int(c.get("def", 0))) + " | VIT : " + str(int(c.get("vit", 0))) \
		+ " | PV : " + str(int(c.get("pv", 0)))
	_effacer_liste()


func _afficher_liste_compagnons(obtenus: Array, demandes: int) -> void:
	var presque_complete: bool = obtenus.size() < demandes
	_resultat(str(obtenus.size()) + " compagnon(s) obtenu(s)" + (" (collection presque complète)" if presque_complete else "") + " !", VERT)
	_refs["nom"].text = ""
	_refs["rarete"].text = ""
	_refs["stats"].text = ""
	var portrait: TextureRect = _refs.get("portrait")
	if portrait != null:
		portrait.visible = false
	var liste: VBoxContainer = _refs.get("liste")
	if liste == null:
		return
	for c: Dictionary in obtenus:
		var ligne: String = str(c.get("nom", "")) + " [" + str(c.get("rarete", "")) + "] - " + str(c.get("element", "")) \
			+ " - " + str(c.get("role", "")) + "  ATK " + str(int(c.get("atk", 0))) \
			+ "  DEF " + str(int(c.get("def", 0))) + "  PV " + str(int(c.get("pv", 0)))
		var lbl := _label(ligne, 14, CompagnonsData.couleur(str(c.get("rarete", "C"))))
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		liste.add_child(lbl)


# ------------------------------------------------------------------ familiers

func _build_familiers() -> void:
	_contenu.add_child(_label("INVOCATION DE FAMILIERS", 26, TITLE_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	_refs["cles"] = _label("", 18, GOLD_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	_contenu.add_child(_refs["cles"])
	_contenu.add_child(_nouveau_resultat("Utilisez vos clés pour invoquer des familiers.", MUTED_COLOR))
	var liste_scroll := ScrollContainer.new()
	liste_scroll.custom_minimum_size = Vector2(0, 300)
	liste_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 4)
	liste_scroll.add_child(liste)
	_contenu.add_child(liste_scroll)
	_refs["liste"] = liste

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var b1: Button = _button("Invoquer x1 (1 clé)", Vector2(0, 44), BUY_BORDER)
	b1.pressed.connect(_invoquer_familiers.bind(1))
	boutons.add_child(b1)
	var b2: Button = _button("Invoquer x10 (10 clés)", Vector2(0, 44), BUY_BORDER)
	b2.pressed.connect(_invoquer_familiers.bind(10))
	boutons.add_child(b2)
	var bf: Button = _button("Fermer", Vector2(0, 44), FRAME_COLOR)
	bf.pressed.connect(close)
	boutons.add_child(bf)
	_contenu.add_child(boutons)
	_maj_cles()


func _invoquer_familiers(nombre: int) -> void:
	if _cles() < nombre:
		_resultat("Il vous faut " + str(nombre) + " clé(s) d'invocation.", ROUGE)
		return
	var liste: VBoxContainer = _refs.get("liste")
	if liste != null:
		for child: Node in liste.get_children():
			liste.remove_child(child)
			child.queue_free()
	var obtenus: int = 0
	for i: int in range(nombre):
		var sigle: String = FamiliersData.tirer_sigle_roulette(_rng)
		var tirage: Dictionary = FamiliersData.tirer_inedit(sigle, ProfileScript.familier_noms(), _rng)
		if tirage.is_empty():
			break
		var familier: Dictionary = FamiliersData.construire(tirage.get("modele", {}), str(tirage.get("sigle", "C")))
		familier["actif"] = false
		ProfileScript.ajouter_familier(familier)
		obtenus += 1
		var ligne: String = str(familier.get("nom", "")) + " - " + str(familier.get("espece", "")) \
			+ " [" + str(familier.get("rarete", "C")) + "]  PV " + str(int(familier.get("pv", 0))) \
			+ "  ATK " + str(int(familier.get("atk", 0))) + "  DEF " + str(int(familier.get("def", 0)))
		if liste != null:
			liste.add_child(_label(ligne, 15, TEXT_COLOR))
	if obtenus > 0:
		WalletScript.add_item(_cle_nom(), -obtenus)
		if obtenus == 1:
			_resultat("Nouveau familier obtenu !", VERT)
		else:
			_resultat(str(obtenus) + " familiers obtenus !", VERT)
	else:
		_resultat("Vous possédez déjà tous les familiers !", ROUGE)
	_maj_cles()


func _cles() -> int:
	return int(WalletScript.get_item_quantite(_cle_nom()))


func _cle_nom() -> String:
	return ItemsCatalog.nom(CLE_FAMILIER_ID)


func _maj_cles() -> void:
	var lbl: Label = _refs.get("cles")
	if lbl != null:
		lbl.text = "Clés d'invocation de familier : " + str(_cles())


func _maj_or() -> void:
	var lbl: Label = _refs.get("or")
	if lbl != null:
		lbl.text = "Or : " + str(WalletScript.get_gold())


# ------------------------------------------------------------------ helpers ui

func _nouveau_resultat(texte: String, couleur: Color) -> Label:
	var nouveau := _label(texte, 17, couleur, HORIZONTAL_ALIGNMENT_CENTER)
	_refs["resultat"] = nouveau
	return nouveau


func _resultat(texte: String, couleur: Color) -> void:
	var lbl: Label = _refs.get("resultat")
	if lbl != null:
		lbl.text = texte
		lbl.add_theme_color_override("font_color", couleur)


func _effacer_liste() -> void:
	var liste: VBoxContainer = _refs.get("liste")
	if liste == null:
		return
	for child: Node in liste.get_children():
		liste.remove_child(child)
		child.queue_free()


func _panel(bg_color: Color, border: Color) -> PanelContainer:
	var cadre := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 20.0
	sb.content_margin_right = 20.0
	sb.content_margin_top = 16.0
	sb.content_margin_bottom = 16.0
	cadre.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	cadre.add_child(box)
	cadre.set_meta("box", box)
	return cadre


func _panel_box(cadre: PanelContainer) -> VBoxContainer:
	return cadre.get_meta("box") as VBoxContainer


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
