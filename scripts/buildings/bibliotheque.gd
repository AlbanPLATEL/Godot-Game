extends Panel
class_name BibliothequeUI

## Grande Bibliothèque (map 2) — port de BibliothequeScreen.java + CatalogueLivres.java.
## Menu d'Astrid : livres du catalogue (50 ouvrages générés depuis livres.json),
## quiz astronomique (52 questions, 10 XP par bonne réponse, +1 Intelligence à la 10e),
## écriture et publication de livres, codex (en overlay), horoscope du jour.

const LIVRES_PATH := "res://assets/data/livres.json"
const CODEX_SCRIPT := "res://scripts/buildings/codex.gd"

const COULEUR_TEXTE := Color(0.678, 0.847, 0.902, 1.0)   # ADD8E6
const FOND_BOITE := Color(0.012, 0.016, 0.212, 1.0)      # 030436
const BORDURE_BOITE := Color(0.725, 0.643, 1.0, 1.0)     # B9A4FF
const JAUNE := Color(1.0, 0.86, 0.35, 1.0)
const GRIS := Color(0.60, 0.62, 0.70, 1.0)

const SIGNES: Array = [
	"Bélier", "Taureau", "Gémeaux", "Cancer", "Lion", "Vierge",
	"Balance", "Scorpion", "Sagittaire", "Capricorne", "Verseau", "Poissons",
]

const LETTRES: Array = ["A", "B", "C", "D"]

const HOROSCOPES: Array = [
	"Une rencontre inattendue éclairera votre journée. Votre énergie attire les alliés capables de transformer une idée audacieuse en projet concret.",
	"Un ancien projet mérite votre attention aujourd'hui. Les efforts patients porteront leurs fruits si vous acceptez de reprendre les fondations plutôt que de chercher un raccourci.",
	"Votre patience sera votre meilleure alliée. Une réponse attendue arrivera lorsque vous aurez pris le temps d'écouter les signes discrets autour de vous.",
	"Une décision prise avec calme ouvrira une nouvelle voie. Protégez votre foyer et vos proches, mais ne laissez pas la prudence étouffer votre curiosité.",
	"Les étoiles favorisent les échanges sincères. Votre présence sera remarquée par quelqu'un qui cherche précisément le courage que vous pensiez ne pas avoir.",
	"Un détail ignoré pourrait révéler une occasion précieuse. Relisez les cartes, les contrats et les vieux messages avant de choisir votre prochaine route.",
	"Votre curiosité vous conduira vers une découverte utile. Une question simple posée au bon moment vous donnera accès à un savoir jalousement gardé.",
	"Prenez le temps d'écouter avant d'agir. Une vérité cachée dans le silence vous aidera à éviter un conflit et à gagner un compagnon fidèle.",
	"Une petite victoire préparera un grand changement. Célébrez le progrès accompli, car il deviendra la première pierre d'une aventure plus vaste.",
	"La chance accompagne ceux qui osent demander de l'aide. Un détour imprévu vous rapprochera d'une personne dont les conseils valent plus que l'or.",
	"Un voyage, même bref, changera votre perspective. Quitter votre routine révélera une constellation de possibilités que vous ne voyiez pas depuis votre seuil.",
	"Votre créativité trouvera une application concrète. Un objet banal, un mot oublié ou une mélodie ancienne deviendra la clef d'un problème complexe.",
	"Un allié discret pourrait devenir un ami fidèle. Accordez du crédit aux gestes modestes : les grandes promesses ne sont pas toujours les plus solides.",
	"Les efforts réguliers porteront enfin leurs fruits. La Tour récompense moins la force brute que ceux qui savent revenir chaque jour avec une méthode.",
	"Évitez les précipitations : le bon moment approche. Une porte qui semble fermée attend peut-être seulement que vous compreniez le symbole gravé sur sa serrure.",
	"Une énigme ancienne vous donnera une idée nouvelle. Cherchez le lien entre les fragments plutôt que de vous attarder sur leur apparente contradiction.",
	"La journée est propice à l'apprentissage. Un maître sévère vous montrera une faiblesse, mais cette révélation deviendra votre meilleure protection.",
	"Un choix généreux vous reviendra sous une autre forme. La mémoire des peuples est longue lorsqu'une main tendue a permis à une communauté de survivre.",
	"Votre courage sera remarqué par une personne importante. Avancez sans fanfaronner : la vraie bravoure laisse derrière elle un chemin praticable.",
	"Une conversation dissipera un doute persistant. Dites ce que vous savez, reconnaissez ce que vous ignorez, et les réponses viendront plus vite.",
	"Les apparences seront trompeuses : cherchez le sens caché. Un adversaire peut garder une dette d'honneur, tandis qu'un sourire peut dissimuler une ambition.",
	"Votre organisation vous fera gagner un temps précieux. Préparez vos outils avant l'aube et vous trouverez encore de la lumière lorsque les ombres arriveront.",
	"Une porte se fermera pour vous en ouvrir une meilleure. Ne confondez pas la fin d'une route avec la fin du voyage.",
	"La prudence et l'audace devront avancer ensemble. Les astres ne promettent pas l'absence de danger, seulement la possibilité de le traverser intelligemment.",
	"Une bonne nouvelle arrivera lorsque vous cesserez de l'attendre. Préparez toutefois une réponse digne de la confiance que l'on vous accordera.",
	"Votre intuition mérite d'être vérifiée, pas ignorée. Notez vos impressions, comparez-les aux faits, puis choisissez avec une lucidité nouvelle.",
	"Un souvenir vous aidera à résoudre un problème présent. Les anciens chemins ne sont pas forcément dépassés lorsqu'ils mènent encore vers la bonne porte.",
	"La connaissance partagée renforcera votre réputation. Enseignez une technique à un débutant et vous découvrirez peut-être une erreur dans votre propre méthode.",
	"Un détour vous rapprochera finalement de votre objectif. Les cartes du monde changent, mais les rencontres faites en chemin restent les vrais repères.",
	"Les étoiles vous invitent à commencer sans attendre la perfection. Le premier chapitre d'un grand récit est toujours écrit avec des mains hésitantes.",
]

const QUESTIONS: Array = [
	{"texte": "Quelle étoile est au centre de notre système ?", "reponses": ["Le Soleil", "Sirius", "Véga", "Polaris"], "correcte": 0},
	{"texte": "Quelle planète est surnommée la planète rouge ?", "reponses": ["Vénus", "Mars", "Jupiter", "Mercure"], "correcte": 1},
	{"texte": "Quelle galaxie abrite le système solaire ?", "reponses": ["Andromède", "Le Grand Nuage", "La Voie lactée", "Sombrero"], "correcte": 2},
	{"texte": "Comment appelle-t-on une étoile qui explose violemment ?", "reponses": ["Pulsar", "Quasar", "Nébuleuse", "Supernova"], "correcte": 3},
	{"texte": "Quel objet possède une gravité si forte que la lumière ne s'en échappe pas ?", "reponses": ["Un trou noir", "Une comète", "Un astéroïde", "Une lune"], "correcte": 0},
	{"texte": "Quelle est la plus grande planète du système solaire ?", "reponses": ["Saturne", "Jupiter", "Neptune", "Uranus"], "correcte": 1},
	{"texte": "Quelle force maintient les planètes sur leur orbite ?", "reponses": ["Le magnétisme", "Le vent solaire", "La gravité", "La pression"], "correcte": 2},
	{"texte": "Que laisse souvent une comète derrière elle près du Soleil ?", "reponses": ["Un anneau", "Une lune", "Une onde", "Une queue"], "correcte": 3},
	{"texte": "Quelle planète possède les anneaux les plus visibles ?", "reponses": ["Saturne", "Mars", "Terre", "Vénus"], "correcte": 0},
	{"texte": "Comment nomme-t-on un nuage de gaz et de poussière interstellaire ?", "reponses": ["Un amas", "Une nébuleuse", "Un météore", "Un satellite"], "correcte": 1},
	{"texte": "Quelle unité mesure les grandes distances entre les étoiles ?", "reponses": ["Le kilomètre", "Le parsec solaire", "L'année-lumière", "Le degré"], "correcte": 2},
	{"texte": "Quel phénomène mesure l'éloignement apparent des galaxies ?", "reponses": ["La gravité", "La parallaxe", "La réfraction", "Le décalage vers le rouge"], "correcte": 3},
	{"texte": "Quel objet est le reste compact d'une étoile massive après une supernova ?", "reponses": ["Une étoile à neutrons", "Une planète naine", "Une comète", "Un nuage moléculaire"], "correcte": 0},
	{"texte": "Quelle planète est la plus proche du Soleil ?", "reponses": ["Mars", "Mercure", "Vénus", "Terre"], "correcte": 1},
	{"texte": "Que devient la matière franchissant l'horizon d'un trou noir ?", "reponses": ["Elle devient une étoile", "Elle ressort immédiatement", "Elle ne peut plus nous transmettre d'information", "Elle se transforme en comète"], "correcte": 2},
	{"texte": "Quel satellite naturel tourne autour de la Terre ?", "reponses": ["Titan", "Europe", "Phobos", "La Lune"], "correcte": 3},
	{"texte": "Quelle couleur indique généralement une étoile plus froide ?", "reponses": ["Rouge", "Bleue", "Violette", "Blanche pure"], "correcte": 0},
	{"texte": "Quel phénomène produit des aurores polaires ?", "reponses": ["Les marées", "Les particules solaires guidées par le champ magnétique", "Les éclipses", "Les comètes"], "correcte": 1},
	{"texte": "Quelle galaxie majeure se rapproche de la Voie lactée ?", "reponses": ["Triangulum uniquement", "Sombrero", "Andromède", "M87"], "correcte": 2},
	{"texte": "Comment appelle-t-on un morceau de roche traversant l'atmosphère et brillant ?", "reponses": ["Astéroïde", "Planète", "Quasar", "Météore"], "correcte": 3},
	{"texte": "Quel est le nom de notre étoile en latin ?", "reponses": ["Sol", "Luna", "Terra", "Stella"], "correcte": 0},
	{"texte": "Une éclipse solaire se produit lorsque...", "reponses": ["La Terre est entre Mars et le Soleil", "La Lune passe entre la Terre et le Soleil", "Le Soleil passe derrière Jupiter", "Une comète cache la Lune"], "correcte": 1},
	{"texte": "Quel type de galaxie est la Voie lactée ?", "reponses": ["Elliptique", "Irrégulière", "Spirale barrée", "Lenticulaire"], "correcte": 2},
	{"texte": "Quelle planète est connue pour sa grande tache rouge ?", "reponses": ["Neptune", "Saturne", "Mercure", "Jupiter"], "correcte": 3},
	{"texte": "Quel instrument observe les astres dans le visible ?", "reponses": ["Un télescope", "Un sismographe", "Un sonar", "Un microscope"], "correcte": 0},
	{"texte": "Que mesure principalement la magnitude apparente ?", "reponses": ["La masse d'une planète", "La luminosité apparente d'un astre", "La distance à Yggdrasil", "La vitesse du vent solaire"], "correcte": 1},
	{"texte": "Quel objet est constitué de glace, de poussière et de roche ?", "reponses": ["Un pulsar", "Un trou noir", "Une comète", "Une naine blanche"], "correcte": 2},
	{"texte": "Quel est le destin probable d'une étoile comme le Soleil ?", "reponses": ["Supernova immédiate", "Trou noir géant", "Planète gazeuse", "Naine blanche"], "correcte": 3},
	{"texte": "Quelle planète bleue est la plus éloignée des huit planètes ?", "reponses": ["Neptune", "Uranus", "Saturne", "Mars"], "correcte": 0},
	{"texte": "Quelle région marque la limite au-delà de laquelle un trou noir ne laisse rien revenir ?", "reponses": ["Le disque solaire", "L'horizon des événements", "La couronne", "La ceinture d'astéroïdes"], "correcte": 1},
	{"texte": "Pourquoi voit-on les étoiles avec un retard ?", "reponses": ["Elles dorment le jour", "Leurs couleurs sont lentes", "Leur lumière met du temps à voyager", "La Lune les reflète"], "correcte": 2},
	{"texte": "Comment s'appelle l'ensemble de milliards d'étoiles lié par la gravité ?", "reponses": ["Une constellation", "Une orbite", "Une atmosphère", "Une galaxie"], "correcte": 3},
	{"texte": "Quel corps céleste orbite souvent entre Mars et Jupiter ?", "reponses": ["Un astéroïde", "Une nébuleuse", "Un pulsar", "Un quasar"], "correcte": 0},
	{"texte": "Quelle planète possède une rotation très lente et rétrograde ?", "reponses": ["Jupiter", "Vénus", "Mars", "Neptune"], "correcte": 1},
	{"texte": "Quel objet extrêmement lumineux peut être alimenté par un trou noir central ?", "reponses": ["Une lune", "Une comète", "Un quasar", "Un météore"], "correcte": 2},
	{"texte": "Quel événement marque la mort explosive d'une étoile massive ?", "reponses": ["Une marée", "Une éclipse", "Une conjonction", "Une supernova"], "correcte": 3},
	{"texte": "Quelle est la forme de la trajectoire d'une planète autour du Soleil ?", "reponses": ["Une ellipse", "Un carré", "Une ligne parfaite", "Un triangle"], "correcte": 0},
	{"texte": "Quel satellite de Jupiter est célèbre pour son océan souterrain ?", "reponses": ["Io", "Europe", "Ganymède", "Callisto"], "correcte": 1},
	{"texte": "Comment appelle-t-on une étoile très dense formée après l'effondrement d'une étoile ?", "reponses": ["Une comète", "Une galaxie", "Une étoile à neutrons", "Une planète rocheuse"], "correcte": 2},
	{"texte": "Quel phénomène peut assombrir temporairement une étoile quand une planète passe devant ?", "reponses": ["Une supernova", "Une aurore", "Une marée", "Un transit"], "correcte": 3},
	{"texte": "Quelle lumière est invisible à l'œil mais utilisée pour observer des nuages froids ?", "reponses": ["Les ondes radio", "La lumière verte", "Les rayons gamma uniquement", "La lumière lunaire"], "correcte": 0},
	{"texte": "Qu'est-ce qu'un amas globulaire ?", "reponses": ["Une seule planète", "Un groupe dense d'étoiles anciennes", "Une queue de comète", "Un trou noir isolé"], "correcte": 1},
	{"texte": "Quel gaz compose majoritairement le Soleil ?", "reponses": ["Oxygène", "Azote", "Hydrogène", "Fer"], "correcte": 2},
	{"texte": "Pourquoi les étoiles scintillent-elles depuis la Terre ?", "reponses": ["Elles changent de taille", "Elles tournent trop vite", "Elles sont faites de glace", "L'atmosphère déforme leur lumière"], "correcte": 3},
	{"texte": "Quel nom porte la frontière où le vent solaire rencontre le milieu interstellaire ?", "reponses": ["L'héliopause", "L'équateur", "La magnétopause lunaire", "Le périhélie"], "correcte": 0},
	{"texte": "Quelle planète a le jour le plus court parmi les huit planètes ?", "reponses": ["Terre", "Jupiter", "Vénus", "Neptune"], "correcte": 1},
	{"texte": "Quel objet peut être le cœur restant d'une étoile après perte de ses couches externes ?", "reponses": ["Un astéroïde", "Une comète", "Une naine blanche", "Une galaxie"], "correcte": 2},
	{"texte": "Quel phénomène décrit l'étirement de la lumière par l'expansion de l'univers ?", "reponses": ["Le bleu solaire", "La réfraction", "La réflexion", "Le décalage vers le rouge cosmologique"], "correcte": 3},
	{"texte": "Que sont les constellations ?", "reponses": ["Des motifs apparents d'étoiles vus depuis la Terre", "Des galaxies miniatures", "Des planètes alignées", "Des trous noirs reliés"], "correcte": 0},
	{"texte": "Quelle mission a posé les premiers humains sur la Lune ?", "reponses": ["Voyager 1", "Apollo 11", "Hubble", "Rosetta"], "correcte": 1},
	{"texte": "Quel est le rôle d'un disque d'accrétion autour d'un trou noir ?", "reponses": ["Refroidir une planète", "Créer une constellation", "Chauffer et faire tourner de la matière attirée", "Bloquer toutes les étoiles"], "correcte": 2},
	{"texte": "Quel objet glacé peut venir du nuage d'Oort ?", "reponses": ["Un pulsar", "Une naine blanche", "Un amas globulaire", "Une comète"], "correcte": 3},
]

var _contenu: VBoxContainer
var _livres: Array = []
var _menu_affiche: bool = true
var _champ_titre: LineEdit
var _zone_texte: TextEdit
var _lbl_statut: Label
var _questions: Array = []
var _index_question: int = 0
var _intelligence_accordee: bool = false

static var _cataloge: Dictionary = {}
static var _cataloge_charge: bool = false


func _ready() -> void:
	_construire()
	visible = false


func _construire() -> void:
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -500.0
	offset_top = -345.0
	offset_right = 500.0
	offset_bottom = 345.0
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
	header.add_child(_label("GRANDE BIBLIOTHÈQUE", 22, JAUNE))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var fermer: Button = _button("Fermer", Vector2(120, 36))
	fermer.pressed.connect(_fermer)
	header.add_child(fermer)
	root.add_child(header)
	_contenu = VBoxContainer.new()
	_contenu.add_theme_constant_override("separation", 8)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(_contenu)
	root.add_child(scroll)
	visible = false


func open() -> void:
	if _contenu == null:
		_construire()
	visible = true
	_charger_livres()
	afficher_menu()


func close() -> void:
	visible = false


## ESC : retour au menu d'abord, puis fermeture. Renvoie true si géré ici.
func esc() -> bool:
	if not _menu_affiche:
		afficher_menu()
		return true
	return false


# ------------------------------------------------------------------ catalogue

static func _charger_catalogue_statique() -> void:
	if _cataloge_charge:
		return
	_cataloge_charge = true
	if not FileAccess.file_exists(LIVRES_PATH):
		push_error("Bibliothèque : livres.json introuvable")
		return
	var file: FileAccess = FileAccess.open(LIVRES_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	_cataloge = parsed


func _charger_livres() -> void:
	_livres = []
	_charger_catalogue_statique()
	var titres: Array = _cataloge.get("titres", [])
	var heros: Array = _cataloge.get("heros", [])
	var lieux: Array = _cataloge.get("lieux", [])
	var objectifs: Array = _cataloge.get("objectifs", [])
	var objets: Array = _cataloge.get("objets_chapitre", [])
	var chapitres: Array = _cataloge.get("chapitres", [])
	var total: int = mini(mini(mini(titres.size(), heros.size()), lieux.size()), objectifs.size())
	for i: int in range(total):
		var pages: Array = []
		for page: int in range(chapitres.size()):
			pages.append(_creer_page(i, page, titres, heros, lieux, objectifs, objets, chapitres))
		var livre: Dictionary = {"titre": str(titres[i]), "pages": pages}
		if i == 0:
			livre["question"] = "Quelle créature est réputée pour voler les objets des aventuriers ?"
			livre["reponses"] = ["Le Zombie", "Le Gobelin", "Le Squelette"]
			livre["bonne"] = 1
		elif i == 1:
			livre["question"] = "Quelle tactique les gobelins privilégient-ils ?"
			livre["reponses"] = ["Les embuscades", "Les duels d'honneur", "La magie de soin"]
			livre["bonne"] = 0
		elif i == 2:
			livre["question"] = "Quelle qualité aide à repérer les dangers d'un étage ?"
			livre["reponses"] = ["La perception", "La chance", "La vitesse"]
			livre["bonne"] = 0
		else:
			livre["question"] = "Quel objectif guide " + str(heros[i]) + " dans cette histoire ?"
			livre["reponses"] = ["Quitter la Tour sans regarder derrière soi", str(objectifs[i]), "Construire une boutique au village"]
			livre["bonne"] = 1
		_livres.append(livre)
	# livres écrits par le joueur
	for ecrit: Variant in Profile.get_livres_ecrits():
		var livre: Dictionary = ecrit
		_livres.append({
			"titre": str(livre.get("titre", "Sans titre")),
			"pages": livre.get("pages", []),
			"question": str(livre.get("question", "")),
			"reponses": [],
			"bonne": -1,
			"ecrit": true,
		})


func _creer_page(index_livre: int, index_page: int, titres: Array, heros: Array, lieux: Array,
		objectifs: Array, objets: Array, chapitres: Array) -> String:
	var heros_livre: String = str(heros[index_livre])
	var lieu: String = str(lieux[index_livre])
	var lieu_secondaire: String = str(lieux[(index_livre + 11) % titres.size()])
	var compagnon: String = str(heros[(index_livre + 17) % titres.size()])
	var rival: String = str(heros[(index_livre + 33) % titres.size()])
	var objectif: String = str(objectifs[index_livre])
	var titre: String = str(titres[index_livre])
	var objet: String = str(objets[(index_livre + index_page) % objets.size()])
	var corps: Array = chapitres[index_page]
	var lignes: Array = ["Chapitre " + str(index_page + 1) + " — " + titre]
	for ligne: Variant in corps:
		lignes.append(_remplacer_tokens(str(ligne), heros_livre, lieu, lieu_secondaire, compagnon, rival, objectif, objet, titre))
	return "\n".join(lignes)


## Même ordre de remplacement que le Java d'origine (y compris ses quirks).
func _remplacer_tokens(ligne: String, heros: String, lieu: String, lieu_secondaire: String,
		compagnon: String, rival: String, objectif: String, objet: String, titre: String) -> String:
	var out: String = ligne
	out = out.replace("{OBJ}", objet)
	out = out.replace("{L2}", lieu_secondaire)
	out = out.replace("{H}", heros)
	out = out.replace("{L}", lieu)
	out = out.replace("{C}", compagnon)
	out = out.replace("{R}", rival)
	out = out.replace("{O}", objectif)
	out = out.replace("{T}", titre)
	return out


# ------------------------------------------------------------------ navigation

func _vider_contenu() -> void:
	for child: Node in _contenu.get_children():
		_contenu.remove_child(child)
		child.queue_free()


func afficher_menu() -> void:
	_menu_affiche = true
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label("Bibliothèque d'Astrid", 26, JAUNE))
	boite.add_child(_label("Que souhaitez-vous faire ?", 15, COULEUR_TEXTE))
	var options: Array = [
		{"texte": "1. Choisir un livre", "action": afficher_livres},
		{"texte": "2. Faire un quiz", "action": demarrer_quiz},
		{"texte": "3. Écrire un livre", "action": afficher_ecriture},
		{"texte": "4. Consulter le codex", "action": _ouvrir_codex},
		{"texte": "5. Consulter son horoscope", "action": afficher_horoscope},
		{"texte": "6. Revenir en arrière", "action": _fermer},
	]
	for option: Dictionary in options:
		var btn: Button = _button(str(option["texte"]), Vector2(440, 44))
		btn.pressed.connect(option["action"])
		boite.add_child(btn)
	_contenu.add_child(boite)


func afficher_livres() -> void:
	_menu_affiche = false
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label("Choisir un livre", 24, JAUNE))
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 10)
	grille.add_theme_constant_override("v_separation", 4)
	for i: int in range(_livres.size()):
		var livre: Dictionary = _livres[i]
		var btn: Button = _button(str(i + 1) + ". " + str(livre["titre"]), Vector2(430, 34))
		btn.pressed.connect(_afficher_livre.bind(i, 0))
		grille.add_child(btn)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(900, 400)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(grille)
	boite.add_child(scroll)
	var retour: Button = _button("Retour", Vector2(140, 36))
	retour.pressed.connect(afficher_menu)
	boite.add_child(retour)
	_contenu.add_child(boite)


func _afficher_livre(index_livre: int, index_page: int) -> void:
	_menu_affiche = false
	var livre: Dictionary = _livres[index_livre]
	var pages: Array = livre.get("pages", [])
	var page: int = clampi(index_page, 0, maxi(0, pages.size() - 1))
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label(str(livre["titre"]), 22, JAUNE))
	var zone_texte := ScrollContainer.new()
	zone_texte.custom_minimum_size = Vector2(920, 360)
	var txt := Label.new()
	txt.text = str(pages[page]) if pages.size() > 0 else ""
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_theme_font_size_override("font_size", 15)
	txt.add_theme_color_override("font_color", COULEUR_TEXTE)
	txt.custom_minimum_size = Vector2(900, 0)
	zone_texte.add_child(txt)
	boite.add_child(zone_texte)
	boite.add_child(_label("Page " + str(page + 1) + " / " + str(pages.size()), 13, GRIS))
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 10)
	if page > 0:
		var precedent: Button = _button("Page précédente", Vector2(180, 36))
		precedent.pressed.connect(_afficher_livre.bind(index_livre, page - 1))
		nav.add_child(precedent)
	if page < pages.size() - 1:
		var suivant: Button = _button("Tourner la page", Vector2(180, 36))
		suivant.pressed.connect(_afficher_livre.bind(index_livre, page + 1))
		nav.add_child(suivant)
	var retour: Button = _button("Retour aux ouvrages", Vector2(200, 36))
	retour.pressed.connect(afficher_livres)
	nav.add_child(retour)
	boite.add_child(nav)
	_contenu.add_child(boite)


# ------------------------------------------------------------------ quiz

func demarrer_quiz() -> void:
	_questions = QUESTIONS.duplicate(true)
	_questions.shuffle()
	_index_question = 0
	_intelligence_accordee = false
	afficher_question()


func afficher_question() -> void:
	_menu_affiche = false
	_vider_contenu()
	var question: Dictionary = _questions[_index_question]
	var boite := _boite()
	boite.add_child(_label("QUIZ ASTRONOMIQUE — Question " + str(_index_question + 1) + "/" + str(_questions.size()), 22, JAUNE))
	var gauche := VBoxContainer.new()
	gauche.add_theme_constant_override("separation", 6)
	var txt_question := Label.new()
	txt_question.text = str(question["texte"])
	txt_question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt_question.custom_minimum_size = Vector2(620, 0)
	txt_question.add_theme_font_size_override("font_size", 16)
	txt_question.add_theme_color_override("font_color", COULEUR_TEXTE)
	gauche.add_child(txt_question)
	var reponses: Array = question["reponses"]
	for i: int in range(reponses.size()):
		var btn: Button = _button(LETTRES[i] + ". " + str(reponses[i]), Vector2(620, 40))
		btn.pressed.connect(_resultat_quiz.bind(i, int(question["correcte"])))
		gauche.add_child(btn)
	var quitter: Button = _button("Quitter le quiz", Vector2(200, 36))
	quitter.pressed.connect(afficher_menu)
	gauche.add_child(quitter)
	var echelle := VBoxContainer.new()
	echelle.add_theme_constant_override("separation", 2)
	echelle.add_child(_label("ÉCHELLE DES GAINS", 14, COULEUR_TEXTE))
	for i: int in range(_questions.size() - 1, -1, -1):
		var couleur: Color = JAUNE if i == _index_question else COULEUR_TEXTE
		echelle.add_child(_label(str(i + 1) + ". " + str((i + 1) * 10) + " XP", 12, couleur))
	var scroll_echelle := ScrollContainer.new()
	scroll_echelle.custom_minimum_size = Vector2(210, 430)
	scroll_echelle.add_child(echelle)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 16)
	ligne.add_child(gauche)
	ligne.add_child(scroll_echelle)
	boite.add_child(ligne)
	_contenu.add_child(boite)


func _resultat_quiz(reponse: int, correcte: int) -> void:
	var gagne: bool = reponse == correcte
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label("Bonne réponse !" if gagne else "Réponse incorrecte", 24, JAUNE))
	var message: String
	if gagne:
		message = "Vous remportez 10 XP."
		Profile.add_xp(10)
		if not _intelligence_accordee and _index_question + 1 >= 10:
			Profile.add_intelligence(1)
			_intelligence_accordee = true
			message += " (+1 en Intelligence !)"
	else:
		message = "La bonne réponse était " + LETTRES[correcte] + "."
	var lbl := Label.new()
	lbl.text = message
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(560, 0)
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", COULEUR_TEXTE)
	boite.add_child(lbl)
	if _index_question == _questions.size() - 1 or not gagne:
		var terminer: Button = _button("Terminer le quiz", Vector2(220, 38))
		terminer.pressed.connect(afficher_menu)
		boite.add_child(terminer)
	else:
		var suivant: Button = _button("Question suivante", Vector2(220, 38))
		suivant.pressed.connect(_question_suivante)
		boite.add_child(suivant)
	_contenu.add_child(boite)


func _question_suivante() -> void:
	_index_question += 1
	afficher_question()


# ------------------------------------------------------------------ écriture

func afficher_ecriture() -> void:
	_menu_affiche = false
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label("Écrire un livre", 24, JAUNE))
	_champ_titre = LineEdit.new()
	_champ_titre.placeholder_text = "Titre de votre livre"
	_champ_titre.custom_minimum_size = Vector2(620, 36)
	boite.add_child(_champ_titre)
	_zone_texte = TextEdit.new()
	_zone_texte.placeholder_text = "Écrivez votre histoire, vos recherches ou vos souvenirs..."
	_zone_texte.custom_minimum_size = Vector2(620, 240)
	_zone_texte.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	boite.add_child(_zone_texte)
	var publier: Button = _button("Publier le livre", Vector2(240, 40))
	publier.pressed.connect(_publier_livre)
	boite.add_child(publier)
	_lbl_statut = _label("", 14, COULEUR_TEXTE)
	boite.add_child(_lbl_statut)
	var retour: Button = _button("Retour", Vector2(140, 36))
	retour.pressed.connect(afficher_menu)
	boite.add_child(retour)
	_contenu.add_child(boite)


func _publier_livre() -> void:
	var titre: String = _champ_titre.text.strip_edges()
	var corps: String = _zone_texte.text.strip_edges()
	if titre.is_empty() or corps.is_empty():
		_lbl_statut.text = "Le titre et le contenu sont nécessaires."
		return
	var pages: Array = [
		corps,
		"Votre ouvrage rejoint les rayonnages de la bibliothèque.",
		"Les lecteurs vous remercient pour ce partage.",
	]
	Profile.add_livre_ecrit(titre, pages, "Quel est le titre de cet ouvrage ?")
	Profile.add_xp(10)
	_lbl_statut.text = "Votre livre a été publié et sauvegardé dans la bibliothèque."
	_champ_titre.text = ""
	_zone_texte.text = ""


# ------------------------------------------------------------------ horoscope

func afficher_horoscope() -> void:
	_menu_affiche = false
	var consultation: int = Profile.enregistrer_consultation_horoscope()
	Profile.add_reputation("Le Conclave des Etoiles", 10)
	_vider_contenu()
	var boite := _boite()
	boite.add_child(_label("Horoscope du jour", 24, JAUNE))
	boite.add_child(_label("Consultation n°" + str(consultation) + " • +10 réputation auprès du Conclave des Etoiles", 14, COULEUR_TEXTE))
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 10)
	grille.add_theme_constant_override("v_separation", 8)
	var base: int = maxi(0, consultation - 1)
	for i: int in range(SIGNES.size()):
		var carte := PanelContainer.new()
		carte.custom_minimum_size = Vector2(440, 0)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.086, 0.110, 0.157, 1.0)
		sb.border_color = Color(0.427, 0.357, 0.710, 1.0)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 10.0
		sb.content_margin_right = 10.0
		sb.content_margin_top = 8.0
		sb.content_margin_bottom = 8.0
		carte.add_theme_stylebox_override("panel", sb)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		carte.add_child(box)
		box.add_child(_label(SIGNES[i], 16, JAUNE))
		var h: int = (base + i * 7) % HOROSCOPES.size()
		var texte_horoscope: String = str(HOROSCOPES[h]) + " Pour " + SIGNES[i] + ", la constellation met l'accent sur votre détermination."
		var lbl := Label.new()
		lbl.text = texte_horoscope
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(410, 0)
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", COULEUR_TEXTE)
		box.add_child(lbl)
		grille.add_child(carte)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(920, 400)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(grille)
	boite.add_child(scroll)
	var retour: Button = _button("Retour", Vector2(140, 36))
	retour.pressed.connect(afficher_menu)
	boite.add_child(retour)
	_contenu.add_child(boite)


# ------------------------------------------------------------------ codex

func _ouvrir_codex() -> void:
	var script: Script = load(CODEX_SCRIPT)
	if script == null:
		return
	var panel: Panel = script.new()
	panel.retour_callback = Callable(self, "_retour_du_codex")
	Buildings.open_overlay(panel)


func _retour_du_codex() -> void:
	afficher_menu()


func _fermer() -> void:
	Buildings.close_all()


# ------------------------------------------------------------------ helpers

func _boite() -> PanelContainer:
	var boite := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = FOND_BOITE
	sb.border_color = BORDURE_BOITE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 18.0
	sb.content_margin_right = 18.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 14.0
	boite.add_theme_stylebox_override("panel", sb)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	boite.add_child(box)
	return boite


func _build_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.12, 0.98)
	sb.border_color = BORDURE_BOITE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	add_theme_stylebox_override("panel", sb)


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, min_size: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.20, 1.0)
	sb.border_color = BORDURE_BOITE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", COULEUR_TEXTE)
	btn.add_theme_color_override("font_hover_color", JAUNE)
	btn.add_theme_font_size_override("font_size", 15)
	return btn
