extends Panel
class_name CodexUI

## Codex du Village (ouvert depuis la Grande Bibliothèque, map 2) —
## port de VillageCodexScreen.java + CodexAchievement.java.
## Onglets : SUCCÈS / CRÉATURES / FACTIONS / AIDE.

const VERT_CLAIR := Color(0.45, 0.95, 0.55, 1.0)
const OR := Color(1.0, 0.82, 0.25, 1.0)
const JAUNE := Color(1.0, 0.86, 0.35, 1.0)
const TEXTE := Color(0.92, 0.94, 1.0, 1.0)
const GRIS := Color(0.62, 0.66, 0.78, 1.0)
const VIOLET := Color(0.847, 0.706, 0.996, 1.0)   # D8B4FE
const VIOLET_CLAIR := Color(0.929, 0.914, 0.996, 1.0)  # EDE9FE

const ONGLETS := ["ACHIEVEMENTS", "MOBS", "FACTIONS", "HELP"]

const FACTIONS := ["Le Conclave des Etoiles", "L'Ordre des Pérégrins", "Les Erudits de Yggdrasil"]
const DESC_FACTIONS := [
	"Ordre céleste qui étudie les constellations et les présages.",
	"Communauté de voyageurs qui cartographie les routes entre les mondes.",
	"Société de chercheurs qui conserve les savoirs anciens.",
]

const CREATURES := [
	{
		"nom": "Gobelin", "statistiques": "Niveau 3 • 85 PV • 8–18 Or • 25 XP",
		"description": "Pillard agile qui alterne vol, poison et coups sournois.",
		"faiblesse": "Faiblesse : Terre et contrôles de zone",
		"drops": "Drops : Potion (40 %), Clé de roulette (2 %)",
	},
	{
		"nom": "Zombie", "statistiques": "Niveau 1 • 45 PV • 5 Or • 5 XP",
		"description": "Mort-vivant agressif : morsure infectieuse, poison et rage à mi-vie.",
		"faiblesse": "Faiblesse : Feu et dégâts critiques",
		"drops": "Drops : Potion de soin (40 %), Clé de roulette (2 %)",
	},
	{
		"nom": "Squelette", "statistiques": "Niveau 1 • 40 PV • 7 Or • 7 XP",
		"description": "Combattant d'os : renforce ses attaques et peut se protéger d'un bouclier.",
		"faiblesse": "Faiblesse : Eau et attaques brise-garde",
		"drops": "Drops : Potion de soin (40 %), Clé de roulette (2 %)",
	},
	{
		"nom": "Orc", "statistiques": "Niveau 8 • 380 PV • 35–70 Or • 90 XP",
		"description": "Brute qui gagne en rage à mesure que ses PV fondent.",
		"faiblesse": "Faiblesse : Lumière et ralentissements",
		"drops": "Drops : Potion (40 %), composants d'acier rares",
	},
	{
		"nom": "Golem Gardien", "statistiques": "Niveau 15 • 1 850 PV • 350–500 Or • 500 XP",
		"description": "Boss runique : rempart, ralentissement, reflet partiel et châtiment massif.",
		"faiblesse": "Faiblesse : Vent, rupture de posture et altérations d'armure",
		"drops": "Drops : Noyau du Golem, lingots rares, potion (40 %)",
	},
	{
		"nom": "Mehdi", "statistiques": "Niveau 15 • 1 500 PV • 150–250 Or • 750 XP",
		"description": "Assassin de boss, furtif, qui saigne, vole l'or et profite de l'esquive.",
		"faiblesse": "Faiblesse : Terre, révélations et attaques continues",
		"drops": "Drops : Bourse volée, butin de boss, jetons d'exploit",
	},
]

const ARTICLES := {
	"Débuter": "Bienvenue dans Antigravity RPG ! Le village est votre point de départ : explorez les cartes, approchez les habitants et ouvrez les menus du HUD pour gérer votre personnage.\n\nLes PNJ proposent des services, des informations et des missions. Votre progression est conservée dans la sauvegarde de la partie.",
	"Classes et compétences": "Votre classe définit l'arbre de compétences disponible. Dépensez les points gagnés avec les niveaux dans l'arbre, puis validez vos choix.\n\nUn changement de classe est possible depuis l'arbre : il coûte 25 000 Or et un Noyau du Golem Gardien. Les compétences apprises restent mémorisées pour chaque classe.",
	"Niveaux et expérience": "Tu gagnes des points d'expérience (XP) en vainquant des ennemis et en terminant des quêtes.\n\nL'expérience permet de monter de niveau et de renforcer ton personnage. Les niveaux accordent des points de compétence et des points de caractéristiques.",
	"Déplacements et exploration": "Déplacez-vous avec Z, Q, S, D ou les touches configurées dans Options > Commandes. Approchez-vous des PNJ, portails et créatures pour interagir.\n\nL'exploration des cartes permet de repérer de nouveaux accès, des bâtiments importants et les créatures qui rôdent dans la Tour.",
	"Combat": "Approchez une créature puis choisissez Attaquer pour sélectionner une attaque ou une compétence débloquée. Défendre réduit les dégâts subis ; le sac permet d'utiliser des potions pendant le combat.\n\nVaincre un ennemi rapporte de l'XP et de l'Or, augmente le compteur de monstres et fait avancer les quêtes de chasse actives.",
	"Quêtes et habitants": "La Guilde des Aventuriers propose des contrats variés classés du rang E au rang SSS. Le tableau de la Guilde permet de choisir plusieurs missions, avec 5 quêtes actives au maximum.\n\nCertains habitants proposent aussi des défis de combat plus risqués et des récompenses rares pour les aventuriers qui acceptent leurs contrats spéciaux.\n\nSuivez l'objectif dans le Journal des quêtes. Une fois terminé, réclamez la récompense depuis le journal : l'XP et l'Or ne sont accordés qu'une fois.",
	"Inventaire et équipement": "Le sac peut contenir jusqu'à 36 emplacements. Depuis l'inventaire, sélectionnez un objet pour l'équiper, le consommer ou le jeter. Les objets identiques sont empilés.\n\nL'équipement améliore vos dégâts ou votre défense ; les composants servent aux recettes de l'atelier.",
	"Familiers": "Les familiers recrutés rejoignent votre collection. Un seul peut vous accompagner à la fois ; ses bonus et son aide au combat dépendent de son espèce et de son niveau.\n\nGagnez des combats avec votre compagnon actif pour le faire progresser.",
	"Codex et succès": "Le Codex rassemble vos succès, les créatures rencontrées, les factions et les conseils de jeu. Le bestiaire révèle les faiblesses, statistiques et taux de drop de chaque monstre vaincu.\n\nLe Panthéon des succès convertit vos hauts faits en jetons, titres et cosmétiques : vous pouvez y suivre vos récompenses et équiper votre titre actif.",
	"Sauvegarde et options": "La validation de l'arbre sauvegarde votre progression. Le menu Options permet de régler les commandes et les paramètres du jeu. Pensez à sauvegarder après les changements importants.",
}

## (categorie, titre, requirement, objectif, jetons, titre_recompense, cadre, bordure)
const SUCCES := [
	["Progression & Niveaux", "Premier Pas", "Atteindre le niveau 1", 1, 1, "", "", ""],
	["Progression & Niveaux", "Aventurier Aguerri", "Atteindre le niveau 5", 5, 1, "", "", ""],
	["Progression & Niveaux", "Vétéran du Village", "Atteindre le niveau 10", 10, 1, "", "", ""],
	["Progression & Niveaux", "Héros Local", "Atteindre le niveau 20", 20, 1, "", "", ""],
	["Progression & Niveaux", "Seigneur de la Région", "Atteindre le niveau 50", 50, 1, "", "", ""],
	["Progression & Niveaux", "Légende Vivante", "Atteindre le niveau 100", 100, 1, "", "", ""],
	["Progression & Niveaux", "Premier Point", "Attribuer votre premier point de caractéristique", 1, 1, "", "", ""],
	["Progression & Niveaux", "Esprit Polyvalent", "Distribuer des points dans toutes les caractéristiques", 1, 1, "", "", ""],
	["Progression & Niveaux", "Spécialiste", "Monter une caractéristique à 50 points", 50, 1, "", "", ""],
	["Progression & Niveaux", "Puissance Absolue", "Maximiser une caractéristique principale", 1, 1, "", "", ""],
	["Combat & Vagues", "Tueur de Zombies", "Vaincre 10 zombies", 10, 1, "", "", ""],
	["Combat & Vagues", "Exterminateur de Squelettes", "Vaincre 10 squelettes", 10, 1, "", "", ""],
	["Combat & Vagues", "Chasseur d'Ombres", "Vaincre 100 monstres au total", 100, 1, "", "", ""],
	["Combat & Vagues", "Génération de Masse", "Vaincre 500 monstres au total", 500, 1, "", "", ""],
	["Combat & Vagues", "Fléau des Monstres", "Vaincre 1 000 monstres au total", 1000, 1, "", "", ""],
	["Combat & Vagues", "Première Vague", "Terminer la vague 5 de l'Étage 1", 5, 1, "", "", ""],
	["Combat & Vagues", "Résistance", "Terminer les 5 vagues de l'Étage 2", 5, 1, "", "", ""],
	["Combat & Vagues", "Nettoyeur de Donjon", "Vaincre tous les ennemis d'un étage sans fuir", 1, 1, "", "", ""],
	["Combat & Vagues", "Victoire de Justesse", "Gagner un combat avec moins de 15 % de PV", 1, 1, "", "", ""],
	["Combat & Vagues", "Premier Sang", "Porter le premier coup lors d'un combat", 1, 1, "", "", ""],
	["Combat & Vagues", "Coup Critique", "Infliger un coup critique", 1, 1, "", "", ""],
	["Combat & Vagues", "Frappe Devastatrice", "Infliger plus de 500 points de dégâts en un coup", 501, 1, "", "", ""],
	["Combat & Vagues", "Coup de Grâce", "Vaincre un ennemi avec une compétence ultime", 1, 1, "", "", ""],
	["Combat & Vagues", "Invincible", "Remporter 10 combats sans subir de dégâts", 10, 4, "", "", "Aegis victorieuse"],
	["Combat & Vagues", "Inarrêtable", "Enchaîner 20 victoires sans mourir", 20, 4, "", "Cadre de comète", ""],
	["Combat & Vagues", "Tactique Infaillible", "Utiliser une potion au moment parfait en combat", 1, 1, "", "", ""],
	["Combat & Vagues", "Vainqueur de Boss", "Vaincre votre premier Boss", 1, 5, "Fléau des Colosses", "", "Bastion runique"],
	["Combat & Vagues", "Tueur de Golem", "Vaincre le Golem Gardien", 1, 5, "Fléau des Colosses", "", "Bastion runique"],
	["Combat & Vagues", "Maître de l'Arène", "Relever et réussir le défi du Pilier de Replay", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Apprenti Forgeron", "Fabriquer votre premier objet", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Forgeron de Fer", "Fabriquer une arme ou équipement d'armure en fer", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Luxe Doré", "Fabriquer un équipement complet en or", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Éclat de Diamant", "Forger un équipement en diamant", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Maître Forgeron", "Fabriquer une arme en éthérium", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Alliage Céleste", "Fabriquer une arme en nérarium ou galactite", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Alchimiste en Herbe", "Concocter votre première potion", 1, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Maître Alchimiste", "Fabriquer 50 potions", 50, 5, "L'Alchimiste Fou", "Cadre d'améthyste", ""],
	["Artisanat, Forge & Métiers", "Premier Sillon", "Augmenter la compétence Farming au niveau 2", 2, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Grand Agriculteur", "Atteindre le niveau 10 en Farming", 10, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Filon Prospecté", "Monter la compétence Mining au niveau 2", 2, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Mineur d'Élite", "Réussir 100 fois le mini-jeu sans se tromper", 100, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Piste du Chasseur", "Monter la compétence Hunting au niveau 2", 2, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Cartographe", "Explorer la totalité d'une carte d'étage", 100, 1, "", "", ""],
	["Artisanat, Forge & Métiers", "Artisan Polyvalent", "Posséder une recette dans chaque catégorie d'atelier", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Première Pièce", "Récolter votre première pièce d'or", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Bourse Remplie", "Posséder 1 000 pièces d'or", 1000, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Coup de Chance", "Gagner de l'or à la roulette", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Plein aux As", "Posséder 100 000 pièces d'or", 100000, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Armé jusqu'aux Dents", "Équiper une arme sur votre personnage", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Panoplie Complète", "Équiper un objet dans chaque emplacement (tête, torse, jambes, pieds)", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Double Anneau", "Équiper deux bagues magiques simultanément", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Sac Plein", "Remplir totalement votre inventaire", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Grand Rangement", "Jeter ou vendre 20 objets inutiles", 20, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Consommateur", "Utiliser 10 potions depuis l'inventaire", 10, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Collectionneur de Bijoux", "Posséder 5 bagues ou colliers différents", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Armure de Cuir", "Équiper un ensemble complet en cuir", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Chevalier d'Acier", "Équiper un ensemble complet en fer", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Guerrier d'Éther", "Équiper un équipement mythique", 1, 1, "", "", ""],
	["Inventaire, Équipement & Économie", "Marchand Fidèle", "Acheter ou vendre 50 articles aux PNJ", 50, 5, "Le Spéculateur", "Cadre d'opale", ""],
	["Familiers & Compagnons", "Fidèle Compagnon", "Obtenir votre premier familier", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Duo Sacré", "Débloquer le familier « Ange miniature » ou « Démon miniature »", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Créature Mythique", "Débloquer le familier « Dragon » ou « Phénix »", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Ménagerie", "Posséder 5 familiers différents", 5, 1, "", "", ""],
	["Familiers & Compagnons", "Ménagerie Royale", "Débloquer 10 familiers dans votre catalogue", 10, 1, "", "", ""],
	["Familiers & Compagnons", "Maître des Familiers", "Débloquer la totalité des 19 familiers", 19, 1, "", "", ""],
	["Familiers & Compagnons", "En Promenade", "Équiper un familier pour la première fois", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Changement d'Allié", "Alterner entre deux familiers actifs", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Monstre de Poche", "Faire monter le niveau d'un familier", 1, 1, "", "", ""],
	["Familiers & Compagnons", "Cercle Protecteur", "Marcher 1 000 pas aux côtés de votre familier", 1000, 1, "", "", ""],
	["Arbre de Compétences", "Éveil des Capacités", "Dépenser votre premier point dans l'Arbre de Compétences", 1, 1, "", "", ""],
	["Arbre de Compétences", "Voie du Guerrier", "Débloquer la première compétence active de Guerrier", 1, 1, "", "", ""],
	["Arbre de Compétences", "Rage du Berserker", "Débloquer la compétence ultime de Berserker", 1, 1, "", "", ""],
	["Arbre de Compétences", "Sagesse du Druide", "Débloquer un sort de soutien druidique", 1, 1, "", "", ""],
	["Arbre de Compétences", "Puissance du Magicien", "Débloquer un sort offensif de zone", 1, 1, "", "", ""],
	["Arbre de Compétences", "Arbre Épanoui", "Dépenser 10 points dans l'Arbre de Compétences", 10, 1, "", "", ""],
	["Arbre de Compétences", "Spécialisation Complète", "Maxer une branche entière de votre classe", 20, 1, "", "", ""],
	["Arbre de Compétences", "Nouveau Départ", "Réinitialiser vos compétences auprès de l'arbre", 1, 1, "", "", ""],
	["Arbre de Compétences", "Lien Magique", "Débloquer 4 compétences dans l'Arbre de Compétences", 4, 1, "", "", ""],
	["Arbre de Compétences", "Maître des Arts", "Atteindre le sommet de votre Arbre de Compétences", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Curieux", "Consulter le Codex pour la première fois", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Lecteur Attentif", "Lire un article complet dans la section Aide", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Première Quête", "Accomplir une quête journalière", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Devoir Accompli", "Remplir les 3 quêtes quotidiennes en une journée", 3, 4, "Veilleur des primes", "", ""],
	["Exploration, Quêtes & Codex", "Ami des Habitants", "Parler à tous les PNJ du village de départ", 8, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Entrée au Labyrinthe", "Trouver et franchir le labyrinthe de l'Étage 4", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Vers les Hauteurs", "Prendre le portail vers l'Étage 5", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Diplomate", "Augmenter votre réputation auprès d'une Faction", 1, 1, "", "", ""],
	["Exploration, Quêtes & Codex", "Bestiaire Rempli", "Découvrir 10 créatures différentes dans le Codex", 10, 4, "Archiviste des Monstres", "", ""],
	["Exploration, Quêtes & Codex", "Érudit du Village", "Débloquer 50 % des entrées du Codex", 50, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Étoile Cosmique", "Atteindre la 7e étoile sur une arme", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Éveillé", "Éveiller un objet pour la première fois", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Panoplie Légendaire", "Équiper arme, casque et plastron de la même famille de minerai", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Panoplie Complète de Minerai", "Équiper arme, casque, plastron, jambières et bottes de la même famille", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Boss sans Potion", "Vaincre le boss de fin sans utiliser de potion", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Mineur de Galactite", "Miner 1 000 fragments de galactite", 1000, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Client du Marché Noir", "Revendre un objet au marché noir", 1, 1, "", "", ""],
	["Équipement légendaire & Marché noir", "Troqueur", "Réaliser un troc au marché noir", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Premier Jet", "Tourner la Roulette de la Fortune", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Chanceux", "Obtenir un lot rare (10 %) à la roulette", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Gagnant du Gros Lot", "Remporter un familier ou un bijou à la roulette", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Tirage de Clé", "Utiliser une clé pour lancer un tirage supplémentaire", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Tirage d'Armes", "Utiliser la Roulette d'Armes", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Sage du Village", "Répondre correctement aux 3 énigmes du PNJ", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Aurore Boréale", "Observer le passage d'un météore dans le ciel", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Perdu dans la Nuit", "Allumer la console développeur", 1, 1, "", "", ""],
	["Jeux, Secrets & Inattendus", "Légende du Codex", "Compléter 80 % de l'ensemble des hauts-faits", 80, 8, "Parangon du Panthéon", "Cadre cosmique", "Halo astral"],
]

var retour_callback: Callable
var _onglet := "AIDE"
var _article := "Débuter"
var _zone: VBoxContainer
var _nb_succes := 0


func _ready() -> void:
	_construire()
	visible = false


func _construire() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -510.0
	offset_top = -350.0
	offset_right = 510.0
	offset_bottom = 350.0
	_build_style()
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18.0
	root.offset_top = 14.0
	root.offset_right = -18.0
	root.offset_bottom = -14.0
	root.add_theme_constant_override("separation", 8)
	add_child(root)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	header.add_child(_label("CODEX DU VILLAGE", 26, OR))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var fermer: Button = _button("Fermer", Vector2(120, 36))
	fermer.pressed.connect(_fermer)
	header.add_child(fermer)
	root.add_child(header)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	for onglet: String in ONGLETS:
		var btn: Button = _button(_libelle(onglet), Vector2(170, 38))
		btn.pressed.connect(_changer_onglet.bind(onglet))
		nav.add_child(btn)
	root.add_child(nav)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_zone = VBoxContainer.new()
	_zone.add_theme_constant_override("separation", 6)
	scroll.add_child(_zone)
	root.add_child(scroll)


func open() -> void:
	if _zone == null:
		_construire()
	visible = true
	Profile.progresser_succes("Curieux", 1)
	_verifier_deblocages()
	_nb_succes = SUCCES.size()
	afficher()


func close() -> void:
	visible = false


func esc() -> bool:
	return false


func _fermer() -> void:
	if retour_callback.is_valid():
		retour_callback.call()
	queue_free()


func _changer_onglet(onglet: String) -> void:
	_onglet = onglet
	afficher()


func afficher() -> void:
	for child: Node in _zone.get_children():
		_zone.remove_child(child)
		child.queue_free()
	match _onglet:
		"ACHIEVEMENTS":
			_zone.add_child(_vue_succes())
		"MOBS":
			_zone.add_child(_vue_creatures())
		"FACTIONS":
			_zone.add_child(_vue_factions())
		_:
			_zone.add_child(_vue_aide())


# ------------------------------------------------------------------ AIDE

func _vue_aide() -> Control:
	var t := HBoxContainer.new()
	t.add_theme_constant_override("separation", 10)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 4)
	for titre: String in ARTICLES.keys():
		var btn: Button = _button(titre, Vector2(250, 34))
		btn.pressed.connect(_select_article.bind(titre))
		menu.add_child(btn)
	var scroll_menu := ScrollContainer.new()
	scroll_menu.custom_minimum_size = Vector2(270, 460)
	scroll_menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_menu.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_menu.add_child(menu)
	t.add_child(scroll_menu)
	var contenu := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.086, 0.110, 0.157, 1.0)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 10.0
	sb.content_margin_bottom = 10.0
	contenu.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	contenu.add_child(box)
	box.add_child(_label(_article, 18, OR))
	var paragraphe := Label.new()
	paragraphe.text = str(ARTICLES.get(_article, ""))
	paragraphe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paragraphe.custom_minimum_size = Vector2(580, 0)
	paragraphe.add_theme_font_size_override("font_size", 14)
	paragraphe.add_theme_color_override("font_color", TEXTE)
	box.add_child(paragraphe)
	contenu.custom_minimum_size = Vector2(620, 460)
	t.add_child(contenu)
	Profile.progresser_succes("Lecteur Attentif", 1)
	return t


func _select_article(titre: String) -> void:
	_article = titre
	afficher()


# ------------------------------------------------------------------ FACTIONS

func _vue_factions() -> Control:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", 8)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 80)
	stats.add_child(_bloc("GROUPES RÉPERTORIÉS", str(FACTIONS.size())))
	var total := 0
	for faction: String in FACTIONS:
		total += Profile.get_reputation(faction)
	stats.add_child(_bloc("RÉPUTATION", str(total)))
	t.add_child(stats)
	for i: int in range(FACTIONS.size()):
		var e := VBoxContainer.new()
		e.add_theme_constant_override("separation", 3)
		e.add_child(_label(FACTIONS[i], 17, TEXTE))
		var desc := Label.new()
		desc.text = DESC_FACTIONS[i]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(820, 0)
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", GRIS)
		e.add_child(desc)
		e.add_child(_label("Réputation : " + str(Profile.get_reputation(FACTIONS[i])), 13, GRIS))
		t.add_child(e)
	return t


func _bloc(titre: String, valeur: String) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_child(_label(titre, 12, GRIS))
	b.add_child(_label(valeur, 18, TEXTE))
	return b


# ------------------------------------------------------------------ CRÉATURES

func _vue_creatures() -> Control:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", 8)
	var decouvertes := 0
	for creature: Dictionary in CREATURES:
		if Profile.get_creatures_decouvertes().has(str(creature["nom"])):
			decouvertes += 1
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 80)
	stats.add_child(_bloc("DÉCOUVERTES", str(decouvertes) + " / " + str(CREATURES.size())))
	stats.add_child(_bloc("MONSTRES ÉLIMINÉS", str(Profile.get_stat("monstres_elimines"))))
	t.add_child(stats)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 8)
	for i: int in range(CREATURES.size()):
		var creature: Dictionary = CREATURES[i]
		var nom: String = str(creature["nom"])
		var decouverte: bool = Profile.get_creatures_decouvertes().has(nom)
		var victimes: int = Profile.get_kills(nom)
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 15)
		ligne.add_child(_label(str(i + 1), 17, TEXTE))
		var infos := VBoxContainer.new()
		infos.add_theme_constant_override("separation", 2)
		infos.add_child(_label(nom if decouverte else "Créature inconnue", 16, TEXTE))
		var ligne2: Label
		if decouverte:
			ligne2 = _label(str(creature["statistiques"]), 13, GRIS)
		else:
			ligne2 = _label("À découvrir", 13, GRIS)
		infos.add_child(ligne2)
		var corps: String
		if decouverte:
			corps = str(creature["description"]) + "\n" + str(creature["faiblesse"]) + "\n" + str(creature["drops"])
		else:
			corps = "Rencontrez cette créature pour révéler son profil."
		var paragraphe := Label.new()
		paragraphe.text = corps
		paragraphe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		paragraphe.custom_minimum_size = Vector2(780, 0)
		paragraphe.add_theme_font_size_override("font_size", 13)
		paragraphe.add_theme_color_override("font_color", GRIS)
		infos.add_child(paragraphe)
		infos.add_child(_label("Éliminations : " + str(victimes) + " - " + _resume_maitrise(victimes), 13, OR))
		ligne.add_child(infos)
		liste.add_child(ligne)
	# créatures de la campagne (éliminations hors bestiaire)
	var connus: Array = []
	for creature: Dictionary in CREATURES:
		connus.append(str(creature["nom"]))
	var kills: Dictionary = Profile.get_kills_all()
	var campagnes: Array = kills.keys()
	campagnes.sort()
	var section_campagne := false
	for nom: Variant in campagnes:
		if connus.has(str(nom)):
			continue
		var victimes: int = int(kills[nom])
		if victimes <= 0:
			continue
		if not section_campagne:
			section_campagne = true
			liste.add_child(_label("Créatures de la campagne", 16, OR))
		liste.add_child(_label(str(nom) + " - " + str(victimes) + " éliminations - " + _resume_maitrise(victimes), 14, TEXTE))
		var lore := Label.new()
		lore.text = _texte_lore(str(nom), victimes)
		lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lore.custom_minimum_size = Vector2(780, 0)
		lore.add_theme_font_size_override("font_size", 12)
		lore.add_theme_color_override("font_color", GRIS)
		liste.add_child(lore)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(860, 420)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(liste)
	t.add_child(scroll)
	return t


static func _resume_maitrise(victimes: int) -> String:
	var pct: int = mini(15, victimes / 10)
	var prochain: String = "max" if pct >= 15 else str((pct + 1) * 10) + " victoires"
	return "Maîtrise : +" + str(pct) + "% dégâts / -" + str(pct) + "% dégâts subis (prochain palier : " + prochain + ")"


static func _texte_lore(espece: String, victimes: int) -> String:
	var pages: int = 3 if victimes >= 50 else (2 if victimes >= 10 else (1 if victimes >= 1 else 0))
	var sb: String = "Page 1 : " + espece + " rôde dans les secteurs de la tour et attaque les voyageurs."
	if pages >= 2:
		sb += "\nPage 2 : Ses mouvements n'ont plus de secret pour vous ; ses frappes vous surprennent moins."
	else:
		sb += "\nPage 2 : verrouillée (10 victoires)."
	if pages >= 3:
		sb += "\nPage 3 : Vous avez percé son origine : une créature façonnée par l'énergie cosmique de la tour."
	else:
		sb += "\nPage 3 : verrouillée (50 victoires)."
	return sb


# ------------------------------------------------------------------ SUCCÈS

func _vue_succes() -> Control:
	var t := VBoxContainer.new()
	t.add_theme_constant_override("separation", 6)
	t.add_child(_label("HAUTS FAITS & SUCCÈS", 18, OR))
	var debloques := 0
	for succes: Array in SUCCES:
		if _est_debloque(str(succes[1])):
			debloques += 1
	t.add_child(_label(str(debloques) + " / " + str(SUCCES.size()) + " succès débloqués", 14, GRIS))
	t.add_child(_resume_pantheon())
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 6)
	var categorie := ""
	for succes: Array in SUCCES:
		var cat: String = str(succes[0])
		if cat != categorie:
			categorie = cat
			liste.add_child(_label(cat, 16, OR))
		var titre: String = str(succes[1])
		var requirement: String = str(succes[2])
		var objectif: int = int(succes[3])
		var valeur: int = mini(Profile.get_progression_succes(titre), objectif)
		var debloque: bool = _est_debloque(titre)
		var cond: String
		if debloque:
			cond = "Débloqué — " + requirement
		else:
			cond = requirement + " (" + str(valeur) + "/" + str(objectif) + ")"
		cond += " • " + _recompense_texte(succes)
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 12)
		ligne.add_child(_label("[OK]" if debloque else "[ ]", 14, VERT_CLAIR if debloque else GRIS))
		var infos := VBoxContainer.new()
		infos.add_theme_constant_override("separation", 2)
		infos.add_child(_label(titre, 15, TEXTE))
		var lbl_cond := Label.new()
		lbl_cond.text = cond
		lbl_cond.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_cond.custom_minimum_size = Vector2(740, 0)
		lbl_cond.add_theme_font_size_override("font_size", 12)
		lbl_cond.add_theme_color_override("font_color", GRIS)
		infos.add_child(lbl_cond)
		ligne.add_child(infos)
		liste.add_child(ligne)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(860, 300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(liste)
	t.add_child(scroll)
	return t


func _resume_pantheon() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.add_child(_label("PANTHÉON DES SUCCÈS", 16, VIOLET))
	var resume_texte := "Jetons : " + str(Profile.get_jetons_pantheon()) + " • Titre actif : " + Profile.get_titre_actif() \
		+ "\nCadre du nom : " + Profile.get_cadre_nom_actif() + " • Bordure du portrait : " + Profile.get_bordure_portrait_active()
	var paragraphe := Label.new()
	paragraphe.text = resume_texte
	paragraphe.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	paragraphe.custom_minimum_size = Vector2(860, 0)
	paragraphe.add_theme_font_size_override("font_size", 13)
	paragraphe.add_theme_color_override("font_color", VIOLET_CLAIR)
	box.add_child(paragraphe)
	var titres := HBoxContainer.new()
	titres.add_theme_constant_override("separation", 6)
	titres.add_child(_label("Titres : ", 14, VIOLET))
	for titre: String in Profile.get_titres():
		var actif: bool = titre == Profile.get_titre_actif()
		var btn: Button = _button(titre, Vector2(0, 32))
		btn.pressed.connect(_equiper_titre.bind(titre))
		titres.add_child(btn)
	box.add_child(titres)
	return box


func _equiper_titre(titre: String) -> void:
	if Profile.get_titres().has(titre):
		Profile.equiper_titre(titre)
		afficher()


func _est_debloque(titre: String) -> bool:
	return Profile.get_succes_debloques().has(titre) or Profile.get_progression_succes(titre) >= _objectif(titre)


func _objectif(titre: String) -> int:
	for succes: Array in SUCCES:
		if str(succes[1]) == titre:
			return int(succes[3])
	return 1


static func _recompense_texte(succes: Array) -> String:
	var jetons: int = int(succes[4])
	var titre_recompense: String = str(succes[5])
	var cadre: String = str(succes[6])
	var bordure: String = str(succes[7])
	var fragments: Array = []
	if jetons > 0:
		fragments.append(str(jetons) + " jeton(s)")
	if not titre_recompense.is_empty():
		fragments.append("Titre : " + titre_recompense)
	if not cadre.is_empty():
		fragments.append("Cadre : " + cadre)
	if not bordure.is_empty():
		fragments.append("Bordure : " + bordure)
	if fragments.is_empty():
		return "Aucune récompense"
	return " • ".join(fragments)


## Débloque les succès dont la progression atteint l'objectif et applique
## les récompenses du Panthéon (jetons, titres, cadres, bordures).
func _verifier_deblocages() -> void:
	for succes: Array in SUCCES:
		var titre: String = str(succes[1])
		var objectif: int = int(succes[3])
		if objectif <= 0:
			continue
		if Profile.get_succes_debloques().has(titre):
			continue
		if Profile.get_progression_succes(titre) < objectif:
			continue
		Profile.debloquer_succes(titre)
		var jetons: int = int(succes[4])
		if jetons > 0:
			Profile.ajouter_jetons_pantheon(jetons)
		var titre_recompense: String = str(succes[5])
		if not titre_recompense.is_empty():
			if not Profile.get_titres().has(titre_recompense):
				Profile.add_titre(titre_recompense)
			if Profile.get_titre_actif() == "Novice":
				Profile.equiper_titre(titre_recompense)
		var cadre: String = str(succes[6])
		if not cadre.is_empty():
			if not Profile.get_cadres_nom().has(cadre):
				Profile.add_cadre_nom(cadre)
			if Profile.get_cadre_nom_actif() == "Cadre d'ardoise":
				Profile.set_cadre_nom_actif(cadre)
		var bordure: String = str(succes[7])
		if not bordure.is_empty():
			if not Profile.get_bordures_portrait().has(bordure):
				Profile.add_bordure_portrait(bordure)
			if Profile.get_bordure_portrait_active() == "Liseré cuivre":
				Profile.set_bordure_portrait_active(bordure)


static func _libelle(onglet: String) -> String:
	match onglet:
		"ACHIEVEMENTS":
			return "SUCCÈS"
		"MOBS":
			return "CRÉATURES"
		"FACTIONS":
			return "FACTIONS"
		_:
			return "AIDE"


func _build_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.11, 0.98)
	sb.border_color = Color(0.23, 0.28, 0.38, 1.0)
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


func _button(text: String, min_size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	if min_size.x > 0:
		btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.11, 0.18, 1.0)
	sb.border_color = Color(0.25, 0.30, 0.45, 1.0)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", TEXTE)
	btn.add_theme_color_override("font_hover_color", JAUNE)
	btn.add_theme_font_size_override("font_size", 14)
	return btn
