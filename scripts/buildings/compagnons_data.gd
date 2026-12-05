extends RefCounted
class_name CompagnonsData

# Port de CatalogueCompagnons.java : les 50 compagnons du catalogue
# (id, nom, rarete, element, role, sprite, pv/atk/def/vit de base,
# competence, description, cooldown). Portraits : assets/resources/Compagnon/{rarete}/.

const COMPAGNONS: Array = [
	{"id": "c_marc", "nom": "Marc le Conscrit", "rarete": "C", "element": "Terre", "role": "Attaquant", "sprite": "/Compagnon/C/lot1_01_marc_conscript.png", "competence": "Coup d'Estoc", "desc": "Frappe la cible avec vigueur.", "pv": 90, "atk": 22, "def": 14, "vit": 85, "cooldown": 2},
	{"id": "c_elia", "nom": "Elia des Bois", "rarete": "C", "element": "Vent", "role": "Rôdeur", "sprite": "/Compagnon/C/lot1_02_elia_bois.png", "competence": "Flèche Sylvestre", "desc": "Tire une flèche rapide.", "pv": 80, "atk": 25, "def": 11, "vit": 92, "cooldown": 2},
	{"id": "c_leo", "nom": "Léo l'Étincelle", "rarete": "C", "element": "Feu", "role": "Mage", "sprite": "/Compagnon/C/lot1_03_leo_etincelle.png", "competence": "Petite Flamme", "desc": "Projette une gerbe d'étincelles.", "pv": 75, "atk": 27, "def": 10, "vit": 88, "cooldown": 2},
	{"id": "c_jax", "nom": "Jax le Rapide", "rarete": "C", "element": "Vent", "role": "Assassin", "sprite": "/Compagnon/C/lot1_04_jax_rapide.png", "competence": "Foulée Furtive", "desc": "Attaque avec vélocité.", "pv": 78, "atk": 24, "def": 12, "vit": 100, "cooldown": 2},
	{"id": "c_anna", "nom": "Anna la Dévote", "rarete": "C", "element": "Lumière", "role": "Soigneur", "sprite": "/Compagnon/C/lot1_05_anna_devote.png", "competence": "Prière Réconfortante", "desc": "Soigne un allié blessé.", "pv": 95, "atk": 16, "def": 16, "vit": 80, "cooldown": 3},
	{"id": "c_barnabe", "nom": "Barnabé le Garde", "rarete": "C", "element": "Terre", "role": "Défenseur", "sprite": "/Compagnon/C/lot1_06_barnabe.png", "competence": "Coup de Pavois", "desc": "Heurte l'ennemi avec son bouclier.", "pv": 110, "atk": 18, "def": 20, "vit": 75, "cooldown": 3},
	{"id": "uc_thomas", "nom": "Frère Thomas", "rarete": "UC", "element": "Lumière", "role": "Soutien", "sprite": "/Compagnon/UC/lot1_07_brother_thomas.png", "competence": "Cantique d'Aura", "desc": "Apaise les blessures des alliés.", "pv": 120, "atk": 25, "def": 22, "vit": 85, "cooldown": 3},
	{"id": "uc_pierre", "nom": "Pierre le Vigilant", "rarete": "UC", "element": "Terre", "role": "Défenseur", "sprite": "/Compagnon/UC/lot1_08_pierre_vigilant.png", "competence": "Garde Solide", "desc": "Augmente sa résistance et frappe l'ennemi.", "pv": 140, "atk": 26, "def": 28, "vit": 80, "cooldown": 3},
	{"id": "uc_boris", "nom": "Capitaine Boris", "rarete": "UC", "element": "Feu", "role": "Attaquant", "sprite": "/Compagnon/UC/lot1_09_capitaine_boris.png", "competence": "Ralliement Brutal", "desc": "Frappe de taille infligeant de lourds dégâts.", "pv": 130, "atk": 35, "def": 22, "vit": 90, "cooldown": 2},
	{"id": "uc_kaelen", "nom": "Kaelen des Ombres", "rarete": "UC", "element": "Ténèbres", "role": "Assassin", "sprite": "/Compagnon/UC/lot1_10_kaelen_ombres.png", "competence": "Dague Obscure", "desc": "Attaque sournoise infligeant des dégâts accrus.", "pv": 115, "atk": 38, "def": 18, "vit": 102, "cooldown": 2},
	{"id": "uc_ignis", "nom": "Ignis Mineur", "rarete": "UC", "element": "Feu", "role": "Mage", "sprite": "/Compagnon/UC/lot2_11_ignis.png", "competence": "Boule Incandescente", "desc": "Lance une sphère de braises brûlantes.", "pv": 110, "atk": 40, "def": 16, "vit": 94, "cooldown": 2},
	{"id": "uc_erik", "nom": "Erik le Hacheur", "rarete": "UC", "element": "Terre", "role": "Berserker", "sprite": "/Compagnon/UC/lot2_12_erik_hacheur.png", "competence": "Fente Sauvage", "desc": "Abat sa hache avec rage.", "pv": 145, "atk": 36, "def": 20, "vit": 84, "cooldown": 2},
	{"id": "uc_lyra", "nom": "Lyra de la Rosée", "rarete": "UC", "element": "Eau", "role": "Soigneur", "sprite": "/Compagnon/UC/lot2_13_lyra_rosee.png", "competence": "Vague Régénérante", "desc": "Restaure les PV des alliés blessés.", "pv": 125, "atk": 24, "def": 24, "vit": 88, "cooldown": 3},
	{"id": "uc_samir", "nom": "Samir des Dunes", "rarete": "UC", "element": "Vent", "role": "Rôdeur", "sprite": "/Compagnon/UC/lot2_14_samir_dunes.png", "competence": "Lame du Sirocco", "desc": "Attaque tourbillonnante du désert.", "pv": 120, "atk": 34, "def": 20, "vit": 98, "cooldown": 2},
	{"id": "uc_fizzle", "nom": "Fizzle l'Illusionniste", "rarete": "UC", "element": "Feu", "role": "Soutien", "sprite": "/Compagnon/UC/lot2_15_fizzle.png", "competence": "Feu Follet", "desc": "Perturbe l'ennemi et lui inflige des brûlures.", "pv": 115, "atk": 30, "def": 22, "vit": 96, "cooldown": 3},
	{"id": "r_garreth", "nom": "Sir Garreth", "rarete": "R", "element": "Lumière", "role": "Chevalier", "sprite": "/Compagnon/R/lot2_16_sir_garreth.png", "competence": "Lame Sacrée", "desc": "Frappe sanctifiée renforcée par la foi.", "pv": 170, "atk": 48, "def": 35, "vit": 90, "cooldown": 2},
	{"id": "r_freya", "nom": "Freya des Glaces", "rarete": "R", "element": "Eau", "role": "Mage", "sprite": "/Compagnon/R/lot2_17_freya_glaces.png", "competence": "Éclat de Givre", "desc": "Projette des lances de glace acérées.", "pv": 155, "atk": 52, "def": 28, "vit": 92, "cooldown": 2},
	{"id": "r_dorian", "nom": "Dorian le Barde", "rarete": "R", "element": "Vent", "role": "Soutien", "sprite": "/Compagnon/R/lot2_18_dorian_barde.png", "competence": "Ode à l'Héroïsme", "desc": "Motive l'équipe et augmente les dégâts.", "pv": 160, "atk": 42, "def": 30, "vit": 98, "cooldown": 3},
	{"id": "r_shadow", "nom": "Shadow du Voile", "rarete": "R", "element": "Ténèbres", "role": "Assassin", "sprite": "/Compagnon/R/lot2_19_shadow_voile.png", "competence": "Entaille Nocturne", "desc": "Fauche sa cible depuis les ombres.", "pv": 150, "atk": 56, "def": 26, "vit": 108, "cooldown": 2},
	{"id": "r_oren", "nom": "Oren de la Canopée", "rarete": "R", "element": "Terre", "role": "Rôdeur", "sprite": "/Compagnon/R/lot2_20_oren_canopee.png", "competence": "Tir d'Épines", "desc": "Salves de flèches végétales perçantes.", "pv": 165, "atk": 46, "def": 32, "vit": 95, "cooldown": 2},
	{"id": "r_terran", "nom": "Terran le Protecteur", "rarete": "R", "element": "Terre", "role": "Défenseur", "sprite": "/Compagnon/R/lot3_21_terran.png", "competence": "Bastion Terrestre", "desc": "Absorbe les chocs et écrase l'ennemi.", "pv": 200, "atk": 40, "def": 42, "vit": 82, "cooldown": 3},
	{"id": "sr_kenshin", "nom": "Kenshin le Vagabond", "rarete": "SR", "element": "Vent", "role": "Samouraï", "sprite": "/Compagnon/SR/lot3_22_kenshin.png", "competence": "Frappe Éclair Iai", "desc": "Dégaine à la vitesse de l'éclair pour trancher la cible.", "pv": 210, "atk": 72, "def": 40, "vit": 112, "cooldown": 2},
	{"id": "sr_selene", "nom": "Sélène Astrale", "rarete": "SR", "element": "Lumière", "role": "Soigneur", "sprite": "/Compagnon/SR/lot3_23_selene.png", "competence": "Bénédiction Lunaire", "desc": "Grande aura lumineuse soignant l'ensemble de l'escouade.", "pv": 230, "atk": 55, "def": 48, "vit": 98, "cooldown": 3},
	{"id": "sr_malakor", "nom": "Malakor le Maudit", "rarete": "SR", "element": "Ténèbres", "role": "Mage", "sprite": "/Compagnon/SR/lot3_24_malakor.png", "competence": "Drain d'Âme", "desc": "Aspire l'essence vitale de la cible pour se soigner.", "pv": 205, "atk": 76, "def": 36, "vit": 100, "cooldown": 2},
	{"id": "sr_brynhildr", "nom": "Brynhildr la Valkyrie", "rarete": "SR", "element": "Feu", "role": "Attaquant", "sprite": "/Compagnon/SR/lot3_25_brynhildr.png", "competence": "Pique Flamboyante", "desc": "Transperce l'adversaire dans une gerbe de flammes.", "pv": 225, "atk": 74, "def": 44, "vit": 104, "cooldown": 2},
	{"id": "sr_valerius", "nom": "Valerius le Pur", "rarete": "SR", "element": "Lumière", "role": "Paladin", "sprite": "/Compagnon/SR/lot3_26_valerius.png", "competence": "Jugement Éclatant", "desc": "Délivre un châtiment étourdissant au nom de la lumière.", "pv": 250, "atk": 60, "def": 54, "vit": 94, "cooldown": 3},
	{"id": "sr_zog", "nom": "Zog le Ravageur", "rarete": "SR", "element": "Terre", "role": "Tyran", "sprite": "/Compagnon/SR/lot3_27_zog.png", "competence": "Massacre Brutal", "desc": "Pilonne le sol et écrase violemment la cible.", "pv": 260, "atk": 68, "def": 50, "vit": 88, "cooldown": 2},
	{"id": "ssr_ignar", "nom": "Ignar Drako", "rarete": "SSR", "element": "Feu", "role": "Dragonnier", "sprite": "/Compagnon/SSR/lot3_28_ignar_drako.png", "competence": "Souffle Draconique", "desc": "Invoque un torrent de flammes draconiques dévastateur.", "pv": 290, "atk": 105, "def": 60, "vit": 106, "cooldown": 3},
	{"id": "ssr_solarius", "nom": "Lord Solarius", "rarete": "SSR", "element": "Lumière", "role": "Seigneur", "sprite": "/Compagnon/SSR/lot3_29_lord_solarius.png", "competence": "Éclat du Zénith", "desc": "Aveugle et désintègre les ennemis sous un rayon solaire pur.", "pv": 300, "atk": 100, "def": 65, "vit": 102, "cooldown": 3},
	{"id": "ssr_vaelen", "nom": "Vaelen l'Archimage", "rarete": "SSR", "element": "Eau", "role": "Archimage", "sprite": "/Compagnon/SSR/lot3_30_vaelen.png", "competence": "Maelström Glacial", "desc": "Déchaîne un tourbillon d'eau et de glace tranchante.", "pv": 280, "atk": 110, "def": 55, "vit": 108, "cooldown": 3},
	{"id": "ssr_carmilla", "nom": "Carmilla la Comtesse", "rarete": "SSR", "element": "Ténèbres", "role": "Vampire", "sprite": "/Compagnon/SSR/lot4_31_carmilla.png", "competence": "Moisson Écarlate", "desc": "Attaque fatale qui draine la vie de la cible.", "pv": 275, "atk": 115, "def": 52, "vit": 114, "cooldown": 2},
	{"id": "ssr_kurogane", "nom": "Kurogane le Maître Lame", "rarete": "SSR", "element": "Terre", "role": "Guerrier", "sprite": "/Compagnon/SSR/lot4_32_kurogane.png", "competence": "Tranchant Inébranlable", "desc": "Frappe sismique capable de pourfendre l'acier.", "pv": 310, "atk": 98, "def": 70, "vit": 99, "cooldown": 2},
	{"id": "ssrp_gabriel", "nom": "Archange Gabriel", "rarete": "SSR+", "element": "Lumière", "role": "Divin", "sprite": "/Compagnon/SSR+/lot4_33_gabriel.png", "competence": "Colère des Cieux", "desc": "Fait s'abattre la foudre divine sur la horde ennemie.", "pv": 350, "atk": 125, "def": 75, "vit": 110, "cooldown": 3},
	{"id": "ssrp_azazel", "nom": "Azazel le Déchu", "rarete": "SSR+", "element": "Ténèbres", "role": "Démon", "sprite": "/Compagnon/SSR+/lot4_34_azazel.png", "competence": "Apocalypse Démoniaque", "desc": "Consume l'âme des adversaires dans un feu noir.", "pv": 340, "atk": 135, "def": 70, "vit": 115, "cooldown": 3},
	{"id": "ssrp_leviathan", "nom": "Léviathan des Abysses", "rarete": "SSR+", "element": "Eau", "role": "Bête Mythique", "sprite": "/Compagnon/SSR+/lot4_35_leviathan.png", "competence": "Tsunami Primordial", "desc": "Submerge le champ de bataille sous une vague gigantesque.", "pv": 380, "atk": 120, "def": 80, "vit": 104, "cooldown": 3},
	{"id": "ssrp_voidrunner", "nom": "Voidrunner Kassa", "rarete": "SSR+", "element": "Ténèbres", "role": "Spectre", "sprite": "/Compagnon/SSR+/lot4_36_voidrunner_kassa.png", "competence": "Déchirure du Néant", "desc": "Disparaît dans la faille et réapparaît pour achever sa proie.", "pv": 330, "atk": 140, "def": 68, "vit": 122, "cooldown": 2},
	{"id": "l_chronos", "nom": "Chronos le Maître du Temps", "rarete": "L", "element": "Lumière", "role": "Chronomancien", "sprite": "/Compagnon/L/lot4_37_chronos.png", "competence": "Distorsion Temporelle", "desc": "Manipule le temps pour infliger de gigantesques dégâts.", "pv": 400, "atk": 145, "def": 85, "vit": 128, "cooldown": 3},
	{"id": "l_huanglong", "nom": "Huang Long l'Empereur", "rarete": "L", "element": "Terre", "role": "Dragon Divin", "sprite": "/Compagnon/L/lot4_38_huang_long.png", "competence": "Griffe Impériale", "desc": "La puissance des anciens dragons terrestres anéantit la cible.", "pv": 430, "atk": 140, "def": 95, "vit": 110, "cooldown": 3},
	{"id": "l_ignis_eternal", "nom": "Ignis Eternal", "rarete": "L", "element": "Feu", "role": "Élément Primordial", "sprite": "/Compagnon/L/lot4_39_ignis_eternal.png", "competence": "Supernova Ardente", "desc": "Une explosion thermique totale purifiant le champ de bataille.", "pv": 390, "atk": 155, "def": 80, "vit": 118, "cooldown": 3},
	{"id": "l_astraea", "nom": "Astraea la Juge Stellaire", "rarete": "L", "element": "Lumière", "role": "Justicière", "sprite": "/Compagnon/L/lot4_40_astraea.png", "competence": "Verdict Stellaire", "desc": "Rend la justice cosmique sur les créatures impies.", "pv": 420, "atk": 142, "def": 90, "vit": 116, "cooldown": 3},
	{"id": "sl_behemoth", "nom": "Béhémoth Ancien", "rarete": "SL", "element": "Terre", "role": "Titan", "sprite": "/Compagnon/SL/lot5_41_behemoth.png", "competence": "Cataclysme Millénaire", "desc": "Écrase la terre d'un pas sismique réduisant tout en poussière.", "pv": 480, "atk": 160, "def": 105, "vit": 105, "cooldown": 3},
	{"id": "sl_lilith", "nom": "Lilith l'Enchanteresse", "rarete": "SL", "element": "Ténèbres", "role": "Reine Démoniaque", "sprite": "/Compagnon/SL/lot5_42_lilith.png", "competence": "Séduction Mortelle", "desc": "Envoûte les âmes des cibles avant de les consumer.", "pv": 440, "atk": 175, "def": 90, "vit": 126, "cooldown": 3},
	{"id": "sl_thanatos", "nom": "Thanatos le Faucheur", "rarete": "SL", "element": "Ténèbres", "role": "Mort", "sprite": "/Compagnon/SL/lot5_43_thanatos.png", "competence": "Sentence Définitive", "desc": "Fauche instantanément l'énergie vitale avec sa faux astrale.", "pv": 450, "atk": 180, "def": 88, "vit": 124, "cooldown": 3},
	{"id": "ssl_singularity", "nom": "Singularity", "rarete": "SSL", "element": "Ténèbres", "role": "Singularité", "sprite": "/Compagnon/SSL/lot5_44_singularity.png", "competence": "Horizon Absolu", "desc": "Aspire la matière et la densité des cibles dans un trou noir.", "pv": 520, "atk": 195, "def": 110, "vit": 130, "cooldown": 3},
	{"id": "ssl_zerox", "nom": "Zerox le Spectre", "rarete": "SSL", "element": "Vent", "role": "Cybernétique", "sprite": "/Compagnon/SSL/lot5_45_zerox.png", "competence": "Pulsion Cybernétique", "desc": "Frappes hyper-vitesse d'une précision microscopique.", "pv": 490, "atk": 205, "def": 100, "vit": 140, "cooldown": 2},
	{"id": "ssl_graviton", "nom": "Graviton le Colosse", "rarete": "SSL", "element": "Terre", "role": "Gravitation", "sprite": "/Compagnon/SSL/lot5_46_graviton.png", "competence": "Inversion Gravitationnelle", "desc": "Écrase les ennemis sous une gravité décuplée.", "pv": 550, "atk": 190, "def": 120, "vit": 112, "cooldown": 3},
	{"id": "sslp_orion", "nom": "Orion le Chasseur Stellaire", "rarete": "SSL+", "element": "Feu", "role": "Constellation", "sprite": "/Compagnon/SSL+/lot5_47_orion.png", "competence": "Flèche de Supernova", "desc": "Tire une flèche enflammée forgée dans le cœur des étoiles.", "pv": 580, "atk": 225, "def": 125, "vit": 138, "cooldown": 3},
	{"id": "sslp_andromeda", "nom": "Andromeda Galactique", "rarete": "SSL+", "element": "Eau", "role": "Galaxie", "sprite": "/Compagnon/SSL+/lot5_48_andromeda.png", "competence": "Spirale de la Nébuleuse", "desc": "Libère la danse des constellations pour écraser la horde.", "pv": 600, "atk": 220, "def": 130, "vit": 132, "cooldown": 3},
	{"id": "ur_deus_ex", "nom": "Deus Ex Aethelgard", "rarete": "UR", "element": "Lumière", "role": "Divinité Primordiale", "sprite": "/Compagnon/UR/lot5_49_deus_ex_aethelgard.png", "competence": "Genèse Primordiale", "desc": "Châtiment absolu dissolvant toute entité corrompue.", "pv": 700, "atk": 260, "def": 160, "vit": 145, "cooldown": 3},
	{"id": "ex_core", "nom": "Original Core", "rarete": "EX", "element": "Chaos", "role": "Noyau Originel", "sprite": "/Compagnon/EX/lot5_50_original_core.png", "competence": "Onde de l'Antigravité", "desc": "Libère l'énergie originelle de la tour dans une déflagration cosmique.", "pv": 800, "atk": 300, "def": 180, "vit": 160, "cooldown": 3},
]

const SIGLES: Array = ["C", "UC", "R", "SR", "SSR", "SSR+", "L", "SL", "SSL", "SSL+", "UR", "EX"]


static func all() -> Array:
	return COMPAGNONS


static func get_compagnon(id: String) -> Dictionary:
	for c: Dictionary in COMPAGNONS:
		if str(c.get("id", "")) == id:
			return c
	return {}


static func par_rarete(sigle: String) -> Array:
	var out: Array = []
	for c: Dictionary in COMPAGNONS:
		if str(c.get("rarete", "")) == sigle:
			out.append(c)
	return out


## Base stats d'une rareté (port de Compagnon.getBaseStats).
static func base_stats(sigle: String) -> int:
	match sigle:
		"EX": return 180
		"UR": return 150
		"SSL+": return 140
		"SSL": return 130
		"SL": return 110
		"L": return 100
		"SSR+": return 90
		"SSR": return 80
		"SR": return 60
		"R": return 45
		"UC": return 30
		"C": return 20
		_: return 15


## Port du tirage inédit (Familier.creerFamilierInedit / InvocationCompagnons) :
## raretés triées par distance ordinale à la cible (stabilité : ordinale inférieure
## d'abord, comme le sort stable de Java), premier pool avec un modèle non possédé.
static func tirer_inedit(sigle_cible: String, possedes_noms: Array, rng: RandomNumberGenerator) -> Dictionary:
	var centre: int = SIGLES.find(sigle_cible)
	if centre < 0:
		centre = 0
	for distance: int in range(SIGLES.size()):
		var candidats: Array = []
		var plus_pres: int = centre - distance
		var plus_loin: int = centre + distance
		if plus_pres >= 0:
			candidats.append(SIGLES[plus_pres])
		if distance > 0 and plus_loin < SIGLES.size():
			candidats.append(SIGLES[plus_loin])
		for sigle: String in candidats:
			var disponibles: Array = []
			for c: Dictionary in par_rarete(sigle):
				if not possedes_noms.has(str(c.get("nom", ""))):
					disponibles.append(c)
			if disponibles.size() > 0:
				return disponibles[rng.randi_range(0, disponibles.size() - 1)]
	return {}


static func sprite_path(sprite: String) -> String:
	return "res://assets/resources" + str(sprite)


static func couleur(sigle: String) -> Color:
	var ItemsCatalogScript := preload("res://scripts/items_catalog.gd")
	return ItemsCatalogScript.rarete_couleur(sigle)


static func nom_rarete(sigle: String) -> String:
	var ItemsCatalogScript := preload("res://scripts/items_catalog.gd")
	return ItemsCatalogScript.rarete_nom(sigle)
