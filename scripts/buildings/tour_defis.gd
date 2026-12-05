extends Panel
class_name TourDefisUI

## Tour des Défis (port de CombatModes.tour + WaveBuilder + AllyTeamBuilder +
## TourInfinieRecompenses + ModificateurDefi + ClassementTourManager) :
## ascension sans fin — une vague par étage, modificateur de défi tiré par vague,
## boss tous les 10 étages, +10 % de PV entre les vagues, récompenses par palier,
## classement local et record. Chaque vague se résout par un combat auto (bouton) ;
## l'ascension s'achève à la défaite (ou à l'abandon, qui conserve les récompenses,
## comme la fuite Java).
## Adaptations documentées : le modificateur est tiré par le RNG du panneau (et non
## par celui de la vague) ; les PV ne sont pas répercutés dans le profil entre les
## vagues (le Java tour ne fait pas de syncBack non plus) ; un allié soigné entre les
## vagues repasse à 1 PV minimum ; le héros est construit sur team.json (le Java
## utilise les stats du héros) ; la résonance ne compte que les compagnons, comme le
## port Java (le héros Lumière et le familier sont exclus).

const ProfileScript := preload("res://scripts/profile.gd")
const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const WalletScript := preload("res://scripts/wallet.gd")
const CompagnonsData := preload("res://scripts/buildings/compagnons_data.gd")
const TourAllyBuilderScript := preload("res://scripts/buildings/tour_ally_builder.gd")
const BattleUnitScript := preload("res://scripts/battle/battle_unit.gd")
const BattleDataScript := preload("res://scripts/battle/battle_data.gd")
const BattleRunnerScript := preload("res://scripts/battle/battle_runner.gd")

const MODIFIERS := [
	{"libelle": "Ennemis enragés", "type": "Malus", "description": "PV ×1.0, attaque ×1.3", "pv": 1.0, "atk": 1.3},
	{"libelle": "Ennemis aveuglés", "type": "Malus", "description": "PV ×1.33, attaque ×1.0", "pv": 1.33, "atk": 1.0},
	{"libelle": "Ennemis affaiblis", "type": "Bonus", "description": "PV ×1.0, attaque ×0.75", "pv": 1.0, "atk": 0.75},
	{"libelle": "Ennemis fragiles", "type": "Bonus", "description": "PV ×0.75, attaque ×1.0", "pv": 0.75, "atk": 1.0},
]
const MATERIAUX := ["cuir", "bois", "cuivre", "fer", "or", "diamant", "adamantine",
	"etherium", "celestial", "infernal", "astral", "sinaris", "nerarium", "galactite"]
const RESSOURCES := ["peau_tannee", "morceau_bois", "lingot_cuivre", "lingot_fer",
	"lingot_or", "eclat_diamant", "fragment_adamantine", "cristal_etherium", "eclat_celestial",
	"noyau_infernal", "poussiere_astrale", "cristal_sinaris", "alliage_nerarium", "fragment_galactite"]
const MONSTRES_PAR_PALIER := 10
const MAX_COMPAGNONS := 4
const HEAL_BETWEEN_WAVES := 0.10

const FORMATIONS := [
	{"key": "EQUILIBREE", "libelle": "Équilibrée"},
	{"key": "LIGNE_AVANT_RENFORCEE", "libelle": "Ligne Avant Renforcée"},
	{"key": "PINCE_MAGIQUE", "libelle": "Pincer Magique"},
	{"key": "ASSAUT_ECLAIR", "libelle": "Assaut Éclair"},
]

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const ROSE := Color(1.0, 0.61, 0.66, 1.0)
const ROUGE := Color(1.0, 0.45, 0.45, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)

var _built: bool = false
var _mode: String = "accueil"
var _refs: Dictionary = {}
var _selection: Array = []
var _allies: Array = []
var _kills: int = 0
var _wave: int = 1
var _running: bool = false
var _log_lines: Array = []
var _rng := RandomNumberGenerator.new()
var _runner: Variant


func _ready() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -540.0
	offset_top = -380.0
	offset_right = 540.0
	offset_bottom = 380.0
	_rng.seed = Time.get_ticks_msec()
	_ensure_built()
	visible = false


func open() -> void:
	_ensure_built()
	visible = true
	_mode = "accueil"
	_running = false
	_selection = []
	_allies = []
	_kills = 0
	_wave = 1
	_log_lines = []
	_show_accueil()


func close() -> void:
	_running = false
	visible = false


func esc() -> bool:
	if _mode == "combat" and _running:
		_finir()
		return true
	if _mode == "equipe":
		_show_accueil()
		return true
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
	_refs["titre"] = _label("TOUR DES DÉFIS", 26, OR)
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
	_runner = BattleRunnerScript.new()
	_show_accueil()


func _clear_contenu() -> void:
	var contenu: VBoxContainer = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()


# ------------------------------------------------------------------ accueil

func _show_accueil() -> void:
	_mode = "accueil"
	_running = false
	_clear_contenu()
	_refs["titre"].text = "TOUR DES DÉFIS"
	var contenu: VBoxContainer = _refs["contenu"]
	contenu.add_child(_label("Record : " + str(ProfileScript.get_record_tour_defis()) + " monstres  •  Palier de défi : " \
		+ str(ProfileScript.get_palier_defis()), 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(_label("Vagues infinies de monstres avec un modificateur de défi tiré au sort par vague. \
Boss tous les 10 étages. Vos PV se régénèrent un peu entre les vagues ; l'ascension s'achève \
quand toute l'escouade tombe. Les récompenses sont attribuées même en cas d'abandon.", 14, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))

	var cadre_m := _panel(ZONE_BG, ZONE_BORDER)
	var box_m: VBoxContainer = _panel_box(cadre_m)
	box_m.add_child(_label("Modificateurs de défi (tirés au sort par vague)", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	for m: Dictionary in MODIFIERS:
		var couleur: Color = ROSE if str(m["type"]) == "Malus" else VERT
		box_m.add_child(_label(str(m["libelle"]) + " [" + str(m["type"]) + "] — " + str(m["description"]), 14, couleur, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(cadre_m)

	var cadre_r := _panel(ZONE_BG, ZONE_BORDER)
	var box_r: VBoxContainer = _panel_box(cadre_r)
	box_r.add_child(_label("Récompenses de fin d'ascension", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	box_r.add_child(_label("Or : n × 2500 + n² × 150  •  Rubis : max(1, n/5)  •  Matériau de palier × max(1, n/4)", 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	box_r.add_child(_label("Équipements des boutiques (armes, armures, bijoux) : min(12, 1 + n/8), palier dégressif", 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	box_r.add_child(_label("Runes : n/25  •  Tour des Défis en plus : un coffre par palier de 10 monstres \
(rubis cumulés 5·p, rune aux paliers pairs)", 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(cadre_r)

	var cadre_c := _panel(ZONE_BG, ZONE_BORDER)
	var box_c: VBoxContainer = _panel_box(cadre_c)
	box_c.add_child(_label("Classement — Tour des Défis", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var classement: Array = ProfileScript.get_classement_tour("defis")
	if classement.is_empty():
		box_c.add_child(_label("Aucune ascension enregistrée.", 14, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var shown: int = mini(10, classement.size())
		for i in range(shown):
			var e: Dictionary = classement[i]
			box_c.add_child(_label("#" + str(i + 1) + "  " + str(e.get("pseudo", "?")) + " — " \
				+ str(int(e.get("monstres", 0))) + " monstres", 14, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(cadre_c)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var start: Button = _button("Composer l'escouade", Vector2(0, 46), OR)
	start.pressed.connect(_show_equipe)
	boutons.add_child(start)
	var fermer: Button = _button("Fermer", Vector2(0, 46), CADRE)
	fermer.pressed.connect(close)
	boutons.add_child(fermer)
	contenu.add_child(boutons)


# ------------------------------------------------------------------ équipe

func _show_equipe() -> void:
	_mode = "equipe"
	_clear_contenu()
	_refs["titre"].text = "TOUR DES DÉFIS — ESCOUADE"
	var contenu: VBoxContainer = _refs["contenu"]
	var bd := BattleDataScript.new()
	bd.load_from_directory()
	var heros: Array = bd.default_team()
	var noms_heros: Array = []
	for hid: Variant in heros:
		noms_heros.append(str(bd.monster(str(hid)).get("name", str(hid))))
	contenu.add_child(_label("Escouade : 4 héros (" + ", ".join(noms_heros) + ") + " \
		+ str(_selection.size()) + "/" + str(MAX_COMPAGNONS) + " compagnons" + _familier_suffix(), 15, OR, HORIZONTAL_ALIGNMENT_CENTER))

	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	var slots := HFlowContainer.new()
	slots.alignment = FlowContainer.ALIGNMENT_CENTER
	slots.add_theme_constant_override("h_separation", 8)
	slots.add_theme_constant_override("v_separation", 8)
	box.add_child(slots)
	for i in range(MAX_COMPAGNONS):
		var slot := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.06, 0.10, 1.0)
		sb.border_color = ZONE_BORDER
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		slot.add_theme_stylebox_override("panel", sb)
		slot.custom_minimum_size = Vector2(110, 110)
		var sbox := VBoxContainer.new()
		sbox.alignment = BoxContainer.ALIGNMENT_CENTER
		sbox.add_theme_constant_override("separation", 2)
		slot.add_child(sbox)
		if i < _selection.size():
			var c: Dictionary = _selection[i]
			sbox.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 42, GRIS))
			sbox.add_child(_label(_abrege(str(c.get("nom", "?")), 14), 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
			sbox.add_child(_label("Nv." + str(int(c.get("niveau", 1))), 12, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			sbox.add_child(_label("Compagnon", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
			sbox.add_child(_label("libre", 12, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		slots.add_child(slot)
	var fam_slot := PanelContainer.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.05, 0.06, 0.10, 1.0)
	fsb.border_color = ZONE_BORDER
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(4)
	fam_slot.add_theme_stylebox_override("panel", fsb)
	fam_slot.custom_minimum_size = Vector2(110, 110)
	var fbox := VBoxContainer.new()
	fbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fbox.add_theme_constant_override("separation", 2)
	fam_slot.add_child(fbox)
	var fam: Dictionary = _familier_actif()
	if fam.is_empty():
		fbox.add_child(_label("Familier", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		fbox.add_child(_label("aucun actif", 12, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		fbox.add_child(_portrait(str(fam.get("sprite", "")), 42, GRIS))
		fbox.add_child(_label(_abrege(str(fam.get("nom", "?")), 14), 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		fbox.add_child(_label("ATQ +" + str(int(fam.get("bonus_degats", 0))) + " DEF +" + str(int(fam.get("bonus_def", 0))), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	slots.add_child(fam_slot)
	contenu.add_child(cadre)

	var resonance: float = TourAllyBuilderScript.resonance(_selection)
	var crit_res: int = TourAllyBuilderScript.crit_resonance(_selection)
	if resonance > 0.0:
		contenu.add_child(_label("Résonance : +" + str(int(resonance * 100)) + " % PV et ATK (2+ compagnons d'un même élément primaire)", 14, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	if crit_res > 0:
		contenu.add_child(_label("Critique +" + str(crit_res) + " % (jokers Lumière/Ténèbres parmi les compagnons)", 14, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	var form: Dictionary = TourAllyBuilderScript.formation_bonus(ProfileScript.get_formation())
	contenu.add_child(_label("Formation : " + _formation_libelle() + " (ATK " + _signe(int(form.get("atk", 0))) \
		+ " / DEF " + _signe(int(form.get("def", 0))) + " / VIT " + _signe(int(form.get("spd", 0))) \
		+ " / CRIT " + _signe(int(form.get("crit", 0))) + ")", 14, JAUNE, HORIZONTAL_ALIGNMENT_CENTER))

	var dispo: Array = _compagnons_disponibles()
	_refs["dispo"] = dispo
	if dispo.is_empty():
		contenu.add_child(_label("Aucun compagnon disponible (expéditions, entraînements et K.O. exclus).", 15, ROSE, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(0, 250)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var grille := HFlowContainer.new()
		grille.alignment = FlowContainer.ALIGNMENT_CENTER
		grille.add_theme_constant_override("h_separation", 8)
		grille.add_theme_constant_override("v_separation", 8)
		scroll.add_child(grille)
		contenu.add_child(scroll)
		for i in range(dispo.size()):
			var c: Dictionary = dispo[i]
			var selectionne: bool = _selection.find(c) >= 0
			var carte := Button.new()
			carte.focus_mode = Control.FOCUS_NONE
			carte.custom_minimum_size = Vector2(150, 168)
			var border: Color = ZONE_BORDER if not selectionne else OR
			var fond: Color = Color(0.09, 0.11, 0.22, 1.0) if not selectionne else Color(0.16, 0.14, 0.08, 1.0)
			carte.add_theme_stylebox_override("normal", _boite(fond, border))
			carte.add_theme_stylebox_override("hover", _boite(fond.lightened(0.08), border))
			carte.add_theme_stylebox_override("pressed", _boite(fond.darkened(0.10), border))
			carte.add_theme_stylebox_override("focus", _boite(fond, border))
			var cbox := VBoxContainer.new()
			cbox.alignment = BoxContainer.ALIGNMENT_CENTER
			cbox.add_theme_constant_override("separation", 2)
			carte.add_child(cbox)
			cbox.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 50, GRIS))
			cbox.add_child(_label(_abrege(str(c.get("nom", "?")), 18), 15, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
			var sigle: String = str(c.get("rarete", "C"))
			cbox.add_child(_label("Nv." + str(int(c.get("niveau", 1))) + " • " + sigle, 12, ItemsCatalog.rarete_couleur(sigle), HORIZONTAL_ALIGNMENT_CENTER))
			cbox.add_child(_label("PV " + str(int(c.get("hp", int(c.get("pv", 0))))) + "/" + str(int(c.get("pv", 0))), 12, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
			cbox.add_child(_label("ATK " + str(int(c.get("atk", 0))) + " • DEF " + str(int(c.get("def", 0))) + " • VIT " + str(int(c.get("vit", 0))), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
			cbox.add_child(_label(str(c.get("element", "")), 12, BLEU, HORIZONTAL_ALIGNMENT_CENTER))
			carte.pressed.connect(_toggle_compagnon.bind(i))
			grille.add_child(carte)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var start: Button = _button("Commencer l'ascension", Vector2(0, 46), OR)
	start.pressed.connect(_commencer)
	boutons.add_child(start)
	var retour: Button = _button("Retour", Vector2(0, 46), CADRE)
	retour.pressed.connect(_show_accueil)
	boutons.add_child(retour)
	contenu.add_child(boutons)


func _toggle_compagnon(index: int) -> void:
	var dispo: Array = _refs.get("dispo", [])
	if index < 0 or index >= dispo.size():
		return
	var c: Dictionary = dispo[index]
	var pos: int = _selection.find(c)
	if pos >= 0:
		_selection.remove_at(pos)
	elif _selection.size() < MAX_COMPAGNONS:
		_selection.append(c)
	_show_equipe()


func _commencer() -> void:
	var ctx: Dictionary = _ctx()
	_allies = []
	var bd := BattleDataScript.new()
	bd.load_from_directory()
	var team: Array = bd.default_team()
	for i in range(team.size()):
		var u: Dictionary = TourAllyBuilderScript.make_hero(str(team[i]), i, ctx)
		if not u.is_empty():
			_allies.append(u)
	for i in range(_selection.size()):
		var u2: Dictionary = TourAllyBuilderScript.make_compagnon(_selection[i], ctx, i)
		if not u2.is_empty():
			_allies.append(u2)
	var fam: Dictionary = _familier_actif()
	if not fam.is_empty():
		_allies.append(TourAllyBuilderScript.make_familier(fam, ctx))
	_kills = 0
	_wave = 1
	_running = true
	_log_lines = []
	_show_combat()
	_combattre()


func _compagnons_disponibles() -> Array:
	var dispo: Array = []
	for c: Dictionary in ProfileScript.get_compagnons():
		var nom: String = str(c.get("nom", ""))
		var hp: int = int(c.get("hp", int(c.get("pv", 0))))
		if hp <= 0:
			continue
		if ProfileScript.compagnon_en_expedition(nom) or ProfileScript.compagnon_en_entrainement(nom):
			continue
		dispo.append(c)
	dispo.sort_custom(_cmp_disponible)
	return dispo


static func _cmp_disponible(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("niveau", 1)) != int(vb.get("niveau", 1)):
		return int(va.get("niveau", 1)) > int(vb.get("niveau", 1))
	return str(va.get("nom", "")).naturalnocasecmp_to(str(vb.get("nom", ""))) < 0


func _familier_actif() -> Dictionary:
	for f: Dictionary in ProfileScript.get_familiers():
		if bool(f.get("actif", false)) and int(f.get("pv", 0)) > 0:
			return f
	return {}


func _familier_suffix() -> String:
	return " + familier" if not _familier_actif().is_empty() else ""


func _ctx() -> Dictionary:
	var form: Dictionary = TourAllyBuilderScript.formation_bonus(ProfileScript.get_formation())
	return {"resonance": TourAllyBuilderScript.resonance(_selection),
		"crit_resonance": TourAllyBuilderScript.crit_resonance(_selection),
		"formation": form,
		"academy_hp": 18 * ProfileScript.get_academie_level("defense_resistance"),
		"academy_def": 5 * ProfileScript.get_academie_level("defense_armure") \
			+ 3 * ProfileScript.get_academie_level("defense_resistance"),
		"academy_spd": 4 * ProfileScript.get_academie_level("strategie_vitesse")}


func _formation_libelle() -> String:
	var active: String = ProfileScript.get_formation()
	for f: Dictionary in FORMATIONS:
		if str(f["key"]) == active:
			return str(f["libelle"])
	return "Équilibrée"


func _signe(v: int) -> String:
	return ("+" + str(v)) if v > 0 else str(v)


const JAUNE := Color(1.0, 0.85, 0.40, 1.0)


# ------------------------------------------------------------------ combat

func _show_combat() -> void:
	_mode = "combat"
	_clear_contenu()
	_refs["titre"].text = "TOUR DES DÉFIS — ÉTAGE " + str(_wave)
	var contenu: VBoxContainer = _refs["contenu"]
	var infos := HBoxContainer.new()
	infos.alignment = BoxContainer.ALIGNMENT_CENTER
	infos.add_theme_constant_override("separation", 40)
	infos.add_child(_label("Étage " + str(_wave), 22, OR, HORIZONTAL_ALIGNMENT_CENTER))
	infos.add_child(_label("Monstres vaincus : " + str(_kills), 18, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	contenu.add_child(infos)

	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	box.add_child(_label("Escouade (PV conservés entre les vagues, +10 % de PV après chaque victoire)", 15, OR, HORIZONTAL_ALIGNMENT_CENTER))
	for a: Dictionary in _allies:
		var hp: int = int(a.get("hp", 0))
		var mx: int = BattleUnitScript.max_hp(a)
		var ratio: float = 0.0 if mx <= 0 else float(hp) / float(mx)
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 8)
		var nm: Label = _label(_abrege(str(a.get("name", "?")), 22), 14, TEXTE)
		nm.custom_minimum_size = Vector2(150, 0)
		ligne.add_child(nm)
		var barre: ProgressBar = _barre()
		barre.value = ratio
		barre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ligne.add_child(barre)
		ligne.add_child(_label(str(hp) + "/" + str(mx), 13, GRIS))
		box.add_child(ligne)
	contenu.add_child(cadre)

	var cadre_log := _panel(ZONE_BG, ZONE_BORDER)
	var box_log: VBoxContainer = _panel_box(cadre_log)
	box_log.add_child(_label("Journal", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 160)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var log_box := VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 2)
	for l: Dictionary in _log_lines:
		log_box.add_child(_label(str(l.get("text", "")), 13, l.get("color", TEXTE) as Color, HORIZONTAL_ALIGNMENT_CENTER))
	scroll.add_child(log_box)
	box_log.add_child(scroll)
	contenu.add_child(cadre_log)

	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var combattre: Button = _button("Combattre la vague " + str(_wave), Vector2(0, 46), OR)
	combattre.pressed.connect(_combattre)
	boutons.add_child(combattre)
	var abandon: Button = _button("Abandonner", Vector2(0, 46), CADRE)
	abandon.pressed.connect(_abandonner)
	boutons.add_child(abandon)
	contenu.add_child(boutons)


## Une vague : modificateur tiré par le RNG du panneau, combat auto, décompte des
## éliminations (ids ennemis "Ew{N}e{i}"), soin inter-vagues de 10 % (ressuscite à 1 PV).
func _combattre() -> void:
	if not _running or _allies.is_empty():
		return
	var mod: Dictionary = MODIFIERS[_rng.randi_range(0, MODIFIERS.size() - 1)]
	var engine: Variant = _runner.new_battle_tour_wave(_allies, _wave, _rng.randi(), float(mod["pv"]), float(mod["atk"]))
	if engine == null:
		_log("Erreur de construction de la vague.", ROSE)
		return
	var events: Array = engine.run_to_end()
	var kills_wave: int = 0
	for ev: Dictionary in events:
		if str(ev.get("kind", "")) == "unit_died" and str(ev.get("unit_id", "")).begins_with("E"):
			kills_wave += 1
	_kills += kills_wave
	var victory: bool = bool(engine.result().get("victory", false))
	_log("Vague " + str(_wave) + " [" + str(mod["libelle"]) + " — " + str(mod["type"]) + "] : " \
		+ str(kills_wave) + " monstre(s) vaincu(s)" + (" — victoire." if victory else " — défaite."), (VERT if victory else ROUGE))
	if victory:
		for a: Dictionary in _allies:
			BattleUnitScript.apply_heal(a, maxi(1, int(roundi(float(BattleUnitScript.max_hp(a)) * HEAL_BETWEEN_WAVES))))
		_wave += 1
		_show_combat()
	else:
		_finir()


func _log(texte: String, couleur: Color) -> void:
	_log_lines.append({"text": texte, "color": couleur})
	if _log_lines.size() > 40:
		_log_lines.remove_at(0)


func _abandonner() -> void:
	if _running:
		_finir()


func _finir() -> void:
	_running = false
	var lines: Array = ["Monstres vaincus : " + str(_kills) + " — vague " + str(_wave)]
	lines.append_array(_tower_end(_kills))
	_mode = "resultat"
	_clear_contenu()
	_refs["titre"].text = "FIN DE L'ASCENSION"
	var contenu: VBoxContainer = _refs["contenu"]
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	for i in range(lines.size()):
		var t: String = str(lines[i])
		var couleur: Color = TEXTE
		if i == 0 or t.contains("NOUVEAU RECORD"):
			couleur = OR
		var l: Label = _label(t, 15, couleur, HORIZONTAL_ALIGNMENT_CENTER)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
	scroll.add_child(box)
	contenu.add_child(scroll)
	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 20)
	var rejouer: Button = _button("Rejouer", Vector2(0, 44), OR)
	rejouer.pressed.connect(_rejouer)
	boutons.add_child(rejouer)
	var retour: Button = _button("Retour", Vector2(0, 44), CADRE)
	retour.pressed.connect(_show_accueil)
	boutons.add_child(retour)
	contenu.add_child(boutons)


func _rejouer() -> void:
	_kills = 0
	_wave = 1
	_allies = []
	_selection = []
	_log_lines = []
	_show_equipe()


# ------------------------------------------------------------------ récompenses

## Port de CombatRewards.towerEnd (PV restaurés — non modélisé ; le Java tour ne fait
## pas de syncBack, donc les PV ne sont pas répercutés dans le profil).
func _tower_end(kills: int) -> Array:
	var out: Array = _attribuer(kills)
	out.append_array(_attribuer_paliers_defis(kills))
	ProfileScript.classement_tour_enregistrer("defis", ProfileScript.get_nom(), kills)
	var record: bool = ProfileScript.enregistrer_record_tour_defis(kills)
	if record:
		out.insert(0, "NOUVEAU RECORD !")
	return out


## Port de TourInfinieRecompenses.attribuer.
func _attribuer(n: int) -> Array:
	var lots: Array = []
	if n <= 0:
		lots.append("Aucun monstre vaincu : aucune récompense.")
		return lots
	var or_gain: int = mini(1073741823, n * 2500 + n * n * 150)
	WalletScript.add_gold_gain(or_gain)
	lots.append("Or : +" + str(or_gain))
	var rubis: int = maxi(1, int(n / 5.0))
	ProfileScript.add_rubis(rubis)
	lots.append("Rubis : +" + str(rubis))
	var tier_max: int = mini(13, int(n / 10.0))
	var ressource: int = maxi(1, int(n / 4.0))
	var res_nom: String = ItemsCatalog.nom(RESSOURCES[tier_max])
	if WalletScript.inventaire_peut_ajouter(res_nom):
		WalletScript.add_item(res_nom, ressource)
		lots.append(res_nom + " x" + str(ressource))
	var pool: Array = ItemsCatalog.boutiques_ids("armes") + ItemsCatalog.boutiques_ids("armures") \
		+ ItemsCatalog.boutiques_ids("bijoux")
	var butins: int = mini(12, 1 + int(n / 8.0))
	var perdus: int = 0
	for i in range(butins):
		var tier: int = tier_max
		while tier > 0 and _rng.randf() < 0.5:
			tier -= 1
		if tier_max < 13 and _rng.randf() < 0.1:
			tier = tier_max + 1
		var tire: Dictionary = _tirer_equipement(pool, tier)
		if tire.is_empty():
			perdus += 1
			continue
		var nom: String = str(tire["nom"])
		if not WalletScript.inventaire_peut_ajouter(nom):
			perdus += 1
			continue
		WalletScript.add_item(nom, 1)
		var rarete: String = ItemsCatalog.rarete_nom(str(tire.get("rarete", "")))
		lots.append("Équipement : " + nom + (" [" + rarete + "]" if not rarete.is_empty() else ""))
	var nb_runes: int = int(n / 25.0)
	var runes_ids: Array = ItemsCatalog.runes_ids()
	for i in range(nb_runes):
		var id: String = str(runes_ids[_rng.randi_range(0, runes_ids.size() - 1)])
		var nom_r: String = ItemsCatalog.nom(id)
		if WalletScript.inventaire_peut_ajouter(nom_r):
			WalletScript.add_item(nom_r, 1)
			lots.append("Rune : " + nom_r)
		else:
			perdus += 1
	if perdus > 0:
		lots.append(str(perdus) + " récompense(s) perdue(s) : inventaire plein.")
	return lots


## Port de tirerEquipement : du palier vers 0, suffixe "_" + matériau ; le palier 9
## accepte aussi le suffixe "_enfers" des armes (epee_enfers, faux_enfers).
func _tirer_equipement(pool: Array, tier: int) -> Dictionary:
	for t in range(tier, -1, -1):
		var suffix: String = "_" + MATERIAUX[t]
		var candidats: Array = []
		for id: Variant in pool:
			var sid: String = str(id)
			if sid.ends_with(suffix) or (t == 9 and sid.ends_with("_enfers")):
				candidats.append(sid)
		if not candidats.is_empty():
			var id_tire: String = candidats[_rng.randi_range(0, candidats.size() - 1)]
			var entry: Dictionary = ItemsCatalog.get_by_id(id_tire)
			if entry.is_empty():
				return {}
			return {"id": id_tire, "nom": str(entry.get("nom", id_tire)), "rarete": str(entry.get("rarete", ""))}
	return {}


## Port de attribuerPaliersDefis : un coffre par tranche de 10 monstres (rubis cumulés
## 5·p, rune aléatoire aux paliers pairs). Le palier courant est persisté localement
## (le Java ne le persiste pas — adaptation documentée du hub).
func _attribuer_paliers_defis(n: int) -> Array:
	var lots: Array = []
	var paliers: int = int(n / float(MONSTRES_PAR_PALIER))
	if paliers <= 0:
		return lots
	var rubis_total: int = 0
	var runes_ids: Array = ItemsCatalog.runes_ids()
	for p in range(1, paliers + 1):
		rubis_total += 5 * p
		if p % 2 == 0:
			var id: String = str(runes_ids[_rng.randi_range(0, runes_ids.size() - 1)])
			var nom: String = ItemsCatalog.nom(id)
			if WalletScript.inventaire_peut_ajouter(nom):
				WalletScript.add_item(nom, 1)
				lots.append("Palier " + str(p) + " : " + nom)
			else:
				lots.append("Palier " + str(p) + " : rune perdue (inventaire plein).")
	ProfileScript.add_rubis(rubis_total)
	ProfileScript.set_palier_defis(paliers)
	lots.insert(0, "Paliers de défi atteints : " + str(paliers) + " (rubis : +" + str(rubis_total) + ")")
	return lots


# ------------------------------------------------------------------ helpers

func _portrait(chemin: String, taille: int, fond: Color) -> TextureRect:
	var tx := TextureRect.new()
	tx.custom_minimum_size = Vector2(taille, taille)
	tx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not chemin.is_empty() and ResourceLoader.exists(chemin):
		tx.texture = load(chemin)
	else:
		tx.texture = _texture_placeholder(fond)
	return tx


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


func _abrege(texte: String, maximum: int) -> String:
	var t: String = str(texte)
	if t.length() <= maximum:
		return t
	return t.left(maximum - 1) + "."
