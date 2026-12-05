extends RefCounted
class_name Profile

## État persistant du joueur (hors or/inventaire gérés par Wallet) :
## XP, intelligence, réputation des factions, coffre de la banque, académie,
## bourse, records, succès, bestiaire, titres du Panthéon.
## Sauvegarde dans user://profile.json.

const SAVE_PATH := "user://profile.json"

const DEFAULT := {
	"xp": 0,
	"intelligence": 0,
	"reputation": {},
	"consultations_horoscope": 0,
	"livres_ecrits": [],
	"coffre": {},
	"banque_or": 0,
	"academie": {},
	"formation": "",
	"placements": [],
	"dette_secours": 0,
	"record_tour_infinie": 0,
	"record_tour_defis": 0,
	"palier_defis": 0,
	"succes": {},
	"stats": {},
	"creatures_decouvertes": [],
	"kills": {},
	"jetons_pantheon": 0,
	"succes_debloques": [],
	"titres": ["Novice"],
	"titre_actif": "Novice",
	"cadres_nom": ["Cadre d'ardoise"],
	"cadre_nom_actif": "Cadre d'ardoise",
	"bordures_portrait": ["Liseré cuivre"],
	"bordure_portrait_active": "Liseré cuivre",
	"nom": "Aventurier",
	"niveau_heros": 1,
	"rubis": 0,
	"compagnons": [],
	"familiers": [],
	"expeditions": [],
	"classement_local": [],
	"classement_tour_infinie": [],
	"classement_tour_defis": [],
	"etage_oublie": {"cooldowns": {}, "classement": []},
	"or_maximal_reuni": 100,
	"etage_atteint": 1,
	"difficulte_max_terminee": "Aucune",
	# --- campagne (portage Java PlayerCampagne / CampaignProgress) ---
	# Système A (planètes) : {"debloque": {id_planete: true}, "etoiles": {"<id>_<niveau>": 0..3}}
	"campagne_planetes": {},
	# Système B (étages par difficulté) : difficulte -> [étages terminés]
	"etages_campagne": {},
	# Système B : difficulte -> {"<etage>": étoiles}
	"etoiles_campagne": {},
	# Secteurs libérant des fragments de gravité (boss d'étage terminés)
	"secteurs_fragments_gravite": [],
	# Boss de la Tour de campagne (The Void, étage 100)
	"boss_tour_campagne_vaincu": false,
	# Progression des donjons : cle (astral_<id> ou id de donjon de progression) -> meilleur niveau
	"niveaux_donjons": {},
	# Succès de combat (commencer/terminerCombatSucces) : victoires consécutives
	"victoires_consecutives": 0,
	# Succès "Invincible" : victoires consécutives sans dégât subi (PlayerCombat.victoiresSansDegats)
	"victoires_sans_degats": 0,
}


static func _load() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return DEFAULT.duplicate(true)
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return DEFAULT.duplicate(true)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return DEFAULT.duplicate(true)
	var data: Dictionary = DEFAULT.duplicate(true)
	for key: String in parsed.keys():
		data[key] = parsed[key]
	return data


static func _save(data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()


static func _field(key: String, default_value: Variant) -> Variant:
	return _load().get(key, default_value)


static func _mutate(fn: Callable) -> void:
	var data: Dictionary = _load()
	fn.call(data)
	_save(data)


# ---------------------------------------------------------------- XP / niveau

static func get_xp() -> int:
	return int(_field("xp", 0))


static func add_xp(amount: int) -> void:
	_mutation_xp(amount)


static func _mutation_xp(amount: int) -> void:
	var data: Dictionary = _load()
	data["xp"] = int(data.get("xp", 0)) + amount
	_save(data)


static func get_intelligence() -> int:
	return int(_field("intelligence", 0))


static func add_intelligence(amount: int) -> void:
	var data: Dictionary = _load()
	data["intelligence"] = int(data.get("intelligence", 0)) + amount
	_save(data)


# ---------------------------------------------------------------- réputation

static func get_reputation(faction: String) -> int:
	var rep: Dictionary = _field("reputation", {})
	return int(rep.get(faction, 0))


static func add_reputation(faction: String, amount: int) -> void:
	var data: Dictionary = _load()
	var rep: Dictionary = data.get("reputation", {})
	rep[faction] = int(rep.get(faction, 0)) + amount
	data["reputation"] = rep
	_save(data)


# ---------------------------------------------------------------- horoscope

static func get_consultations_horoscope() -> int:
	return int(_field("consultations_horoscope", 0))


static func enregistrer_consultation_horoscope() -> int:
	var data: Dictionary = _load()
	data["consultations_horoscope"] = int(data.get("consultations_horoscope", 0)) + 1
	_save(data)
	return int(data["consultations_horoscope"])


# ---------------------------------------------------------------- livres écrits

static func get_livres_ecrits() -> Array:
	var livres: Array = _field("livres_ecrits", [])
	return livres


static func add_livre_ecrit(titre: String, pages: Array, question: String) -> void:
	var data: Dictionary = _load()
	var livres: Array = data.get("livres_ecrits", [])
	livres.append({"titre": titre, "pages": pages, "question": question})
	data["livres_ecrits"] = livres
	_save(data)


# ---------------------------------------------------------------- coffre (banque)

static func get_coffre() -> Dictionary:
	var coffre: Dictionary = _field("coffre", {})
	return coffre


static func coffre_add(item_name: String, qty: int = 1) -> void:
	var data: Dictionary = _load()
	var coffre: Dictionary = data.get("coffre", {})
	coffre[item_name] = int(coffre.get(item_name, 0)) + qty
	data["coffre"] = coffre
	_save(data)


static func coffre_remove(item_name: String, qty: int = 1) -> void:
	var data: Dictionary = _load()
	var coffre: Dictionary = data.get("coffre", {})
	var nv: int = int(coffre.get(item_name, 0)) - qty
	if nv <= 0:
		coffre.erase(item_name)
	else:
		coffre[item_name] = nv
	data["coffre"] = coffre
	_save(data)


static func get_banque_or() -> int:
	return int(_field("banque_or", 0))


static func set_banque_or(valeur: int) -> void:
	var data: Dictionary = _load()
	data["banque_or"] = maxi(0, valeur)
	_save(data)


# ---------------------------------------------------------------- académie

static func get_academie() -> Dictionary:
	var ac: Dictionary = _field("academie", {})
	return ac


static func get_academie_level(voie: String) -> int:
	var ac: Dictionary = _field("academie", {})
	return int(ac.get(voie, 0))


static func set_academie_level(voie: String, niveau: int) -> void:
	var data: Dictionary = _load()
	var ac: Dictionary = data.get("academie", {})
	ac[voie] = niveau
	data["academie"] = ac
	_save(data)


static func get_formation() -> String:
	return str(_field("formation", ""))


static func set_formation(voie: String) -> void:
	var data: Dictionary = _load()
	data["formation"] = voie
	_save(data)


# ---------------------------------------------------------------- bourse

static func get_placements() -> Array:
	var placements: Array = _field("placements", [])
	return placements


static func add_placement(placement: Dictionary) -> void:
	var data: Dictionary = _load()
	var placements: Array = data.get("placements", [])
	placements.append(placement)
	data["placements"] = placements
	_save(data)


static func remove_placement(index: int) -> void:
	var data: Dictionary = _load()
	var placements: Array = data.get("placements", [])
	if index >= 0 and index < placements.size():
		placements.remove_at(index)
	data["placements"] = placements
	_save(data)


static func get_dette_secours() -> int:
	return int(_field("dette_secours", 0))


static func set_dette_secours(valeur: int) -> void:
	var data: Dictionary = _load()
	data["dette_secours"] = maxi(0, valeur)
	_save(data)


static func add_dette_secours(amount: int) -> void:
	var data: Dictionary = _load()
	data["dette_secours"] = maxi(0, int(data.get("dette_secours", 0)) + amount)
	_save(data)


# ---------------------------------------------------------------- records

static func get_record_tour_infinie() -> int:
	return int(_field("record_tour_infinie", 0))


static func set_record_tour_infinie(valeur: int) -> void:
	if valeur > get_record_tour_infinie():
		var data: Dictionary = _load()
		data["record_tour_infinie"] = valeur
		_save(data)


static func get_record_tour_defis() -> int:
	return int(_field("record_tour_defis", 0))


static func set_record_tour_defis(valeur: int) -> void:
	if valeur > get_record_tour_defis():
		var data: Dictionary = _load()
		data["record_tour_defis"] = valeur
		_save(data)


static func get_palier_defis() -> int:
	return int(_field("palier_defis", 0))


static func set_palier_defis(valeur: int) -> void:
	var data: Dictionary = _load()
	data["palier_defis"] = valeur
	_save(data)


# ---------------------------------------------------------------- succès

static func get_succes() -> Dictionary:
	var succes: Dictionary = _field("succes", {})
	return succes


static func get_progression_succes(titre: String) -> int:
	var succes: Dictionary = _field("succes", {})
	return int(succes.get(titre, 0))


static func progresser_succes(titre: String, amount: int = 1) -> void:
	var data: Dictionary = _load()
	var succes: Dictionary = data.get("succes", {})
	succes[titre] = int(succes.get(titre, 0)) + amount
	data["succes"] = succes
	_save(data)


# ---------------------------------------------------------------- stats génériques

static func get_stat(key: String) -> int:
	var stats: Dictionary = _field("stats", {})
	return int(stats.get(key, 0))


static func add_stat(key: String, amount: int = 1) -> void:
	var data: Dictionary = _load()
	var stats: Dictionary = data.get("stats", {})
	stats[key] = int(stats.get(key, 0)) + amount
	data["stats"] = stats
	_save(data)


# ---------------------------------------------------------------- bestiaire

static func get_creatures_decouvertes() -> Array:
	var decouvertes: Array = _field("creatures_decouvertes", [])
	return decouvertes


static func decouvrir_creature(nom: String) -> void:
	var data: Dictionary = _load()
	var decouvertes: Array = data.get("creatures_decouvertes", [])
	if not decouvertes.has(nom):
		decouvertes.append(nom)
	data["creatures_decouvertes"] = decouvertes
	_save(data)


static func get_kills(nom_creature: String) -> int:
	var kills: Dictionary = _field("kills", {})
	return int(kills.get(nom_creature, 0))


static func ajouter_kill(nom_creature: String) -> void:
	var data: Dictionary = _load()
	var kills: Dictionary = data.get("kills", {})
	kills[nom_creature] = int(kills.get(nom_creature, 0)) + 1
	data["kills"] = kills
	_save(data)


# ---------------------------------------------------------------- panthéon des succès

static func get_jetons_pantheon() -> int:
	return int(_field("jetons_pantheon", 0))


static func ajouter_jetons_pantheon(amount: int) -> void:
	var data: Dictionary = _load()
	data["jetons_pantheon"] = int(data.get("jetons_pantheon", 0)) + amount
	_save(data)


static func get_titres() -> Array:
	var titres: Array = _field("titres", [])
	return titres


static func get_titre_actif() -> String:
	return str(_field("titre_actif", "Villageois"))


static func equiper_titre(titre: String) -> void:
	var data: Dictionary = _load()
	var titres: Array = data.get("titres", [])
	if not titres.has(titre):
		titres.append(titre)
	data["titres"] = titres
	data["titre_actif"] = titre
	_save(data)


# ---------------------------------------------------------------- succès débloqués

static func get_succes_debloques() -> Array:
	var debloques: Array = _field("succes_debloques", [])
	return debloques


static func est_succes_debloque(titre: String) -> bool:
	return _field("succes_debloques", []).has(titre)


static func debloquer_succes(titre: String) -> void:
	var data: Dictionary = _load()
	var debloques: Array = data.get("succes_debloques", [])
	if not debloques.has(titre):
		debloques.append(titre)
	data["succes_debloques"] = debloques
	_save(data)


# ---------------------------------------------------------------- panthéon (cadres / bordures)

static func get_cadres_nom() -> Array:
	var cadres: Array = _field("cadres_nom", [])
	if cadres.is_empty():
		return ["Cadre d'ardoise"]
	return cadres


static func add_cadre_nom(cadre: String) -> void:
	var data: Dictionary = _load()
	var cadres: Array = data.get("cadres_nom", [])
	if not cadres.has(cadre):
		cadres.append(cadre)
	data["cadres_nom"] = cadres
	_save(data)


static func get_cadre_nom_actif() -> String:
	return str(_field("cadre_nom_actif", "Cadre d'ardoise"))


static func set_cadre_nom_actif(cadre: String) -> void:
	var data: Dictionary = _load()
	data["cadre_nom_actif"] = cadre
	_save(data)


static func get_bordures_portrait() -> Array:
	var bordures: Array = _field("bordures_portrait", [])
	if bordures.is_empty():
		return ["Liseré cuivre"]
	return bordures


static func add_bordure_portrait(bordure: String) -> void:
	var data: Dictionary = _load()
	var bordures: Array = data.get("bordures_portrait", [])
	if not bordures.has(bordure):
		bordures.append(bordure)
	data["bordures_portrait"] = bordures
	_save(data)


static func get_bordure_portrait_active() -> String:
	return str(_field("bordure_portrait_active", "Liseré cuivre"))


static func set_bordure_portrait_active(bordure: String) -> void:
	var data: Dictionary = _load()
	data["bordure_portrait_active"] = bordure
	_save(data)


# ---------------------------------------------------------------- bestiaire (accès complet)

static func get_kills_all() -> Dictionary:
	var kills: Dictionary = _field("kills", {})
	return kills


static func add_titre(titre: String) -> void:
	var data: Dictionary = _load()
	var titres: Array = data.get("titres", [])
	if not titres.has(titre):
		titres.append(titre)
	data["titres"] = titres
	_save(data)


# ---------------------------------------------------------------- identite / rubis

static func get_nom() -> String:
	return str(_field("nom", "Aventurier"))


static func set_nom(nom: String) -> void:
	var data: Dictionary = _load()
	data["nom"] = nom
	_save(data)


static func get_niveau_heros() -> int:
	return int(_field("niveau_heros", 1))


static func set_niveau_heros(niveau: int) -> void:
	var data: Dictionary = _load()
	data["niveau_heros"] = maxi(1, int(niveau))
	_save(data)


static func get_rubis() -> int:
	return int(_field("rubis", 0))


static func add_rubis(amount: int) -> void:
	var data: Dictionary = _load()
	data["rubis"] = maxi(0, int(data.get("rubis", 0)) + int(amount))
	_save(data)


# ---------------------------------------------------------------- compagnons

static func get_compagnons() -> Array:
	return _field("compagnons", [])


static func ajouter_compagnon(compagnon: Dictionary) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("compagnons", [])
	liste.append(compagnon)
	data["compagnons"] = liste
	_save(data)


static func compagnon_noms() -> Array:
	var noms: Array = []
	for c: Dictionary in get_compagnons():
		noms.append(str(c.get("nom", "")))
	return noms


## Port de Compagnon.gagnerExperience : paliers de niveau*100 XP,
## gains de stats calculés depuis la rareté (base stats du sigle).
static func compagnon_gagner_xp(nom: String, gain: int) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("compagnons", [])
	for i: int in range(liste.size()):
		var c: Dictionary = liste[i]
		if str(c.get("nom", "")) != nom:
			continue
		var base_stats: int = compagnon_base_stats(str(c.get("rarete", "C")))
		var xp: int = int(c.get("xp", 0)) + int(gain)
		var niveau: int = int(c.get("niveau", 1))
		while xp >= niveau * 100:
			xp -= niveau * 100
			niveau += 1
			c["atk"] = int(c.get("atk", 0)) + maxi(3, 4 + int(base_stats / 30.0))
			c["def"] = int(c.get("def", 0)) + maxi(2, 3 + int(base_stats / 40.0))
			c["pv"] = int(c.get("pv", 0)) + maxi(8, 10 + int(base_stats / 15.0))
			c["vit"] = int(c.get("vit", 0)) + 1
		c["xp"] = xp
		c["niveau"] = niveau
		c["hp"] = int(c.get("pv", 0))
		liste[i] = c
		break
	data["compagnons"] = liste
	_save(data)


static func compagnon_base_stats(sigle: String) -> int:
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


# ---------------------------------------------------------------- familiers

static func get_familiers() -> Array:
	return _field("familiers", [])


static func familier_noms() -> Array:
	var noms: Array = []
	for f: Dictionary in get_familiers():
		noms.append(str(f.get("nom", "")))
	return noms


static func ajouter_familier(familier: Dictionary) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("familiers", [])
	liste.append(familier)
	data["familiers"] = liste
	_save(data)


# ---------------------------------------------------------------- donjons de campagne

## Port de Player.getNiveauDonjon : meilleur niveau terminé (0 si aucun).
static func get_niveau_donjon(cle: String) -> int:
	return int(_field("niveaux_donjons", {}).get(str(cle), 0))


## Port de Player.terminerNiveauDonjon : conserve le MEILLEUR niveau seulement.
static func terminer_niveau_donjon(cle: String, niveau: int) -> void:
	var data: Dictionary = _load()
	var table: Dictionary = data.get("niveaux_donjons", {})
	var cle_donjon := str(cle)
	if int(table.get(cle_donjon, 0)) < int(niveau):
		table[cle_donjon] = int(niveau)
	data["niveaux_donjons"] = table
	_save(data)


## Port de Player.getFamilierActif : le familier marqué actif ({} si aucun).
static func get_familier_actif() -> Dictionary:
	for f: Dictionary in get_familiers():
		if bool(f.get("actif", false)):
			return f
	return {}


## Port de Player.accompagnerAvec : désactive tous les familiers puis active
## celui-ci (identifiant ou nom), et note le familier actif dans les stats.
static func accompagner_avec(identifiant: String) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("familiers", [])
	for i: int in range(liste.size()):
		var f: Dictionary = liste[i]
		f["actif"] = str(f.get("id", "")) == str(identifiant) or str(f.get("nom", "")) == str(identifiant)
		liste[i] = f
	data["familiers"] = liste
	var stats: Dictionary = data.get("stats", {})
	stats["familier_actif"] = str(identifiant)
	data["stats"] = stats
	_save(data)


# ---------------------------------------------------------------- expeditions de compagnons

static func get_expeditions() -> Array:
	return _field("expeditions", [])


static func ajouter_expedition(expedition: Dictionary) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("expeditions", [])
	liste.append(expedition)
	data["expeditions"] = liste
	_save(data)


static func retirer_expedition(index: int) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("expeditions", [])
	if index >= 0 and index < liste.size():
		liste.remove_at(index)
	data["expeditions"] = liste
	_save(data)


static func compagnon_en_expedition(nom: String) -> bool:
	for e: Dictionary in get_expeditions():
		if _expedition_correspond(e, nom):
			return true
	return false


static func compagnon_en_entrainement(nom: String) -> bool:
	for e: Dictionary in get_expeditions():
		if str(e.get("type", "")) == "ENTRAINEMENT" and _expedition_correspond(e, nom):
			return true
	return false


## Port de ExpeditionCompagnon.correspondAuCompagnon : identifiant d'abord, nom ensuite.
static func _expedition_correspond(e: Dictionary, nom: String) -> bool:
	var id_exp: String = str(e.get("compagnon_id", ""))
	if not id_exp.is_empty():
		for c: Dictionary in get_compagnons():
			if str(c.get("id", "")) == id_exp:
				return true
		return false
	return str(e.get("compagnon_nom", "")).to_lower() == str(nom).to_lower()


# ---------------------------------------------------------------- classement local

static func get_classement_local() -> Array:
	return _field("classement_local", [])


static func classement_local_inserer(entree: Dictionary) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("classement_local", [])
	var cle: String = _normaliser(str(entree.get("pseudo", "")))
	var remplace: bool = false
	for i: int in range(liste.size()):
		var e: Dictionary = liste[i]
		if _normaliser(str(e.get("pseudo", ""))) != cle:
			continue
		var meilleure: bool = _classement_local_cmp(entree, e)
		if not meilleure and int(entree.get("date", 0)) > int(e.get("date", 0)):
			meilleure = _classement_local_egal(entree, e)
		if meilleure:
			liste[i] = entree
		remplace = true
		break
	if not remplace:
		liste.append(entree)
	liste.sort_custom(_classement_local_cmp)
	if liste.size() > 30:
		liste = liste.slice(0, 30)
	data["classement_local"] = liste
	_save(data)


static func _classement_local_cmp(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("score", 0)) != int(vb.get("score", 0)):
		return int(va.get("score", 0)) > int(vb.get("score", 0))
	var ra: int = _rang_difficulte(str(va.get("difficulte", "Aucune")))
	var rb: int = _rang_difficulte(str(vb.get("difficulte", "Aucune")))
	if ra != rb:
		return ra > rb
	if int(va.get("niveau_personnage", 1)) != int(vb.get("niveau_personnage", 1)):
		return int(va.get("niveau_personnage", 1)) > int(vb.get("niveau_personnage", 1))
	if int(va.get("or_maximal", 0)) != int(vb.get("or_maximal", 0)):
		return int(va.get("or_maximal", 0)) > int(vb.get("or_maximal", 0))
	if int(va.get("date", 0)) != int(vb.get("date", 0)):
		return int(va.get("date", 0)) > int(vb.get("date", 0))
	return str(va.get("pseudo", "")).naturalnocasecmp_to(str(vb.get("pseudo", ""))) < 0


## Égalité parfaite du comparateur local (tous les champs confondus).
static func _classement_local_egal(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("score", 0)) == int(b.get("score", 0)) \
		and _rang_difficulte(str(a.get("difficulte", "Aucune"))) == _rang_difficulte(str(b.get("difficulte", "Aucune"))) \
		and int(a.get("niveau_personnage", 1)) == int(b.get("niveau_personnage", 1)) \
		and int(a.get("or_maximal", 0)) == int(b.get("or_maximal", 0)) \
		and str(a.get("pseudo", "")).naturalnocasecmp_to(str(b.get("pseudo", ""))) == 0


# ---------------------------------------------------------------- classement tour (infinie / defis)

static func get_classement_tour(tour: String) -> Array:
	return _field("classement_tour_" + tour, [])


static func classement_tour_enregistrer(tour: String, pseudo: String, monstres: int) -> void:
	if monstres <= 0:
		return
	var nom: String = str(pseudo).replace("\t", " ").strip_edges()
	if nom.is_empty():
		nom = "Aventurier"
	var key: String = "classement_tour_" + tour
	var data: Dictionary = _load()
	var liste: Array = data.get(key, [])
	var idx: int = -1
	for i: int in range(liste.size()):
		if str(liste[i].get("pseudo", "")).to_lower() == nom.to_lower():
			idx = i
			break
	if idx >= 0:
		if int(liste[idx].get("monstres", 0)) >= monstres:
			return
		liste.remove_at(idx)
	liste.append({"pseudo": nom, "monstres": monstres, "date": _maintenant_millis()})
	liste.sort_custom(_classement_tour_cmp)
	if liste.size() > 20:
		liste = liste.slice(0, 20)
	data[key] = liste
	_save(data)


static func _classement_tour_cmp(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("monstres", 0)) != int(vb.get("monstres", 0)):
		return int(va.get("monstres", 0)) > int(vb.get("monstres", 0))
	return int(va.get("date", 0)) < int(vb.get("date", 0))


# ---------------------------------------------------------------- etage oublie

static func get_etage_oublie() -> Dictionary:
	var d: Dictionary = _field("etage_oublie", {})
	if not d.has("cooldowns"):
		d["cooldowns"] = {}
	if not d.has("classement"):
		d["classement"] = []
	return d


static func etage_oublie_temps_restant(pseudo: String) -> int:
	var d: Dictionary = get_etage_oublie()
	var cooldowns: Dictionary = d.get("cooldowns", {})
	var prochain: int = int(cooldowns.get(_normaliser(pseudo), 0))
	return maxi(0, prochain - _maintenant_millis())


static func etage_oublie_enregistrer(pseudo: String, degats: int) -> void:
	var data: Dictionary = _load()
	var d: Dictionary = data.get("etage_oublie", {})
	if not d.has("cooldowns"):
		d["cooldowns"] = {}
	if not d.has("classement"):
		d["classement"] = []
	var cooldowns: Dictionary = d["cooldowns"]
	cooldowns[_normaliser(pseudo)] = _maintenant_millis() + 86400000
	var classement: Array = d["classement"]
	var cle: String = _normaliser(pseudo)
	var maintenant: int = _maintenant_millis()
	var remplace: bool = false
	for i: int in range(classement.size()):
		var e: Dictionary = classement[i]
		if _normaliser(str(e.get("pseudo", ""))) != cle:
			continue
		var meilleur: bool = int(degats) > int(e.get("degats", 0)) or (int(degats) == int(e.get("degats", 0)) and maintenant >= int(e.get("date", 0)))
		if meilleur:
			classement[i] = {"pseudo": pseudo, "degats": maxi(0, int(degats)), "date": maintenant}
		remplace = true
		break
	if not remplace:
		classement.append({"pseudo": pseudo, "degats": maxi(0, int(degats)), "date": maintenant})
	classement.sort_custom(_etage_oublie_cmp)
	if classement.size() > 20:
		classement = classement.slice(0, 20)
	d["cooldowns"] = cooldowns
	d["classement"] = classement
	data["etage_oublie"] = d
	_save(data)


static func _etage_oublie_cmp(a: Variant, b: Variant) -> bool:
	var va: Dictionary = a
	var vb: Dictionary = b
	if int(va.get("degats", 0)) != int(vb.get("degats", 0)):
		return int(va.get("degats", 0)) > int(vb.get("degats", 0))
	if int(va.get("date", 0)) != int(vb.get("date", 0)):
		return int(va.get("date", 0)) > int(vb.get("date", 0))
	return str(va.get("pseudo", "")).naturalnocasecmp_to(str(vb.get("pseudo", ""))) < 0


# ---------------------------------------------------------------- or (ajouterOr : dette + pic + succes)

## Port de Player.ajouterOr : 25 % des gains remboursent la dette de secours
## (retenue minimale de 1). Renvoie le gain net versé.
static func note_gain_or(amount: int) -> int:
	var gain: int = int(amount)
	if gain <= 0:
		return 0
	var dette: int = get_dette_secours()
	if dette > 0:
		var retenue: int = mini(dette, maxi(1, int(ceil(float(gain) * 0.25))))
		dette -= retenue
		gain -= retenue
		set_dette_secours(dette)
	if gain > 0:
		progresser_succes("Première Pièce", 1)
	return gain


static func note_or_peak() -> void:
	var WalletScript := preload("res://scripts/wallet.gd")
	var or_actuel: int = int(WalletScript.get_gold())
	var pic: int = int(_field("or_maximal_reunie", 100))
	if or_actuel > pic:
		var data: Dictionary = _load()
		data["or_maximal_reunie"] = or_actuel
		_save(data)


static func get_or_maximal_reunie() -> int:
	return int(_field("or_maximal_reunie", 100))


# ---------------------------------------------------------------- records de tour

static func enregistrer_record_tour_infinie(monstres: int) -> bool:
	if monstres <= get_record_tour_infinie():
		return false
	set_record_tour_infinie(monstres)
	return true


static func enregistrer_record_tour_defis(monstres: int) -> bool:
	if monstres <= get_record_tour_defis():
		return false
	set_record_tour_defis(monstres)
	return true


static func valider_palier_defis() -> void:
	set_palier_defis(get_palier_defis() + 1)


# ---------------------------------------------------------------- progression campagne (approximation hub)

static func get_etage_atteint() -> int:
	return int(_field("etage_atteint", 1))


static func set_etage_atteint(etage: int) -> void:
	if etage > get_etage_atteint():
		var data: Dictionary = _load()
		data["etage_atteint"] = int(etage)
		_save(data)


static func get_difficulte_max_terminee() -> String:
	return str(_field("difficulte_max_terminee", "Aucune"))


static func set_difficulte_max_terminee(valeur: String) -> void:
	var data: Dictionary = _load()
	data["difficulte_max_terminee"] = valeur
	_save(data)


# ---------------------------------------------------------------- utilitaires internes

static func _maintenant_millis() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)


static func _normaliser(texte: String) -> String:
	return str(texte).strip_edges().to_lower()


static func _rang_difficulte(difficulte: String) -> int:
	match str(difficulte).to_lower():
		"facile": return 0
		"moyen": return 1
		"difficile": return 2
		"demoniaque": return 3
		"cruel": return 4
		"infernal": return 5
		_: return -1


# ---------------------------------------------------------------- académie (setters)

## Port de PlayerEconomie.acheterAmeliorationAcademie : coût 1500 + niveau*900, max 5.
static func ameliorer_academie(voie: String) -> bool:
	var niveau: int = get_academie_level(voie)
	if niveau >= 5:
		return false
	var cout: int = 1500 + niveau * 900
	var WalletScript := preload("res://scripts/wallet.gd")
	if int(WalletScript.get_gold()) < cout:
		return false
	WalletScript.spend_gold(cout)
	set_academie_level(voie, niveau + 1)
	return true


# ---------------------------------------------------------------- combat (port PlayerCombat / PlayerSucces)

## Port de PlayerCombat.gagnerExperience : bonus de l'académie (voie Stratégie-
## Expérience, +5 % par niveau), courbe Java niveau*(50+niveau²), succès "Première
## Pièce" et +5 or par niveau. Adaptations : pas de PV max / défense / points de
## caractéristiques ni de points de compétence dans le modèle du hub (le héros est
## l'équipe team.json) — seuls le niveau, l'XP et l'or sont persistés.
static func gagner_experience(montant: int) -> void:
	if int(montant) <= 0:
		return
	var base := int(montant)
	var pct := get_academie_level("strategie_experience") * 5
	var gain := maxi(1, base + int(roundi(float(base) * float(pct) / 100.0)))
	var WalletScript := preload("res://scripts/wallet.gd")
	var data: Dictionary = _load()
	var xp := int(data.get("xp", 0)) + gain
	var niveau := int(data.get("niveau_heros", 1))
	var requis := niveau * (50 + niveau * niveau)
	var niveaux := 0
	while xp >= requis and niveaux < 10:
		xp -= requis
		niveau += 1
		niveaux += 1
		requis = niveau * (50 + niveau * niveau)
		progresser_succes("Première Pièce", 1)
		WalletScript.add_gold(5)
	data["xp"] = xp
	data["niveau_heros"] = niveau
	_save(data)


## Port de PlayerSucces.actualiserProgressionSucces : la progression est mise au
## maximum de la valeur (plafonnée à l'objectif) et le succès se débloque quand
## l'objectif est atteint.
static func progression_succes_vers(titre: String, valeur: int, objectif: int = 1) -> void:
	var data: Dictionary = _load()
	var succes: Dictionary = data.get("succes", {})
	var cible := clampi(maxi(0, int(valeur)), 0, maxi(1, int(objectif)))
	succes[titre] = maxi(int(succes.get(titre, 0)), cible)
	data["succes"] = succes
	_save(data)
	if int(succes.get(titre, 0)) >= maxi(1, int(objectif)):
		debloquer_succes(titre)


## Port de PlayerCombat.commencerCombatSucces : le Java réinitialise les flags de
## combat (potion utilisée, dégâts subis, PV de début, bonus) — le hub n'a ni
## potions ni bonus de combat, ces drapeaux sont donc implicites.
static func commencer_combat_succes() -> void:
	pass


## Port de PlayerCombat.terminerCombatSucces : victoires consécutives, "Invincible"
## (victoire sans dégât subi), "Inarrêtable" (20 victoires consécutives) et
## "Victoire de Justesse" (fin sous 15 % des PV). ratio_pv_final = PV totaux finaux
## / PV max totaux de l'équipe (adaptation : le Java compare les PV du héros seul).
static func terminer_combat_succes(victoire: bool, degats_recus: bool = false, ratio_pv_final: float = 1.0) -> void:
	if not victoire:
		set_victoires_consecutives(0)
		return
	set_victoires_consecutives(get_victoires_consecutives() + 1)
	if not degats_recus:
		var sans_degats := get_victoires_sans_degats() + 1
		set_victoires_sans_degats(sans_degats)
		progression_succes_vers("Invincible", sans_degats, 10)
	else:
		set_victoires_sans_degats(0)
	progression_succes_vers("Inarrêtable", get_victoires_consecutives(), 20)
	if ratio_pv_final < 0.15:
		progresser_succes("Victoire de Justesse", 1)


static func get_victoires_consecutives() -> int:
	return int(_field("victoires_consecutives", 0))


static func set_victoires_consecutives(valeur: int) -> void:
	var data: Dictionary = _load()
	data["victoires_consecutives"] = maxi(0, int(valeur))
	_save(data)


static func get_victoires_sans_degats() -> int:
	return int(_field("victoires_sans_degats", 0))


static func set_victoires_sans_degats(valeur: int) -> void:
	var data: Dictionary = _load()
	data["victoires_sans_degats"] = maxi(0, int(valeur))
	_save(data)


# ------------------------------------------------- compagnons (port Compagnon)


## Port de Compagnon.setHpActuel : PV courants d'un compagnon (0 = KO, indisponible
## au combat suivant — le Java ajoute en plus un cooldown de réveil via mourir()).
static func compagnon_set_hp(nom: String, hp: int) -> void:
	var data: Dictionary = _load()
	var liste: Array = data.get("compagnons", [])
	for i: int in range(liste.size()):
		var c: Dictionary = liste[i]
		if str(c.get("nom", "")) != str(nom):
			continue
		c["hp"] = clampi(int(hp), 0, maxi(1, int(c.get("pv", int(hp)))))
		liste[i] = c
		break
	data["compagnons"] = liste
	_save(data)


## Compagnon possédé par nom ({} si absent).
static func get_compagnon(nom: String) -> Dictionary:
	for c: Dictionary in get_compagnons():
		if str(c.get("nom", "")) == str(nom):
			return c
	return {}

