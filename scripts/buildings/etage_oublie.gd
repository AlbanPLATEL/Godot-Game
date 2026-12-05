extends Panel
class_name EtageOubliUI

## Étage Oublié (port d'EtageOublieChallengeScreen + EtageOublieManager) :
## 9 compagnons + le héros, 30 secondes, 4 ticks/seconde, boss à 5 000 000 000 PV,
## dégâts = attaqueBase × (1 + max(0, vit-80)/220) × variance(0.88–1.14) × crit(×1.75, 18 %).
## Cooldown de 24 h entre deux défis, classement local des 20 meilleurs dégâts.

const ProfileScript := preload("res://scripts/profile.gd")
const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const CompagnonsData := preload("res://scripts/buildings/compagnons_data.gd")

const NOMBRE_COMPAGNONS_REQUIS := 9
const DUREE_DEFI_SECONDES := 30
const TICKS_PAR_SECONDE := 4
const TICKS_TOTAL := DUREE_DEFI_SECONDES * TICKS_PAR_SECONDE
const BOSS_HP_MAX := 5000000000
const CHEMIN_BOSS := "res://assets/resources/Mob/PNG/gardien d'ether.png"

const PARCHEMIN := Color(0.97, 0.91, 0.70, 1.0)   # F7E7B3
const DORE := Color(0.85, 0.69, 0.37, 1.0)        # D8B15F
const TEXTE := Color(0.84, 0.82, 0.89, 1.0)       # D5D0E4
const GRIS := Color(0.48, 0.51, 0.58, 1.0)        # 7A8394
const VERT := Color(0.62, 0.95, 0.71, 1.0)        # 9FF3B4
const BLEU := Color(0.24, 0.74, 0.97, 1.0)        # 38BDF8
const ROSE := Color(1.0, 0.61, 0.66, 1.0)         # FF9CA8
const OR := Color(1.0, 0.84, 0.38, 1.0)           # FFD700
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _mode: String = "indisponible"
var _disponibles: Array = []
var _selection: Array = []
var _equipe: Array = []
var _defi_en_cours: bool = false
var _accumulateur: float = 0.0
var _tick: int = 0
var _degats_total: int = 0
var _boss_hp: int = BOSS_HP_MAX
var _resultat_enregistre: bool = false
var _rng := RandomNumberGenerator.new()
var _refs: Dictionary = {}


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -530.0
	offset_top = -350.0
	offset_right = 530.0
	offset_bottom = 350.0
	_rng.seed = Time.get_ticks_msec()
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_rafraichir_disponibles()
	if ProfileScript.etage_oublie_temps_restant(ProfileScript.get_nom()) > 0:
		_show_indisponible()
	else:
		_show_preparation()


func close() -> void:
	_defi_en_cours = false
	visible = false


func esc() -> bool:
	if _mode == "combat":
		_abandonner()
		return true
	return false


func _process(delta: float) -> void:
	if not _defi_en_cours or not visible:
		return
	_accumulateur += mini(delta, 0.5)
	var pas: float = 1.0 / float(TICKS_PAR_SECONDE)
	while _accumulateur >= pas and _defi_en_cours:
		_accumulateur -= pas
		_tick_un_pas()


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
	_refs["titre"] = _label("ÉTAGE OUBLIÉ", 28, OR)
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
	_show_indisponible()


# ------------------------------------------------------------------ vues

func _clear_contenu() -> void:
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()
	_refs.erase("slots")
	_refs.erase("cartes")


func _show_indisponible() -> void:
	_mode = "indisponible"
	_clear_contenu()
	_refs["titre"].text = "ÉTAGE OUBLIÉ"
	var contenu: VBoxContainer = _refs["contenu"]
	contenu.add_child(_label("La brèche est refermée.", 22, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("Nouvel accès dans : " + _format_temps_restant(
		ProfileScript.etage_oublie_temps_restant(ProfileScript.get_nom())), 18, ROSE, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("", 10, TEXTE))
	contenu.add_child(_label("Infligez un maximum de dégâts au Gardien d'Éther en 30 secondes.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("9 compagnons + votre héros relâchent toute leur puissance.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))


func _show_preparation() -> void:
	_mode = "preparation"
	_clear_contenu()
	_refs["titre"].text = "ÉTAGE OUBLIÉ"
	var contenu: VBoxContainer = _refs["contenu"]
	contenu.add_child(_label("Épreuve de dégâts — 30 secondes, 9 compagnons + vous", 17, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	var meilleur: int = _meilleur_degats()
	if meilleur > 0:
		contenu.add_child(_label("Meilleur dégât : " + _format_degats(meilleur), 16, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		contenu.add_child(_label("Aucun dégât enregistré pour le moment.", 16, GRIS, HORIZONTAL_ALIGNMENT_CENTER))

	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	box.add_child(_label("Escouade : " + str(_selection.size()) + " / " + str(NOMBRE_COMPAGNONS_REQUIS) \
		+ " compagnons — le héros rejoint automatiquement", 17, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var slots := HFlowContainer.new()
	slots.alignment = FlowContainer.ALIGNMENT_CENTER
	slots.add_theme_constant_override("h_separation", 8)
	slots.add_theme_constant_override("v_separation", 8)
	box.add_child(slots)
	_refs["slots"] = slots
	contenu.add_child(cadre)

	if _disponibles.size() < NOMBRE_COMPAGNONS_REQUIS:
		contenu.add_child(_label("Il vous faut au moins " + str(NOMBRE_COMPAGNONS_REQUIS) \
			+ " compagnons disponibles (expéditions et entraînements exclus).", 15, ROSE, HORIZONTAL_ALIGNMENT_CENTER))
		contenu.add_child(_label("Invoquez des compagnons à l'Autel d'Invocation.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var liste_scroll := ScrollContainer.new()
		liste_scroll.custom_minimum_size = Vector2(0, 300)
		liste_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var grille := HFlowContainer.new()
		grille.add_theme_constant_override("h_separation", 8)
		grille.add_theme_constant_override("v_separation", 8)
		liste_scroll.add_child(grille)
		_refs["cartes"] = grille
		contenu.add_child(liste_scroll)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var lancer: Button = _button("Déclencher la brèche", Vector2(0, 48), OR)
	lancer.disabled = _selection.size() != NOMBRE_COMPAGNONS_REQUIS or _disponibles.size() < NOMBRE_COMPAGNONS_REQUIS
	lancer.pressed.connect(_lancer_defi)
	_refs["btn_lancer"] = lancer
	boutons.add_child(lancer)
	var fermer: Button = _button("Fermer", Vector2(0, 48), CADRE)
	fermer.pressed.connect(close)
	boutons.add_child(fermer)
	contenu.add_child(boutons)
	_remplir_slots()
	_remplir_cartes()


func _show_combat() -> void:
	_mode = "combat"
	_clear_contenu()
	_refs["titre"].text = "ÉPREUVE DE DÉGÂTS — LA BRÈCHE"
	var contenu: VBoxContainer = _refs["contenu"]

	var infos := HBoxContainer.new()
	infos.alignment = BoxContainer.ALIGNMENT_CENTER
	infos.add_theme_constant_override("separation", 40)
	_refs["lbl_temps"] = _label("Temps restant : " + str(DUREE_DEFI_SECONDES) + " s", 20, OR, HORIZONTAL_ALIGNMENT_CENTER)
	infos.add_child(_refs["lbl_temps"])
	_refs["lbl_degats"] = _label("Dégâts infligés : 0", 20, VERT, HORIZONTAL_ALIGNMENT_CENTER)
	infos.add_child(_refs["lbl_degats"])
	contenu.add_child(infos)

	_refs["bar_temps"] = _barre()
	contenu.add_child(_refs["bar_temps"])

	var bloc_boss := _panel(ZONE_BG, ZONE_BORDER)
	var box_boss: VBoxContainer = _panel_box(bloc_boss)
	var ligne_boss := HBoxContainer.new()
	ligne_boss.add_theme_constant_override("separation", 18)
	box_boss.add_child(ligne_boss)
	ligne_boss.add_child(_portrait(CHEMIN_BOSS, 130, ROSE))
	var infos_boss := VBoxContainer.new()
	infos_boss.add_theme_constant_override("separation", 4)
	ligne_boss.add_child(infos_boss)
	infos_boss.add_child(_label("Gardien d'Éther", 24, ROSE))
	infos_boss.add_child(_label("PV abyssaux : " + _format_degats(BOSS_HP_MAX), 15, GRIS))
	_refs["bar_boss"] = _barre()
	box_boss.add_child(_refs["bar_boss"])
	contenu.add_child(bloc_boss)

	var grille := HFlowContainer.new()
	grille.alignment = FlowContainer.ALIGNMENT_CENTER
	grille.add_theme_constant_override("h_separation", 8)
	grille.add_theme_constant_override("v_separation", 8)
	contenu.add_child(grille)
	_refs["grille_equipe"] = grille
	_remplir_equipe()

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	var abandon: Button = _button("Abandonner le défi", Vector2(0, 44), CADRE)
	abandon.pressed.connect(_abandonner)
	boutons.add_child(abandon)
	contenu.add_child(boutons)


func _show_resultat(abandon: bool) -> void:
	_mode = "resultat"
	_clear_contenu()
	_refs["titre"].text = "Défi interrompu" if abandon else "Défi terminé"
	var contenu: VBoxContainer = _refs["contenu"]
	contenu.add_child(_label("Dégâts infligés : " + _format_degats(_degats_total), 26, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("Nouvel accès dans : " + _format_temps_restant(
		ProfileScript.etage_oublie_temps_restant(ProfileScript.get_nom())), 16, ROSE, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("", 8, TEXTE))

	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	box.add_child(_label("Classement local — meilleurs dégâts", 18, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var classement: Array = ProfileScript.get_etage_oublie().get("classement", [])
	if classement.is_empty():
		box.add_child(_label("Aucun dégât enregistré.", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var i: int = 0
		for e: Dictionary in classement:
			i += 1
			var couleur: Color = TEXTE
			if i <= 3:
				couleur = OR
			var ligne: String = "#" + str(i) + "  " + str(e.get("pseudo", "?")) + " — " \
				+ _format_degats(int(e.get("degats", 0))) + " dégâts"
			if i == 1 and _est_moi(str(e.get("pseudo", ""))):
				ligne += "  (vous)"
			box.add_child(_label(ligne, 15, couleur, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(cadre)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	var fermer: Button = _button("Fermer", Vector2(0, 44), CADRE)
	fermer.pressed.connect(close)
	boutons.add_child(fermer)
	contenu.add_child(boutons)


# ------------------------------------------------------------------ logique

func _rafraichir_disponibles() -> void:
	_disponibles = []
	for c: Dictionary in ProfileScript.get_compagnons():
		var nom: String = str(c.get("nom", ""))
		if ProfileScript.compagnon_en_expedition(nom) or ProfileScript.compagnon_en_entrainement(nom):
			continue
		_disponibles.append(c)
	_disponibles.sort_custom(_cmp_disponible)


static func _cmp_disponible(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("niveau", 1)) != int(vb.get("niveau", 1)):
		return int(va.get("niveau", 1)) > int(vb.get("niveau", 1))
	return str(va.get("nom", "")).naturalnocasecmp_to(str(vb.get("nom", ""))) < 0


func _toggle_compagnon(index: int) -> void:
	if index < 0 or index >= _disponibles.size():
		return
	var c: Dictionary = _disponibles[index]
	var pos: int = _selection.find(c)
	if pos >= 0:
		_selection.remove_at(pos)
	elif _selection.size() < NOMBRE_COMPAGNONS_REQUIS:
		_selection.append(c)
	_rafraichir_preparation()


func _rafraichir_preparation() -> void:
	if _mode != "preparation":
		return
	_remplir_slots()
	_remplir_cartes()
	var lancer: Button = _refs.get("btn_lancer")
	if lancer != null:
		lancer.disabled = _selection.size() != NOMBRE_COMPAGNONS_REQUIS


func _remplir_slots() -> void:
	var slots: HFlowContainer = _refs.get("slots")
	if slots == null:
		return
	for child: Node in slots.get_children():
		slots.remove_child(child)
		child.queue_free()
	for i: int in range(NOMBRE_COMPAGNONS_REQUIS):
		var slot := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.06, 0.10, 1.0)
		sb.border_color = ZONE_BORDER
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		slot.add_theme_stylebox_override("panel", sb)
		slot.custom_minimum_size = Vector2(96, 96)
		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		slot.add_child(box)
		if i < _selection.size():
			var c: Dictionary = _selection[i]
			box.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 42, GRIS))
			box.add_child(_label(_abrege(str(c.get("nom", "?")), 12), 14, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			box.add_child(_label("Vide", 15, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		slots.add_child(slot)


func _remplir_cartes() -> void:
	var grille: HFlowContainer = _refs.get("cartes")
	if grille == null:
		return
	for child: Node in grille.get_children():
		grille.remove_child(child)
		child.queue_free()
	for i: int in range(_disponibles.size()):
		var c: Dictionary = _disponibles[i]
		var selectionne: bool = _selection.find(c) >= 0
		var carte := Button.new()
		carte.focus_mode = Control.FOCUS_NONE
		carte.custom_minimum_size = Vector2(150, 160)
		var border: Color = ZONE_BORDER if not selectionne else OR
		var fond: Color = Color(0.09, 0.11, 0.22, 1.0) if not selectionne else Color(0.16, 0.14, 0.08, 1.0)
		carte.add_theme_stylebox_override("normal", _boite(fond, border))
		carte.add_theme_stylebox_override("hover", _boite(fond.lightened(0.08), border))
		carte.add_theme_stylebox_override("pressed", _boite(fond.darkened(0.10), border))
		carte.add_theme_stylebox_override("focus", _boite(fond, border))
		carte.add_theme_stylebox_override("disabled", _boite(Color(0.07, 0.08, 0.13, 1.0), Color(0.25, 0.27, 0.33, 1.0)))
		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 2)
		carte.add_child(box)
		box.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 54, GRIS))
		box.add_child(_label(_abrege(str(c.get("nom", "?")), 16), 16, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		var sigle: String = str(c.get("rarete", "C"))
		box.add_child(_label("Nv." + str(int(c.get("niveau", 1))) + " • " + sigle, 13, ItemsCatalog.rarete_couleur(sigle), HORIZONTAL_ALIGNMENT_CENTER))
		box.add_child(_label("ATK " + str(int(c.get("atk", 0))) + " • VIT " + str(int(c.get("vit", 0))), 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		carte.pressed.connect(_toggle_compagnon.bind(i))
		grille.add_child(carte)


func _lancer_defi() -> void:
	if _selection.size() != NOMBRE_COMPAGNONS_REQUIS:
		return
	_equipe = []
	_equipe.append({
		"nom": ProfileScript.get_nom(), "sous_titre": "Héros", "sprite": "",
		"attaque_base": maxi(80, ProfileScript.get_niveau_heros() * 8), "vitesse": 90,
		"accent": BLEU, "degats": 0, "label": null,
	})
	for c: Dictionary in _selection:
		var sigle: String = str(c.get("rarete", "C"))
		var mult: float = ItemsCatalog.rarete_multiplicateur(sigle)
		_equipe.append({
			"nom": str(c.get("nom", "Compagnon")), "sous_titre": sigle,
			"sprite": str(c.get("sprite", "")),
			"attaque_base": maxi(45, int(roundi(float(int(c.get("atk", 0))) * (0.85 + mult * 0.08)))),
			"vitesse": maxi(70, int(c.get("vit", 80))),
			"accent": ItemsCatalog.rarete_couleur(sigle), "degats": 0, "label": null,
		})
	_degats_total = 0
	_tick = 0
	_boss_hp = BOSS_HP_MAX
	_resultat_enregistre = false
	_accumulateur = 0.0
	_show_combat()
	_defi_en_cours = true


func _remplir_equipe() -> void:
	var grille: HFlowContainer = _refs.get("grille_equipe")
	if grille == null:
		return
	for p: Dictionary in _equipe:
		var carte := PanelContainer.new()
		carte.custom_minimum_size = Vector2(150, 140)
		carte.add_theme_stylebox_override("panel", _boite(Color(0.05, 0.06, 0.10, 1.0), ZONE_BORDER))
		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 2)
		carte.add_child(box)
		box.add_child(_portrait(_chemin_compagnon(str(p.get("sprite", ""))), 56, GRIS))
		box.add_child(_label(_abrege(str(p.get("nom", "?")), 16), 17, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		box.add_child(_label(str(p.get("sous_titre", "")), 13, p.get("accent", GRIS) as Color, HORIZONTAL_ALIGNMENT_CENTER))
		var lbl := _label("0 dégât", 14, OR, HORIZONTAL_ALIGNMENT_CENTER)
		box.add_child(lbl)
		p["label"] = lbl
		grille.add_child(carte)


func _tick_un_pas() -> void:
	_tick += 1
	var tick_degats: int = 0
	for p: Dictionary in _equipe:
		var d: int = _calculer_degats(p)
		p["degats"] = int(p.get("degats", 0)) + d
		tick_degats += d
		var lbl: Label = p.get("label")
		if lbl != null:
			lbl.text = _format_degats(int(p.get("degats", 0))) + " dégâts"
	_degats_total += tick_degats
	_boss_hp = maxi(0, _boss_hp - tick_degats)

	var lbl_temps: Label = _refs.get("lbl_temps")
	if lbl_temps != null:
		lbl_temps.text = "Temps restant : " + str(ceili(float(maxi(0, TICKS_TOTAL - _tick)) / float(TICKS_PAR_SECONDE))) + " s"
	var lbl_degats: Label = _refs.get("lbl_degats")
	if lbl_degats != null:
		lbl_degats.text = "Dégâts infligés : " + _format_degats(_degats_total)
	var bar_temps: ProgressBar = _refs.get("bar_temps")
	if bar_temps != null:
		bar_temps.value = float(maxi(0, TICKS_TOTAL - _tick)) / float(TICKS_TOTAL)
	var bar_boss: ProgressBar = _refs.get("bar_boss")
	if bar_boss != null:
		bar_boss.value = float(_boss_hp) / float(BOSS_HP_MAX)

	if _tick >= TICKS_TOTAL:
		_terminer(false)


## Dégâts d'un participant pour un tick (port de la formule du challenge).
func _calculer_degats(p: Dictionary) -> int:
	var variance: float = 0.88 + _rng.randf() * 0.26
	var bonus_vitesse: float = 1.0 + float(maxi(0, int(p.get("vitesse", 80)) - 80)) / 220.0
	var critique: float = 1.75 if _rng.randf() < 0.18 else 1.0
	return maxi(1, int(roundi(float(int(p.get("attaque_base", 45))) * bonus_vitesse * variance * critique)))


func _terminer(abandon: bool) -> void:
	if not _defi_en_cours:
		return
	_defi_en_cours = false
	if not _resultat_enregistre:
		ProfileScript.etage_oublie_enregistrer(ProfileScript.get_nom(), _degats_total)
		_resultat_enregistre = true
	_show_resultat(abandon)


func _abandonner() -> void:
	_terminer(true)


func _meilleur_degats() -> int:
	var meilleur: int = 0
	var pseudo: String = _normaliser(ProfileScript.get_nom())
	for e: Dictionary in ProfileScript.get_etage_oublie().get("classement", []):
		if _normaliser(str(e.get("pseudo", ""))) == pseudo:
			meilleur = maxi(meilleur, int(e.get("degats", 0)))
	return meilleur


func _est_moi(pseudo: String) -> bool:
	return _normaliser(str(pseudo)) == _normaliser(ProfileScript.get_nom())


static func _normaliser(texte: String) -> String:
	return str(texte).replace("\t", " ").strip_edges().to_lower()


func _chemin_compagnon(sprite: String) -> String:
	return CompagnonsData.sprite_path(sprite)


# ------------------------------------------------------------------ helpers

func _format_degats(n: int) -> String:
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


func _format_temps_restant(ms: int) -> String:
	var total: int = maxi(0, int(ms / 1000))
	var h: int = int(total / 3600)
	var m: int = int((total % 3600) / 60)
	var s: int = total % 60
	if h > 0:
		return "%02dh %02dm %02ds" % [h, m, s]
	return "%02dm %02ds" % [m, s]


func _abrege(texte: String, maximum: int) -> String:
	var t: String = str(texte)
	if t.length() <= maximum:
		return t
	return t.left(maximum - 1) + "."


func _portrait(chemin: String, taille: int, fond: Color) -> TextureRect:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(taille, taille)
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not chemin.is_empty() and ResourceLoader.exists(chemin):
		tr.texture = load(chemin)
	else:
		tr.texture = _texture_placeholder(fond)
	return tr


func _texture_placeholder(fond: Color) -> ImageTexture:
	var img := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	img.fill(fond)
	return ImageTexture.create_from_image(img)


func _barre() -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.value = 1.0
	bar.custom_minimum_size = Vector2(0, 12)
	bar.show_percentage = false
	return bar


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


func _boite(fond: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fond
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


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
	var bg: Color = Color(0.09, 0.11, 0.22, 1.0)
	btn.add_theme_stylebox_override("normal", _boite(bg, border))
	btn.add_theme_stylebox_override("hover", _boite(bg.lightened(0.12), border))
	btn.add_theme_stylebox_override("pressed", _boite(bg.darkened(0.10), border))
	btn.add_theme_stylebox_override("focus", _boite(bg, border))
	btn.add_theme_stylebox_override("disabled", _boite(Color(0.07, 0.08, 0.13, 1.0), Color(0.25, 0.27, 0.33, 1.0)))
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", TEXTE)
	btn.add_theme_color_override("font_disabled_color", GRIS)
	btn.add_theme_font_size_override("font_size", 16)
	return btn
