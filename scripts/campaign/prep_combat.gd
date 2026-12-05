extends Panel
class_name PrepCombatUI

## Écran de préparation du combat — port de Vue/PreparationCombatScreen.java.
## Trois montages (comme le Java) :
##  - personnalisee(retour, titre, description, lanceur) : lanceur libre ;
##  - campagne(retour, etage, difficulte) : CombatModes.secteur + enregistrement
##    du résultat de campagne (système B) ;
##  - config(retour, cfg) : ConfigurationRencontre (Tour Centrale, donjons…) ;
##  - generique(retour, etage, difficulte) : sélecteur d'étage + difficulté +
##    combat rapide (chances 0.82→0.10 par difficulté, XP max(80, etage×45)).
## Escouade : 4 héros team.json (chef) + jusqu'à 3 compagnons + familier actif.
## Adaptations documentées : le combat est résolu par le moteur auto (le Java
## ouvre BattleScreen manuel) ; le familier se cycle par le slot (accompagnerAvec) ;
## les PV du héros chef ne sont pas modélisés (pas de PV de héros persistés) ;
## la collection se déroule dans une ScrollContainer (le Java anime un scroll
	## à la molette).

const ProfileScript := preload("res://scripts/profile.gd")
const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const CompagnonsData := preload("res://scripts/buildings/compagnons_data.gd")
const TourAllyBuilderScript := preload("res://scripts/buildings/tour_ally_builder.gd")
const CampagneFlow := preload("res://scripts/campaign/campaign_flow.gd")
const CampagneData := preload("res://scripts/campaign/campagne_data.gd")
const EndViewUIScript := preload("res://scripts/campaign/end_view.gd")

const LARGEUR := 1100.0
const HAUTEUR := 640.0
const MAX_COMPAGNONS := 3          # PreparationCombatScreen.maxCompagnons
const ETAGE_MAX := 100             # PreparationCombatScreen.ETAGE_MAX

const TEXTE := Color(0.84, 0.82, 0.89, 1.0)
const GRIS := Color(0.48, 0.51, 0.58, 1.0)
const VERT := Color(0.62, 0.95, 0.71, 1.0)
const BLEU := Color(0.24, 0.74, 0.97, 1.0)
const ROSE := Color(1.0, 0.61, 0.66, 1.0)
const ROUGE := Color(1.0, 0.45, 0.45, 1.0)
const OR := Color(1.0, 0.84, 0.38, 1.0)
const JAUNE := Color(0.96, 0.78, 0.42, 1.0)
const CADRE := Color(0.95, 0.66, 0.22, 1.0)
const ZONE_BG := Color(0.0, 0.0, 0.0, 0.3)
const ZONE_BORDER := Color(0.29, 0.29, 0.42, 1.0)
const FAM_ACTIF_BG := Color(0.12, 0.30, 0.17, 1.0)     # 1F4D2B

var _built: bool = false
var _mode := "generique"           # "perso" | "campagne" | "config" | "generique"
var _retour := Callable()
var _lanceur := Callable()
var _titre_perso := ""
var _description := ""
var _etage := 1
var _difficulte := "MOYEN"
var _cfg: Dictionary = {}
var _rapide := false
var _selection: Array = []
var _collection := "compagnons"    # bande affichée
var _resultat_rapide: Dictionary = {}
var _refs: Dictionary = {}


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


## Mode personnalisee(retour, titre, description, lanceur).
func setup_personnalisee(retour: Callable, titre: String, description: String, lanceur: Callable, onglets: Array = []) -> void:
	_mode = "perso"
	_retour = retour
	_titre_perso = str(titre)
	_description = str(description)
	_lanceur = lanceur
	_onglets = onglets
	_selection = []
	_resultat_rapide = {}


## Mode campagne (CombatModes.secteur + enregistrerResultatCampagne).
func setup_campagne(retour: Callable, etage: int, difficulte: String) -> void:
	_mode = "campagne"
	_retour = retour
	_etage = clampi(int(etage), 1, ETAGE_MAX)
	_difficulte = CampagneData.normaliser_difficulte(difficulte)
	_selection = []
	_resultat_rapide = {}


## Mode ConfigurationRencontre (Tour Centrale, donjons…).
func setup_config(retour: Callable, cfg: Dictionary) -> void:
	_mode = "config"
	_retour = retour
	_cfg = cfg
	_etage = clampi(int(cfg.get("etage_reference", 1)), 1, ETAGE_MAX)
	_difficulte = "MOYEN"
	_selection = []
	_resultat_rapide = {}


## Mode générique (sélecteur d'étage + difficulté + combat rapide).
func setup_generique(retour: Callable, etage: int, difficulte: String) -> void:
	_mode = "generique"
	_retour = retour
	_etage = clampi(int(etage), 1, ETAGE_MAX)
	_difficulte = CampagneData.normaliser_difficulte(difficulte)
	_selection = []
	_resultat_rapide = {}


func open() -> void:
	_ensure_built()
	visible = true
	_construire()


func close() -> void:
	visible = false


func esc() -> bool:
	_annuler()
	return true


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
	root.offset_left = 18.0
	root.offset_top = 14.0
	root.offset_right = -18.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root.add_child(header)
	header.add_child(_label("PRÉPARATION DU COMBAT", 24, OR, HORIZONTAL_ALIGNMENT_LEFT))
	var grow := Control.new()
	grow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(grow)

	_refs["contenu"] = Control.new()
	_refs["contenu"].set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_refs["contenu"])


# ------------------------------------------------------------------ construction


func _construire() -> void:
	var contenu: Control = _refs["contenu"]
	for child: Node in contenu.get_children():
		contenu.remove_child(child)
		child.queue_free()

	if _resultat_rapide.has("victory"):
		_construire_resultat_rapide(contenu)
		return

	var corps := HBoxContainer.new()
	corps.add_theme_constant_override("separation", 12)
	contenu.add_child(corps)

	# Colonne gauche : options + escouade + actions
	var gauche := VBoxContainer.new()
	gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gauche.add_theme_constant_override("separation", 10)
	corps.add_child(gauche)
	_construire_options(gauche)
	_construire_escouade(gauche)
	_construire_actions(gauche)

	# Colonne droite : objectifs + collection
	var droite := VBoxContainer.new()
	droite.custom_minimum_size = Vector2(340.0, 0)
	droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	droite.add_theme_constant_override("separation", 10)
	corps.add_child(droite)
	_construire_objectifs(droite)
	_construire_collection(droite)


func _construire_options(parent: Control) -> void:
	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	if _mode == "perso":
		box.add_child(_label(_titre_perso, 18, BLEU, HORIZONTAL_ALIGNMENT_CENTER))
		if not _description.is_empty():
			var d := _label(_description, 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER)
			d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			box.add_child(d)
	elif _mode == "campagne":
		box.add_child(_label("Campagne — Étage " + str(_etage) + " • Difficulté : " \
			+ CampagneData.libelle_difficulte(_difficulte), 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	elif _mode == "config":
		box.add_child(_label(str(_cfg.get("titre", "Rencontre")) + " — Étage " \
			+ str(int(_cfg.get("etage_reference", 1))), 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		var rang := HBoxContainer.new()
		rang.alignment = BoxContainer.ALIGNMENT_CENTER
		rang.add_theme_constant_override("separation", 10)
		var moins: Button = _button("−", Vector2(40, 36), false)
		moins.pressed.connect(_changer_etage.bind(-1))
		rang.add_child(moins)
		rang.add_child(_label("Étage " + str(_etage), 18, OR, HORIZONTAL_ALIGNMENT_CENTER))
		var plus: Button = _button("+", Vector2(40, 36), false)
		plus.pressed.connect(_changer_etage.bind(1))
		rang.add_child(plus)
		box.add_child(rang)
		var diff := _button("Difficulté : " + CampagneData.libelle_difficulte(_difficulte), Vector2(0, 36), false)
		diff.pressed.connect(_cycler_difficulte)
		box.add_child(diff)
		var rapide := _button("Combat rapide : " + ("oui" if _rapide else "non"), Vector2(0, 36), false)
		rapide.pressed.connect(_basculer_rapide)
		box.add_child(rapide)
	parent.add_child(cadre)


func _construire_escouade(parent: Control) -> void:
	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	box.add_child(_label("Escouade (" + str(_selection.size()) + "/" + str(MAX_COMPAGNONS) \
		+ ") — cliquez un compagnon pour le retirer, le familier pour le changer", 13, OR, HORIZONTAL_ALIGNMENT_CENTER))
	var slots := HBoxContainer.new()
	slots.alignment = BoxContainer.ALIGNMENT_CENTER
	slots.add_theme_constant_override("separation", 10)
	box.add_child(slots)

	# Héros chef (team.json) : le Java montre le héros joueur ; les PV de héros
	# ne sont pas persistés dans le hub — le niveau seul est affiché.
	var hero_slot := _slot(110)
	var hb := _slot_box(hero_slot)
	hb.add_child(_portrait("", 42, GRIS))
	hb.add_child(_label("Aventurier (Chef)", 12, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	hb.add_child(_label("Niv. " + str(ProfileScript.get_niveau_heros()), 12, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	slots.add_child(hero_slot)

	for i in range(MAX_COMPAGNONS):
		var slot := _slot(110)
		var sb := _slot_box(slot)
		if i < _selection.size():
			var c: Dictionary = _selection[i]
			var sigle: String = str(c.get("rarete", "C"))
			sb.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 42, GRIS))
			sb.add_child(_label(_abrege(str(c.get("nom", "?")), 16), 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
			sb.add_child(_label("Nv." + str(int(c.get("niveau", 1))) + " • " + sigle, 11,
				ItemsCatalog.rarete_couleur(sigle), HORIZONTAL_ALIGNMENT_CENTER))
			sb.add_child(_label("PV " + str(int(c.get("hp", int(c.get("pv", 0))))) + "/" \
				+ str(int(c.get("pv", 0))), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
			slot.pressed.connect(_retirer_compagnon.bind(i))
		else:
			sb.add_child(_label("Compagnon", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
			sb.add_child(_label("Emplacement " + str(i + 1), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		slots.add_child(slot)

	# Familier actif (clic = cycle suivant via accompagnerAvec)
	var fam_slot := _slot(110)
	var fb := _slot_box(fam_slot)
	var fam: Dictionary = CampagneFlow.familier_actif()
	if fam.is_empty():
		fb.add_child(_label("Familier", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		fb.add_child(_label("aucun (optionnel)", 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		fb.add_child(_portrait(str(fam.get("sprite", "")), 42, GRIS))
		fb.add_child(_label(_abrege(str(fam.get("nom", "?")), 16), 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		fb.add_child(_label("ATQ +" + str(int(fam.get("bonus_degats", 0))) + " DEF +" \
			+ str(int(fam.get("bonus_def", 0))), 11, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	fam_slot.pressed.connect(_cycler_familier)
	slots.add_child(fam_slot)

	# Résonance / formation (comme la Tour des Défis)
	var resonance: float = TourAllyBuilderScript.resonance(_selection)
	var crit_res: int = TourAllyBuilderScript.crit_resonance(_selection)
	if resonance > 0.0:
		box.add_child(_label("Résonance : +" + str(int(resonance * 100)) \
			+ " % PV et ATK (2+ compagnons d'un même élément primaire)", 12, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	if crit_res > 0:
		box.add_child(_label("Critique +" + str(crit_res) + " % (jokers Lumière/Ténèbres)", 12, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	var form: Dictionary = TourAllyBuilderScript.formation_bonus(ProfileScript.get_formation())
	box.add_child(_label("Formation : " + _formation_libelle() + " (ATK " + _signe(int(form.get("atk", 0))) \
		+ " / DEF " + _signe(int(form.get("def", 0))) + " / VIT " + _signe(int(form.get("spd", 0))) \
		+ " / CRIT " + _signe(int(form.get("crit", 0))) + ")", 12, JAUNE, HORIZONTAL_ALIGNMENT_CENTER))
	parent.add_child(cadre)


func _construire_actions(parent: Control) -> void:
	var rang := HBoxContainer.new()
	rang.alignment = BoxContainer.ALIGNMENT_CENTER
	rang.add_theme_constant_override("separation", 20)
	var annuler: Button = _button("Annuler", Vector2(180, 44), false)
	annuler.pressed.connect(_annuler)
	rang.add_child(annuler)
	var libelle := "Lancer"
	var lancer: Button = _button(libelle, Vector2(280, 44), true)
	lancer.pressed.connect(_lancer)
	rang.add_child(lancer)
	parent.add_child(rang)


func _construire_objectifs(parent: Control) -> void:
	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	if _mode == "perso":
		box.add_child(_label("Défi", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
		var d := _label(_description, 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(d)
	else:
		box.add_child(_label("Objectifs d'étoiles", 16, OR, HORIZONTAL_ALIGNMENT_CENTER))
		if _mode != "config" and _etage >= 1 and _etage <= ETAGE_MAX:
			for o: String in CampagneData.objectifs_campagne():
				box.add_child(_label("* " + str(o), 13, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			box.add_child(_label("Aucun objectif pour ce combat.", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	parent.add_child(cadre)


func _construire_collection(parent: Control) -> void:
	var cadre := _panel(ZONE_BG, ZONE_BORDER)
	var box: VBoxContainer = _panel_box(cadre)
	var toggle := HBoxContainer.new()
	toggle.alignment = BoxContainer.ALIGNMENT_CENTER
	toggle.add_theme_constant_override("separation", 10)
	var bc: Button = _button("^ Compagnon", Vector2(150, 34), _collection == "compagnons")
	bc.pressed.connect(_afficher_collection.bind("compagnons"))
	toggle.add_child(bc)
	var bf: Button = _button("^ Familier", Vector2(150, 34), _collection == "familiers")
	bf.pressed.connect(_afficher_collection.bind("familiers"))
	toggle.add_child(bf)
	box.add_child(toggle)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grille := HFlowContainer.new()
	grille.alignment = FlowContainer.ALIGNMENT_CENTER
	grille.add_theme_constant_override("h_separation", 8)
	grille.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grille)
	box.add_child(scroll)

	if _collection == "compagnons":
		var reserve := _reserve()
		if reserve.is_empty():
			grille.add_child(_label("Aucun compagnon disponible.", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			for c: Dictionary in reserve:
				grille.add_child(_carte_compagnon(c))
	else:
		var familiers := _familiers_tries()
		if familiers.is_empty():
			grille.add_child(_label("Aucun familier invoqué (Autel d'Invocation).", 13, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
		else:
			for f: Dictionary in familiers:
				grille.add_child(_carte_familier(f))
	parent.add_child(cadre)


func _construire_resultat_rapide(contenu: Control) -> void:
	var victory: bool = bool(_resultat_rapide.get("victory", false))
	var xp: int = int(_resultat_rapide.get("xp", 0))
	contenu.add_child(_label("Combat rapide : " + ("victoire" if victory else "défaite"), 26,
		(VERT if victory else ROUGE), HORIZONTAL_ALIGNMENT_CENTER))
	var msg := ""
	if victory:
		msg = "Victoire ! Chaque compagnon engagé gagne " + str(xp) + " XP."
	else:
		msg = "Défaite... Votre escouade a été repoussée."
	contenu.add_child(_label(msg, 15, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	var rang := HBoxContainer.new()
	rang.alignment = BoxContainer.ALIGNMENT_CENTER
	var continuer: Button = _button("Continuer", Vector2(200, 44), true)
	continuer.pressed.connect(_continuer_rapide)
	rang.add_child(continuer)
	contenu.add_child(rang)


# ------------------------------------------------------------------ actions


func _lancer() -> void:
	match _mode:
		"perso":
			if _lanceur.is_valid():
				_lanceur.call(_selection.duplicate())
			close()
		"campagne":
			_lancer_secteur(_etage, _difficulte, {})
		"config":
			_lancer_secteur(int(_cfg.get("etage_reference", 1)), "MOYEN", _cfg)
		_:
			if _rapide:
				_lancer_rapide()
			else:
				_lancer_secteur(_etage, _difficulte, {})


## CombatModes.secteur auto + enregistrement du résultat (port du onEnd).
func _lancer_secteur(etage: int, difficulte: String, cfg: Dictionary) -> void:
	var seed := Time.get_ticks_msec()
	var ctx_combat := CampagneFlow.nouveau_combat_secteur(int(etage), difficulte, _selection, seed, cfg)
	var resolution := CampagneFlow.resoudre_secteur(ctx_combat)
	var victory: bool = bool(resolution.get("victory", false))
	var etoiles := int(resolution.get("stars", {}).get("etoiles", 0))
	var summary: Dictionary = resolution.get("summary", {})
	var resultat: Dictionary = resolution.get("resultat", {})
	var lignes: Array = []
	for m: Dictionary in resultat.get("members", []):
		var hp: int = int(m.get("hp", 0))
		var mx: int = int(m.get("max_hp", 0))
		if hp > 0:
			lignes.append(str(m.get("name", "?")) + " : " + str(hp) + "/" + str(mx))
		else:
			lignes.append(str(m.get("name", "?")) + " : K.O.")
	if victory:
		lignes.append("Étoiles : " + str(etoiles) + " / 3")
		for l: Variant in summary.get("lines", []):
			lignes.append(str(l))
	var heading := ("VICTOIRE" if victory else "DÉFAITE")
	var ev := EndViewUIScript.new()
	ev.setup_generic(heading, lignes, (etoiles if victory else -1), "Retour",
		Callable(self, "_fermer_et_retour").bind(ev),
		"Rejouer",
		Callable(self, "_lancer_secteur").bind(etage, difficulte, cfg))
	close()
	_endview_open(ev)


func _fermer_et_retour(ev: Panel) -> void:
	ev.close()
	if _retour.is_valid():
		_retour.call()


func _endview_open(ev: Panel) -> void:
	ev.open()
	# Le panneau flotte au-dessus du dispatcher des bâtiments.
	var BuildingsScript := preload("res://scripts/buildings.gd")
	BuildingsScript.open_overlay(ev)


## PreparationCombatScreen.lancerRapide : chance par difficulté, XP des compagnons.
func _lancer_rapide() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var victory: bool = rng.randf() < _chance_victoire(_difficulte)
	var xp := 0
	if victory:
		xp = maxi(80, _etage * 45)
		for c: Dictionary in _selection:
			ProfileScript.compagnon_gagner_xp(str(c.get("nom", "")), xp)
	_resultat_rapide = {"victory": victory, "xp": xp}
	_construire()


func _continuer_rapide() -> void:
	_resultat_rapide = {}
	_selection = []
	_construire()


func _annuler() -> void:
	close()
	if _retour.is_valid():
		_retour.call()


func _changer_etage(delta: int) -> void:
	_etage = clampi(_etage + delta, 1, ETAGE_MAX)
	_construire()


func _cycler_difficulte() -> void:
	var toutes: Array = CampagneData.DIFFICULTES
	var idx := 0
	for i in range(toutes.size()):
		if str(toutes[i].get("nom", "")) == _difficulte:
			idx = i
	idx = posmod(idx + 1, toutes.size())
	_difficulte = str(toutes[idx].get("nom", "MOYEN"))
	_construire()


func _basculer_rapide() -> void:
	_rapide = not _rapide
	_construire()


func _afficher_collection(bande: String) -> void:
	_collection = bande
	_construire()


func _ajouter_compagnon(c: Dictionary) -> void:
	if _selection.size() >= MAX_COMPAGNONS:
		return
	_selection.append(c)
	_construire()


func _retirer_compagnon(index: int) -> void:
	if index >= 0 and index < _selection.size():
		_selection.remove_at(index)
	_construire()


func _cycler_familier() -> void:
	var tous: Array = ProfileScript.get_familiers()
	if tous.is_empty():
		return
	var actif: Dictionary = CampagneFlow.familier_actif()
	var idx := -1
	if not actif.is_empty():
		for i in range(tous.size()):
			var f: Dictionary = tous[i]
			if str(f.get("id", "")) == str(actif.get("id", "")) or str(f.get("nom", "")) == str(actif.get("nom", "")):
				idx = i
	var suivant := posmod(idx + 1, tous.size())
	var cible: Dictionary = tous[suivant]
	ProfileScript.accompagner_avec(str(cible.get("id", cible.get("nom", ""))))
	_construire()


func _chance_victoire(difficulte: String) -> float:
	match str(difficulte).to_upper():
		"FACILE": return 0.82
		"MOYEN": return 0.68
		"DIFFICILE": return 0.46
		"DEMONIAQUE": return 0.32
		"CRUEL": return 0.20
		"INFERNAL": return 0.10
		_: return 0.68


# ------------------------------------------------------------------ cartes


func _reserve() -> Array:
	var sel_noms: Array = []
	for c: Dictionary in _selection:
		sel_noms.append(str(c.get("nom", "")))
	var out: Array = []
	for c: Dictionary in CampagneFlow.compagnons_disponibles():
		if not sel_noms.has(str(c.get("nom", ""))):
			out.append(c)
	out.sort_custom(_cmp_rarete_desc)
	return out


func _familiers_tries() -> Array:
	var out: Array = ProfileScript.get_familiers().duplicate()
	out.sort_custom(_cmp_rarete_desc)
	return out


static func _cmp_rarete_desc(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	var ra: int = CompagnonsData.SIGLES.find(str(va.get("rarete", "C")))
	var rb: int = CompagnonsData.SIGLES.find(str(vb.get("rarete", "C")))
	if ra != rb:
		return ra > rb
	return int(va.get("atk", va.get("bonus_degats", 0))) > int(vb.get("atk", vb.get("bonus_degats", 0)))


func _carte_compagnon(c: Dictionary) -> Button:
	var sigle: String = str(c.get("rarete", "C"))
	var carte := Button.new()
	carte.focus_mode = Control.FOCUS_NONE
	carte.custom_minimum_size = Vector2(130, 140)
	carte.add_theme_stylebox_override("normal", _boite(Color(0.09, 0.11, 0.22, 1.0), ZONE_BORDER))
	carte.add_theme_stylebox_override("hover", _boite(Color(0.12, 0.14, 0.26, 1.0), CADRE))
	carte.add_theme_stylebox_override("pressed", _boite(Color(0.16, 0.14, 0.08, 1.0), OR))
	carte.add_theme_stylebox_override("focus", _boite(Color(0.09, 0.11, 0.22, 1.0), ZONE_BORDER))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	carte.add_child(box)
	box.add_child(_portrait(CompagnonsData.sprite_path(str(c.get("sprite", ""))), 50, GRIS))
	box.add_child(_label(_abrege(str(c.get("nom", "?")), 18), 14, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("Nv." + str(int(c.get("niveau", 1))) + " • " + sigle, 11,
		ItemsCatalog.rarete_couleur(sigle), HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("PV " + str(int(c.get("hp", int(c.get("pv", 0))))) + "/" \
		+ str(int(c.get("pv", 0))), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("ATK " + str(int(c.get("atk", 0))) + " DEF " + str(int(c.get("def", 0))) \
		+ " VIT " + str(int(c.get("vit", 0))), 10, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label(str(c.get("element", "")), 11, BLEU, HORIZONTAL_ALIGNMENT_CENTER))
	carte.pressed.connect(_ajouter_compagnon.bind(c))
	return carte


func _carte_familier(f: Dictionary) -> Button:
	var fam_actif: Dictionary = CampagneFlow.familier_actif()
	var actif := not fam_actif.is_empty() and str(f.get("id", "")) == str(fam_actif.get("id", ""))
	var carte := Button.new()
	carte.focus_mode = Control.FOCUS_NONE
	carte.custom_minimum_size = Vector2(130, 140)
	var fond: Color = (FAM_ACTIF_BG if actif else Color(0.09, 0.11, 0.22, 1.0))
	var bord: Color = (VERT if actif else ZONE_BORDER)
	carte.add_theme_stylebox_override("normal", _boite(fond, bord))
	carte.add_theme_stylebox_override("hover", _boite(fond.lightened(0.08), bord))
	carte.add_theme_stylebox_override("pressed", _boite(fond.darkened(0.10), bord))
	carte.add_theme_stylebox_override("focus", _boite(fond, bord))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	carte.add_child(box)
	box.add_child(_portrait(str(f.get("sprite", "")), 50, GRIS))
	box.add_child(_label(_abrege(str(f.get("nom", "?")), 18), 14, TEXTE, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("Nv." + str(int(f.get("niveau", 1))), 11, GRIS, HORIZONTAL_ALIGNMENT_CENTER))
	box.add_child(_label("ATQ +" + str(int(f.get("bonus_degats", 0))) + " DEF +" \
		+ str(int(f.get("bonus_def", 0))), 11, VERT, HORIZONTAL_ALIGNMENT_CENTER))
	carte.pressed.connect(_accompagner.bind(f))
	return carte


func _accompagner(f: Dictionary) -> void:
	ProfileScript.accompagner_avec(str(f.get("id", f.get("nom", ""))))
	_construire()


# ------------------------------------------------------------------ helpers


func _slot(taille: float) -> Button:
	var slot := Button.new()
	slot.focus_mode = Control.FOCUS_NONE
	slot.custom_minimum_size = Vector2(taille, taille)
	slot.add_theme_stylebox_override("normal", _boite(Color(0.05, 0.06, 0.10, 1.0), ZONE_BORDER))
	slot.add_theme_stylebox_override("hover", _boite(Color(0.08, 0.09, 0.16, 1.0), CADRE))
	slot.add_theme_stylebox_override("pressed", _boite(Color(0.05, 0.06, 0.10, 1.0), ZONE_BORDER))
	slot.add_theme_stylebox_override("focus", _boite(Color(0.05, 0.06, 0.10, 1.0), ZONE_BORDER))
	return slot


func _slot_box(slot: Button) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	slot.add_child(box)
	return box


func _formation_libelle() -> String:
	var active: String = ProfileScript.get_formation()
	const FORMATIONS := [
		{"key": "EQUILIBREE", "libelle": "Équilibrée"},
		{"key": "LIGNE_AVANT_RENFORCEE", "libelle": "Ligne Avant Renforcée"},
		{"key": "PINCE_MAGIQUE", "libelle": "Pincer Magique"},
		{"key": "ASSAUT_ECLAIR", "libelle": "Assaut Éclair"},
	]
	for f: Dictionary in FORMATIONS:
		if str(f["key"]) == active:
			return str(f["libelle"])
	return "Équilibrée"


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
	btn.add_theme_font_size_override("font_size", 15)
	return btn


func _panel(bg_color: Color, border: Color) -> PanelContainer:
	var cadre := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 12.0
	cadre.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	cadre.add_child(box)
	cadre.set_meta("box", box)
	return cadre


func _panel_box(cadre: PanelContainer) -> VBoxContainer:
	return cadre.get_meta("box") as VBoxContainer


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


func _abrege(texte: String, maximum: int) -> String:
	var t: String = str(texte)
	if t.length() <= maximum:
		return t
	return t.left(maximum - 1) + "."


func _signe(v: int) -> String:
	return ("+" + str(v)) if v > 0 else str(v)
