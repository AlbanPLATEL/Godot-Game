extends Panel
class_name AcademieUI

## Académie des Tacticiens (port d'AcademieScreen + PlayerEconomie) :
## 6 branches d'améliorations passives (5 niveaux, coût 1500 + niveau*900),
## 4 formations tactiques, et l'entraînement des compagnons (2 h / 6 h / 12 h ;
## XP au retour : 180 * heures + niveau * 35, port de recupererEntrainementCompagnon).

const ProfileScript := preload("res://scripts/profile.gd")
const CompagnonsData := preload("res://scripts/buildings/compagnons_data.gd")

const MAX_NIVEAU := 5

const VOIES := [
	{"key": "strategie_experience", "nom": "Stratégie - Expérience", "desc": "+5 % d'XP globale par niveau."},
	{"key": "strategie_vitesse", "nom": "Stratégie - Vitesse", "desc": "+4 de vitesse des compagnons par niveau."},
	{"key": "strategie_cooldown", "nom": "Stratégie - Cooldown", "desc": "-5 % de cooldowns par niveau."},
	{"key": "defense_armure", "nom": "Défense - Armure", "desc": "+5 de défense par niveau."},
	{"key": "defense_resistance", "nom": "Défense - Résistance", "desc": "+3 de défense et +18 PV par niveau."},
	{"key": "utilite_inventaire", "nom": "Utilité - Inventaire", "desc": "+4 slots d'inventaire par niveau."},
]

const FORMATIONS := [
	{"key": "EQUILIBREE", "libelle": "Équilibrée", "desc": "Aucun malus, idéale pour une progression stable."},
	{"key": "LIGNE_AVANT_RENFORCEE", "libelle": "Ligne Avant Renforcée", "desc": "Plus de résistance, mais une cadence légèrement réduite."},
	{"key": "PINCE_MAGIQUE", "libelle": "Pincer Magique", "desc": "Accentue l'offensive et les dégâts de zone."},
	{"key": "ASSAUT_ECLAIR", "libelle": "Assaut Éclair", "desc": "Accélère l'escouade pour jouer plus tôt."},
]

const HEURES_ENTRAINEMENT := [2, 6, 12]

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const JAUNE := Color(1.0, 0.85, 0.40, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _refs: Dictionary = {}


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -490.0
	offset_top = -390.0
	offset_right = 490.0
	offset_bottom = 390.0
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_rafraichir()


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
	_refs["titre"] = _label("ACADÉMIE DES TACTICIENS", 26, OR)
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
	_refs["contenu"].add_theme_constant_override("separation", 8)
	scroll.add_child(_refs["contenu"])
	_refs["info"] = _label("", 14, VERT)
	root.add_child(_refs["info"])
	_rafraichir()


# ------------------------------------------------------------------ vue

func _rafraichir() -> void:
	if not _built:
		return
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()

	var bonus_xp: int = 5 * ProfileScript.get_academie_level("strategie_experience")
	var bonus_vitesse: int = 4 * ProfileScript.get_academie_level("strategie_vitesse")
	var bonus_cooldown: int = 5 * ProfileScript.get_academie_level("strategie_cooldown")
	var bonus_defense: int = 5 * ProfileScript.get_academie_level("defense_armure") \
		+ 3 * ProfileScript.get_academie_level("defense_resistance")
	var bonus_inventaire: int = 4 * ProfileScript.get_academie_level("utilite_inventaire")
	contenu.add_child(_label("Bonus : XP +" + str(bonus_xp) + "%  •  Vitesse +" + str(bonus_vitesse) \
		+ "  •  Cooldowns -" + str(bonus_cooldown) + "%  •  Défense +" + str(bonus_defense) \
		+ "  •  Inventaire +" + str(bonus_inventaire) + " slots", 15, BLEU))

	contenu.add_child(_label("Arbre de compétences passives", 18, OR))
	for voie: Dictionary in VOIES:
		var key: String = str(voie["key"])
		var niveau: int = ProfileScript.get_academie_level(key)
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var textes := VBoxContainer.new()
		textes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textes.add_theme_constant_override("separation", 2)
		textes.add_child(_label(str(voie["nom"]) + " - niveau " + str(niveau) + "/" + str(MAX_NIVEAU), 16, TEXTE))
		textes.add_child(_label(str(voie["desc"]), 13, GRIS))
		ligne.add_child(textes)
		var btn: Button
		if niveau >= MAX_NIVEAU:
			btn = _button("Max", Vector2(150, 40), CADRE)
			btn.disabled = true
		else:
			var cout: int = 1500 + niveau * 900
			btn = _button("Améliorer (" + str(cout) + " or)", Vector2(230, 40), CADRE)
			btn.pressed.connect(_ameliorer.bind(key))
		ligne.add_child(btn)
		contenu.add_child(ligne)

	contenu.add_child(_label("Formations tactiques", 18, OR))
	var formation_active: String = ProfileScript.get_formation()
	var trouve: Dictionary = FORMATIONS[0]
	for f: Dictionary in FORMATIONS:
		if str(f["key"]) == formation_active:
			trouve = f
	contenu.add_child(_label("Active : " + str(trouve["libelle"]) + " — " + str(trouve["desc"]), 15, JAUNE))
	for f: Dictionary in FORMATIONS:
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var desc: Label = _label(str(f["desc"]), 14, TEXTE)
		desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ligne.add_child(desc)
		var btn: Button = _button(str(f["libelle"]), Vector2(200, 40), CADRE)
		btn.disabled = str(f["key"]) == formation_active
		btn.pressed.connect(_choisir_formation.bind(str(f["key"])))
		ligne.add_child(btn)
		contenu.add_child(ligne)

	contenu.add_child(_label("Formation de compagnons", 18, OR))
	var aucun: bool = true
	var exps: Array = ProfileScript.get_expeditions()
	for i in range(exps.size()):
		var e: Dictionary = exps[i]
		if str(e.get("type", "")) != "ENTRAINEMENT":
			continue
		aucun = false
		var nom: String = str(e.get("compagnon_nom", "?"))
		var terminee: bool = ProfileScript._maintenant_millis() >= int(e.get("fin_ms", 0))
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var textes := VBoxContainer.new()
		textes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var etat: String = "terminé" if terminee else "reste " + _formater_duree(int(e.get("fin_ms", 0)) - ProfileScript._maintenant_millis())
		textes.add_child(_label(nom + " - " + etat, 15, TEXTE))
		ligne.add_child(textes)
		var btn: Button = _button("Récupérer", Vector2(130, 40), CADRE)
		btn.disabled = not terminee
		btn.pressed.connect(_recuperer.bind(i))
		ligne.add_child(btn)
		contenu.add_child(ligne)
	if aucun:
		contenu.add_child(_label("Aucun entraînement en cours.", 14, GRIS))
	for c: Dictionary in ProfileScript.get_compagnons():
		var nom_c: String = str(c.get("nom", "?"))
		var occupe: bool = ProfileScript.compagnon_en_entrainement(nom_c)
		var ligne_c := HBoxContainer.new()
		ligne_c.add_theme_constant_override("separation", 6)
		var textes_c := VBoxContainer.new()
		textes_c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		textes_c.add_child(_label(nom_c + " - niveau " + str(int(c.get("niveau", 1))), 15, TEXTE))
		ligne_c.add_child(textes_c)
		for h: int in HEURES_ENTRAINEMENT:
			var btn_h: Button = _button(str(h) + "h", Vector2(70, 38), CADRE)
			btn_h.disabled = occupe
			btn_h.pressed.connect(_lancer_entrainement.bind(nom_c, h))
			ligne_c.add_child(btn_h)
		contenu.add_child(ligne_c)


# ------------------------------------------------------------------ actions

func _ameliorer(key: String) -> void:
	if ProfileScript.ameliorer_academie(key):
		_info("Amélioration acquise.")
	else:
		_info("Or insuffisant ou branche au maximum.")
	_rafraichir()


func _choisir_formation(key: String) -> void:
	ProfileScript.set_formation(key)
	for f: Dictionary in FORMATIONS:
		if str(f["key"]) == key:
			_info("Formation adoptée : " + str(f["libelle"]) + ".")
			break
	_rafraichir()


## Port de lancerEntrainementCompagnon (bloqué si déjà en entraînement).
func _lancer_entrainement(nom: String, heures: int) -> void:
	if heures <= 0:
		return
	if ProfileScript.compagnon_en_entrainement(nom):
		_info("Ce compagnon est indisponible.")
		return
	var maintenant: int = ProfileScript._maintenant_millis()
	ProfileScript.ajouter_expedition({
		"compagnon_id": _compagnon_id(nom), "compagnon_nom": nom,
		"compagnon_sprite": _compagnon_sprite(nom), "compagnon_rarete": _compagnon_rarete(nom),
		"secteur": heures, "type": "ENTRAINEMENT",
		"debut_ms": maintenant, "fin_ms": maintenant + heures * 3600000,
	})
	_info(str(nom) + " part s'entraîner.")
	_rafraichir()


## Port de recupererEntrainementCompagnon : XP = 180 * heures + niveau * 35.
func _recuperer(index: int) -> void:
	var exps: Array = ProfileScript.get_expeditions()
	if index < 0 or index >= exps.size():
		return
	var e: Dictionary = exps[index]
	if str(e.get("type", "")) != "ENTRAINEMENT" or ProfileScript._maintenant_millis() < int(e.get("fin_ms", 0)):
		_info("Entraînement non terminé.")
		return
	var compagnon: Dictionary = {}
	var id_exp: String = str(e.get("compagnon_id", ""))
	if not id_exp.is_empty():
		for c: Dictionary in ProfileScript.get_compagnons():
			if str(c.get("id", "")) == id_exp:
				compagnon = c
				break
	else:
		for c: Dictionary in ProfileScript.get_compagnons():
			if str(c.get("nom", "")).to_lower() == str(e.get("compagnon_nom", "")).to_lower():
				compagnon = c
				break
	ProfileScript.retirer_expedition(index)
	if compagnon.is_empty():
		_info("Compagnon introuvable.")
		_rafraichir()
		return
	var gain: int = 180 * maxi(1, int(e.get("secteur", 2))) + int(compagnon.get("niveau", 1)) * 35
	ProfileScript.compagnon_gagner_xp(str(compagnon.get("nom", "")), gain)
	_info(str(compagnon.get("nom", "?")) + " gagne " + str(gain) + " XP.")
	_rafraichir()


func _compagnon_id(nom: String) -> String:
	for c: Dictionary in ProfileScript.get_compagnons():
		if str(c.get("nom", "")).to_lower() == str(nom).to_lower():
			return str(c.get("id", ""))
	return ""


func _compagnon_sprite(nom: String) -> String:
	for c: Dictionary in ProfileScript.get_compagnons():
		if str(c.get("nom", "")).to_lower() == str(nom).to_lower():
			return CompagnonsData.sprite_path(str(c.get("sprite", "")))
	return ""


func _compagnon_rarete(nom: String) -> String:
	for c: Dictionary in ProfileScript.get_compagnons():
		if str(c.get("nom", "")).to_lower() == str(nom).to_lower():
			return str(c.get("rarete", "C"))
	return "C"


func _info(t: String) -> void:
	if _refs.has("info"):
		_refs["info"].text = t


# ------------------------------------------------------------------ helpers

func _formater_duree(ms: int) -> String:
	var total: int = maxi(0, int(ms / 1000.0))
	var h: int = int(total / 3600.0)
	var m: int = int((total % 3600) / 60.0)
	var s: int = total % 60
	if h > 0:
		return "%02dh %02dm %02ds" % [h, m, s]
	return "%02dm %02ds" % [m, s]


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
