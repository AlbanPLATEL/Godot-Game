extends Panel
class_name StatueUI

## Sanctuaire des Divinités (map 2) — port de StatueDivineScreen.java.
## 8 panthéons, 60 divinités avec portrait, domaine et pouvoir de bénédiction.

const PORTRAIT_DIR := "res://assets/resources/Divinité/"

const OR_DIVIN := Color(0.973, 0.906, 0.627, 1.0)      # F8E7A0
const BORDURE := Color(0.788, 0.643, 0.298, 1.0)       # C9A44C
const TEXTE := Color(0.909, 0.882, 0.957, 1.0)         # E8E1F4
const CARTE_BG := Color(0.090, 0.078, 0.169, 1.0)      # 17142B
const CARTE_BORDURE := Color(0.475, 0.396, 0.659, 1.0) # 7965A8
const DOMAINE := Color(0.663, 0.847, 1.0, 1.0)         # A9D8FF

const PANTHEONS: Array = [
	{
		"nom": "Nordique",
		"divinites": [
			{"nom": "Odin", "domaine": "Sagesse et clairvoyance", "pouvoir": "L'Œil du Sage révèle les faiblesses adverses et aiguise la perception.", "image": "odin"},
			{"nom": "Thor", "domaine": "Tonnerre et protection", "pouvoir": "Le Marteau du Tonnerre renforce les coups et protège contre les assauts électriques.", "image": "thor"},
			{"nom": "Freyja", "domaine": "Magie et destinée", "pouvoir": "Le Voile de Freyja accroît la maîtrise des arcanes et la chance.", "image": "freyja"},
			{"nom": "Loki", "domaine": "Ruse et métamorphose", "pouvoir": "La Ruse changeante facilite l'esquive et déroute les ennemis.", "image": "loki"},
		],
	},
	{
		"nom": "Chinois",
		"divinites": [
			{"nom": "Empereur de Jade", "domaine": "Harmonie céleste", "pouvoir": "Le Mandat céleste favorise l'équilibre entre attaque, défense et esprit.", "image": "chinois_jade_emperor"},
			{"nom": "Reine-mère de l'Ouest", "domaine": "Immortalité et longévité", "pouvoir": "Les Pêches célestes prolongent la vitalité et renforcent la résistance.", "image": "chinois_queen_mother_of_the_west"},
			{"nom": "Guanyin", "domaine": "Compassion et guérison", "pouvoir": "La Grâce compatissante soutient la récupération de vie et protège les alliés.", "image": "chinois_guanyin"},
			{"nom": "Fuxi", "domaine": "Civilisation et stratégie", "pouvoir": "Les Trigrammes de Fuxi améliorent l'analyse des dangers et la maîtrise tactique.", "image": "chinois_fu_xi"},
			{"nom": "Nüwa", "domaine": "Création et restauration", "pouvoir": "Les Pierres de Nüwa renforcent les soins et la vitalité.", "image": "chinois_nu_wa"},
			{"nom": "Shennong", "domaine": "Agriculture et médecine", "pouvoir": "Le Trépied de Shennong augmente l'efficacité des potions et des soins.", "image": "chinois_shennong"},
			{"nom": "Caishen", "domaine": "Richesse et prospérité", "pouvoir": "La Fortune de Caishen accroît les récompenses et la chance.", "image": "chinois_caishen"},
			{"nom": "Zhong Kui", "domaine": "Protection et exorcisme", "pouvoir": "L'Épée de Zhong Kui repousse les créatures corrompues et les malédictions.", "image": "chinois_zhong_kui"},
			{"nom": "Longmu", "domaine": "Maternité et dragons", "pouvoir": "La Protection de Longmu fortifie les alliés et les créatures invoquées.", "image": "chinois_longmu"},
			{"nom": "Yue Lao", "domaine": "Amour et liens du destin", "pouvoir": "Le Fil rouge de Yue Lao améliore la coopération et la fidélité des alliés.", "image": "chinois_yue_lao"},
			{"nom": "Tuanwu", "domaine": "Défense et ordre rituel", "pouvoir": "Le Sceau de Tuanwu consolide l'armure et la résistance aux effets néfastes.", "image": "chinois_tuanwu"},
			{"nom": "Sun Wukong", "domaine": "Agilité et rébellion", "pouvoir": "Le Bâton du Roi Singe augmente la dextérité et la mobilité.", "image": "sun_wukong"},
		],
	},
	{
		"nom": "Grec",
		"divinites": [
			{"nom": "Zeus", "domaine": "Foudre et souveraineté", "pouvoir": "L'Égide de l'Orage amplifie les pouvoirs électriques et l'autorité au combat.", "image": "grec_zeus"},
			{"nom": "Héra", "domaine": "Mariage et royauté", "pouvoir": "Le Diadème d'Héra renforce la volonté et la protection contre les altérations.", "image": "grec_hera"},
			{"nom": "Poséidon", "domaine": "Mers et séismes", "pouvoir": "Le Trident des profondeurs augmente la puissance et la résistance aux éléments.", "image": "grec_poseidon"},
			{"nom": "Déméter", "domaine": "Moissons et abondance", "pouvoir": "La Moisson de Déméter restaure progressivement la santé et les ressources.", "image": "grec_demeter"},
			{"nom": "Athéna", "domaine": "Stratégie et connaissance", "pouvoir": "La Sagesse guerrière améliore l'intelligence et la défense tactique.", "image": "grec_athena"},
			{"nom": "Apollon", "domaine": "Lumière et arts", "pouvoir": "La Lyre solaire accroît la précision et dissipe les ténèbres.", "image": "grec_apollo"},
			{"nom": "Artémis", "domaine": "Chasse et précision", "pouvoir": "La Flèche lunaire augmente la perception et la précision des attaques.", "image": "grec_artemis"},
			{"nom": "Arès", "domaine": "Guerre et courage", "pouvoir": "La Fureur d'Arès augmente les dégâts infligés au cœur de la mêlée.", "image": "grec_ares"},
			{"nom": "Héphaïstos", "domaine": "Forge et feu", "pouvoir": "La Forge d'Héphaïstos renforce les armes et l'efficacité de l'équipement.", "image": "grec_hephaistos"},
			{"nom": "Aphrodite", "domaine": "Amour et beauté", "pouvoir": "Le Charme d'Aphrodite améliore l'esquive et l'influence sur les créatures.", "image": "grec_aphrodite"},
			{"nom": "Hermès", "domaine": "Voyage et commerce", "pouvoir": "Les Sandales d'Hermès accélèrent les déplacements et les actions.", "image": "grec_hermes"},
			{"nom": "Hadès", "domaine": "Ombre et persévérance", "pouvoir": "La Couronne des profondeurs renforce la résistance et les arts obscurs.", "image": "hades"},
		],
	},
	{
		"nom": "Égyptien",
		"divinites": [
			{"nom": "Rê", "domaine": "Soleil et renouveau", "pouvoir": "La Lumière de Rê accélère la régénération et repousse les ténèbres.", "image": "egyptien_re"},
			{"nom": "Osiris", "domaine": "Au-delà et renaissance", "pouvoir": "Le Sceptre d'Osiris favorise la survie et la récupération après un combat.", "image": "egyptien_osiris"},
			{"nom": "Isis", "domaine": "Magie et protection", "pouvoir": "Le Voile d'Isis renforce les soins et les barrières protectrices.", "image": "egyptien_isis"},
			{"nom": "Horus", "domaine": "Ciel et royauté", "pouvoir": "L'Œil d'Horus améliore la portée, la précision et la vigilance.", "image": "egyptien_horus"},
			{"nom": "Seth", "domaine": "Tempête et chaos", "pouvoir": "La Tempête de Seth augmente les dégâts élémentaires et perturbe les ennemis.", "image": "egyptien_seth"},
			{"nom": "Anubis", "domaine": "Passage et jugement", "pouvoir": "La Balance d'Anubis accroît la résistance face aux ennemis vaincus.", "image": "egyptien_anubis"},
			{"nom": "Thot", "domaine": "Savoir et écriture", "pouvoir": "Le Livre de Thot augmente la maîtrise des compétences et la régénération de mana.", "image": "egyptien_thot"},
			{"nom": "Hathor", "domaine": "Joie et musique", "pouvoir": "La Sistra d'Hathor soutient le moral et la récupération des alliés.", "image": "egyptien_hathor"},
			{"nom": "Maat", "domaine": "Vérité et équilibre", "pouvoir": "La Plume de Maat équilibre les défenses et réduit les effets négatifs.", "image": "egyptien_maat"},
			{"nom": "Bastet", "domaine": "Vigilance et grâce", "pouvoir": "Les Griffes de Bastet améliorent les réflexes et l'esquive.", "image": "egyptien_bastet"},
			{"nom": "Sobek", "domaine": "Nil et puissance", "pouvoir": "La Force de Sobek augmente la robustesse et la puissance des attaques.", "image": "egyptien_sobek"},
		],
	},
	{
		"nom": "Romain",
		"divinites": [
			{"nom": "Jupiter", "domaine": "Ciel et souveraineté", "pouvoir": "La Foudre de Jupiter amplifie les pouvoirs électriques et l'autorité au combat.", "image": "romain_jupiter"},
			{"nom": "Junon", "domaine": "Mariage et protection", "pouvoir": "Le Paon de Junon protège les alliés et renforce la volonté.", "image": "romain_juno"},
			{"nom": "Neptune", "domaine": "Mers et chevaux", "pouvoir": "Le Trident de Neptune augmente la puissance et la résistance aux éléments.", "image": "romain_neptune"},
			{"nom": "Cérès", "domaine": "Moissons et fécondité", "pouvoir": "La Moisson de Cérès améliore la régénération et l'abondance des ressources.", "image": "romain_ceres"},
			{"nom": "Minerve", "domaine": "Sagesse et stratégie", "pouvoir": "L'Égide de Minerve augmente l'intelligence et la défense tactique.", "image": "romain_minerva"},
			{"nom": "Apollon", "domaine": "Soleil et arts", "pouvoir": "La Lyre d'Apollon accroît la précision et dissipe les ténèbres.", "image": "romain_apollo"},
			{"nom": "Diane", "domaine": "Chasse et lune", "pouvoir": "L'Arc de Diane augmente la perception et la précision des attaques.", "image": "romain_diana"},
			{"nom": "Mars", "domaine": "Guerre et discipline", "pouvoir": "Le Courage de Mars augmente les dégâts et la résistance au combat.", "image": "romain_mars"},
			{"nom": "Vulcain", "domaine": "Forge et volcan", "pouvoir": "La Forge de Vulcain renforce les armes et l'efficacité de l'équipement.", "image": "romain_vulcan"},
			{"nom": "Vénus", "domaine": "Amour et beauté", "pouvoir": "La Grâce de Vénus améliore l'esquive et le soutien des alliés.", "image": "romain_venus"},
			{"nom": "Mercure", "domaine": "Commerce et voyageurs", "pouvoir": "Les Ailes de Mercure accélèrent les déplacements et les actions.", "image": "romain_mercury"},
		],
	},
	{
		"nom": "Indien",
		"divinites": [
			{"nom": "Brahma", "domaine": "Création et connaissance", "pouvoir": "Le Souffle créateur augmente la maîtrise des compétences et la polyvalence.", "image": "indien_brahma"},
			{"nom": "Vishnu", "domaine": "Préservation et équilibre", "pouvoir": "La Protection de Vishnu renforce la vitalité et les défenses.", "image": "indien_vishnu"},
			{"nom": "Shiva", "domaine": "Transformation et destruction", "pouvoir": "La Danse de Shiva augmente la puissance et dissipe les protections adverses.", "image": "indien_shiva"},
			{"nom": "Parvati", "domaine": "Fertilité et maternité", "pouvoir": "La Grâce de Parvati améliore les soins et la résistance des alliés.", "image": "indien_parvati"},
			{"nom": "Lakshmi", "domaine": "Richesse et fortune", "pouvoir": "La Fortune de Lakshmi accroît les récompenses et la chance.", "image": "indien_lakshmi"},
			{"nom": "Sarasvati", "domaine": "Savoir et musique", "pouvoir": "La Veena de Sarasvati augmente l'intelligence et la régénération de mana.", "image": "indien_sarasvati"},
			{"nom": "Indra", "domaine": "Orage et guerre", "pouvoir": "Le Vajra d'Indra amplifie les dégâts électriques et la puissance offensive.", "image": "indien_indra"},
			{"nom": "Agni", "domaine": "Feu et sacrifice", "pouvoir": "La Flamme d'Agni renforce les attaques de feu et la régénération.", "image": "indien_agni"},
			{"nom": "Surya", "domaine": "Soleil et lumière", "pouvoir": "Le Char solaire améliore la précision et repousse les ténèbres.", "image": "indien_surya"},
			{"nom": "Kali", "domaine": "Temps et libération", "pouvoir": "La Fureur de Kali augmente les dégâts contre les ennemis affaiblis.", "image": "indien_kali"},
			{"nom": "Hanuman", "domaine": "Force et dévouement", "pouvoir": "La Force de Hanuman augmente la puissance physique et la mobilité.", "image": "indien_hanuman"},
		],
	},
	{
		"nom": "Traditions autochtones",
		"divinites": [
			{"nom": "Grand Esprit", "domaine": "Création et harmonie", "pouvoir": "L'Harmonie du Grand Esprit équilibre toutes les caractéristiques.", "image": "traditions_autochtones_great_spirit"},
			{"nom": "Terre-Mère", "domaine": "Nature et protection", "pouvoir": "La Terre-Mère renforce la vitalité et la résistance aux éléments.", "image": "traditions_autochtones_mother_earth"},
			{"nom": "Oiseau-Tonnerre", "domaine": "Orage et puissance", "pouvoir": "Le Tonnerre de l'Oiseau-Tonnerre augmente les dégâts électriques.", "image": "traditions_autochtones_thunderbird"},
			{"nom": "Esprit du Loup", "domaine": "Meute et instinct", "pouvoir": "L'Instinct du Loup améliore la perception et les attaques coordonnées.", "image": "traditions_autochtones_wolf_spirit"},
			{"nom": "Esprit du Corbeau", "domaine": "Ruse et transformation", "pouvoir": "La Ruse du Corbeau facilite l'esquive et la découverte des secrets.", "image": "traditions_autochtones_raven_spirit"},
			{"nom": "Esprit de l'Ours", "domaine": "Force et endurance", "pouvoir": "La Force de l'Ours augmente les points de vie et la robustesse.", "image": "traditions_autochtones_bear_spirit"},
			{"nom": "Esprit du Vent", "domaine": "Liberté et mouvement", "pouvoir": "Le Souffle du Vent accélère les déplacements et les actions.", "image": "traditions_autochtones_wind_spirit"},
			{"nom": "Esprit de l'Eau", "domaine": "Adaptation et guérison", "pouvoir": "Le Courant de l'Eau améliore les soins et la résistance magique.", "image": "traditions_autochtones_water_spirit"},
			{"nom": "Esprit du Soleil", "domaine": "Lumière et chaleur", "pouvoir": "La Chaleur du Soleil soutient la régénération et repousse les ténèbres.", "image": "traditions_autochtones_sun_spirit"},
			{"nom": "Esprit des Ancêtres", "domaine": "Mémoire et transmission", "pouvoir": "La Mémoire des Ancêtres augmente l'expérience et la maîtrise des compétences.", "image": "traditions_autochtones_ancestor_spirit"},
			{"nom": "Le Rêveur", "domaine": "Rêves et vision", "pouvoir": "La Vision du Rêveur révèle les dangers et améliore la chance.", "image": "traditions_autochtones_the_dreamer"},
		],
	},
	{
		"nom": "Mésopotamien",
		"divinites": [
			{"nom": "Anu", "domaine": "Ciel et autorité", "pouvoir": "La Voûte d'Anu renforce la volonté et la résistance magique.", "image": "mesopotamien_anu"},
			{"nom": "Enlil", "domaine": "Vent et tempête", "pouvoir": "Le Souffle d'Enlil augmente la mobilité et les dégâts élémentaires.", "image": "mesopotamien_enlil"},
			{"nom": "Enki (Ea)", "domaine": "Eau et sagesse", "pouvoir": "La Sagesse d'Enki améliore les soins et la régénération de mana.", "image": "mesopotamien_enki"},
			{"nom": "Inanna (Ishtar)", "domaine": "Amour et guerre", "pouvoir": "L'Étoile d'Inanna renforce l'attaque et l'influence sur les ennemis.", "image": "mesopotamien_inanna"},
			{"nom": "Nanna (Sin)", "domaine": "Lune et divination", "pouvoir": "La Lune de Nanna améliore la perception et les attaques nocturnes.", "image": "mesopotamien_nanna"},
			{"nom": "Utu (Shamash)", "domaine": "Soleil et justice", "pouvoir": "La Lumière d'Utu révèle les faiblesses et dissipe les ténèbres.", "image": "mesopotamien_utu"},
			{"nom": "Nabu", "domaine": "Écriture et savoir", "pouvoir": "La Tablette de Nabu augmente la maîtrise des compétences et l'expérience.", "image": "mesopotamien_nabu"},
			{"nom": "Ninurta", "domaine": "Guerre et agriculture", "pouvoir": "La Lance de Ninurta améliore la puissance physique et la défense.", "image": "mesopotamien_ninurta"},
			{"nom": "Tammuz (Dumuzi)", "domaine": "Végétation et renaissance", "pouvoir": "Le Cycle de Tammuz accélère la récupération et la régénération.", "image": "mesopotamien_tammuz"},
			{"nom": "Ninki", "domaine": "Terre et création", "pouvoir": "La Matrice de Ninki augmente la vitalité et la résistance.", "image": "mesopotamien_ninki"},
			{"nom": "Gilgamesh (roi divin)", "domaine": "Héroïsme et quête", "pouvoir": "La Légende de Gilgamesh augmente la force et la persévérance.", "image": "mesopotamien_gilgamesh"},
		],
	},
]

var _contenu: VBoxContainer
var _pantheon_ouvert: String = ""


func _ready() -> void:
	_construire()
	visible = false


func _construire() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -490.0
	offset_top = -350.0
	offset_right = 490.0
	offset_bottom = 350.0
	_build_style()
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 20.0
	root.offset_top = 16.0
	root.offset_right = -20.0
	root.offset_bottom = -16.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	_contenu = VBoxContainer.new()
	_contenu.add_theme_constant_override("separation", 8)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(_contenu)
	root.add_child(scroll)


func open() -> void:
	if _contenu == null:
		_construire()
	visible = true
	afficher_pantheons()


func close() -> void:
	visible = false


## ESC : retour aux panthéons d'abord, puis fermeture. Renvoie true si géré.
func esc() -> bool:
	if not _pantheon_ouvert.is_empty():
		afficher_pantheons()
		return true
	return false


func afficher_pantheons() -> void:
	_pantheon_ouvert = ""
	for child: Node in _contenu.get_children():
		_contenu.remove_child(child)
		child.queue_free()
	var panel := _panneau()
	panel.add_child(_label("SANCTUAIRE DES DIVINITÉS", 30, OR_DIVIN))
	panel.add_child(_label("Choisissez un panthéon pour découvrir les bénédictions offertes par ses dieux et déesses.", 15, TEXTE))
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 12)
	grille.add_theme_constant_override("v_separation", 10)
	for pantheon: Dictionary in PANTHEONS:
		var nom: String = str(pantheon["nom"])
		var count: int = pantheon["divinites"].size()
		var btn: Button = _button(nom + "  (" + str(count) + ")", Vector2(430, 54), BORDURE)
		btn.pressed.connect(afficher_divinites.bind(nom))
		grille.add_child(btn)
	panel.add_child(grille)
	panel.add_child(_button("Fermer", Vector2(160, 40), BORDURE, true))
	_contenu.add_child(panel)


func afficher_divinites(pantheon_nom: String) -> void:
	_pantheon_ouvert = pantheon_nom
	for child: Node in _contenu.get_children():
		_contenu.remove_child(child)
		child.queue_free()
	var divinites: Array = _divinites_du(pantheon_nom)
	var panel := _panneau()
	panel.add_child(_label("Panthéon " + pantheon_nom, 28, OR_DIVIN))
	panel.add_child(_label("Chaque portrait présente la spécialité divine et le pouvoir que sa bénédiction confère.", 14, TEXTE))
	var grille := GridContainer.new()
	grille.columns = 4
	grille.add_theme_constant_override("h_separation", 10)
	grille.add_theme_constant_override("v_separation", 10)
	for divinite: Dictionary in divinites:
		grille.add_child(_creer_carte(divinite))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(920, 430)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(grille)
	panel.add_child(scroll)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	var retour: Button = _button("Retour aux panthéons", Vector2(240, 40), BORDURE)
	retour.pressed.connect(afficher_pantheons)
	actions.add_child(retour)
	var fermer: Button = _button("Fermer", Vector2(160, 40), BORDURE, true)
	actions.add_child(fermer)
	panel.add_child(actions)
	_contenu.add_child(panel)


func _divinites_du(pantheon_nom: String) -> Array:
	for pantheon: Dictionary in PANTHEONS:
		if str(pantheon["nom"]) == pantheon_nom:
			return pantheon["divinites"]
	return []


func _creer_carte(divinite: Dictionary) -> PanelContainer:
	var carte := PanelContainer.new()
	carte.custom_minimum_size = Vector2(215, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = CARTE_BG
	sb.border_color = CARTE_BORDURE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	carte.add_theme_stylebox_override("panel", sb)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 3)
	carte.add_child(box)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(150, 118)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path: String = PORTRAIT_DIR + str(divinite["image"]) + "_portrait.png"
	if ResourceLoader.exists(path):
		portrait.texture = load(path)
	else:
		var placeholder := Label.new()
		placeholder.text = str(divinite["nom"]).substr(0, 1)
		placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		placeholder.add_theme_font_size_override("font_size", 64)
		placeholder.add_theme_color_override("font_color", OR_DIVIN)
		placeholder.custom_minimum_size = Vector2(150, 118)
		box.add_child(placeholder)
		portrait.queue_free()
		box.add_child(_label(str(divinite["nom"]), 15, OR_DIVIN, HORIZONTAL_ALIGNMENT_CENTER))
		box.add_child(_label(str(divinite["domaine"]), 12, DOMAINE, HORIZONTAL_ALIGNMENT_CENTER))
		var pouvoir_label: Label = _label(str(divinite["pouvoir"]), 12, TEXTE, HORIZONTAL_ALIGNMENT_CENTER)
		pouvoir_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pouvoir_label.custom_minimum_size = Vector2(190, 0)
		box.add_child(pouvoir_label)
		return carte
	box.add_child(portrait)

	box.add_child(_label(str(divinite["nom"]), 15, OR_DIVIN, HORIZONTAL_ALIGNMENT_CENTER))
	var domaine_label: Label = _label(str(divinite["domaine"]), 12, DOMAINE, HORIZONTAL_ALIGNMENT_CENTER)
	domaine_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	domaine_label.custom_minimum_size = Vector2(190, 0)
	box.add_child(domaine_label)
	var pouvoir: Label = _label(str(divinite["pouvoir"]), 12, TEXTE, HORIZONTAL_ALIGNMENT_CENTER)
	pouvoir.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pouvoir.custom_minimum_size = Vector2(190, 0)
	box.add_child(pouvoir)
	return carte


func _panneau() -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.071, 0.055, 0.133, 1.0)   # 120E22
	sb.border_color = BORDURE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 22.0
	sb.content_margin_right = 22.0
	sb.content_margin_top = 18.0
	sb.content_margin_bottom = 18.0
	panel.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	return box.get_parent() as PanelContainer


func _build_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.016, 0.012, 0.055, 0.98)   # 04030E
	sb.border_color = BORDURE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	add_theme_stylebox_override("panel", sb)


func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, min_size: Vector2, border: Color, close_panel: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.09, 0.18, 1.0)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", OR_DIVIN)
	btn.add_theme_font_size_override("font_size", 16)
	if close_panel:
		btn.pressed.connect(close)
	return btn
