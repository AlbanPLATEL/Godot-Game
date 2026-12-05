extends RefCounted
class_name CombatRewardsCampagne

## Récompenses et effets de bord de fin de combat de campagne, port de
## battle/bridge/CombatRewards.java (start, sectorVictory, sectorDefeat, fled,
## stars, lootTable). Adaptations documentées : towerEnd est déjà assuré par le
## bâtiment Tour des Défis existant (mêmes formules), orionEnd n'a pas d'équivalent
## dans le hub, les PM / potions / affinité entre compagnons ne sont pas modélisés
## (le familier n'est pas persisté, comme dans le Java).

const ProfileScript := preload("res://scripts/profile.gd")
const WalletScript := preload("res://scripts/wallet.gd")
const ItemsCatalog := preload("res://scripts/items_catalog.gd")
const CampagneData := preload("res://scripts/campaign/campagne_data.gd")
const UnitClass := preload("res://scripts/battle/battle_unit.gd")

## CombatRewards.start : commencerCombatSucces + 100 PM (les PM n'existent pas
## dans le modèle du hub).
static func start() -> void:
	ProfileScript.commencer_combat_succes()


## CombatRewards.sectorVictory. members : [{"unit": Dictionary (BattleUnit),
## "compagnon_nom": String, "is_hero": bool}] — construit par CampagneFlow.
## waves : instance de CampagneWaveBuilder. Renvoie le Summary Java
## {"gold", "xp", "lines", "stars"} (stars = {"etoiles", "objectifs"}).
static func sector_victory(companions: Array, waves: Variant, members: Array, rng: RandomNumberGenerator) -> Dictionary:
	sync_back(members)
	ProfileScript.terminer_combat_succes(true, _degats_recus(members), _ratio_pv(members))
	var boss_level: bool = waves.local_level() == 10
	if boss_level and not _a_utilise_potion_combat():
		ProfileScript.progresser_succes("Boss sans Potion", 1)
	var xp: int = waves.victory_experience()
	var xp_shown: int = _xp_avec_bonus_academie(xp)
	var gold: int = 90 + waves.sector() * 35 + waves.local_level() * 18 + waves.total_waves * 14
	WalletScript.add_gold_gain(gold)
	ProfileScript.gagner_experience(xp)
	# faireGagnerExperienceCompagnons : même XP (bonus académie inclus) par compagnon unique.
	var vus: Array = []
	for c: Dictionary in companions:
		var nom: String = str(c.get("nom", ""))
		if nom.is_empty() or vus.has(nom):
			continue
		vus.append(nom)
		ProfileScript.compagnon_gagner_xp(nom, xp_shown)
	# enregistrerCombatCompagnons : combats ensemble / affinité non modélisés (comme la Tour).
	var lines: Array = []
	lines.append("Or : +" + str(gold))
	lines.append("XP par combattant : +" + str(xp_shown))
	for drop: Dictionary in loot_table(waves.sector(), boss_level):
		if rng.randf() > float(drop.get("chance", 0.0)):
			continue
		var qty := int(drop.get("min", 0)) + rng.randi_range(0, int(drop.get("max", 0)) - int(drop.get("min", 0)))
		var item_id: String = str(drop.get("item_id", ""))
		if ItemsCatalog.get_by_id(item_id).is_empty():
			continue
		var nom_item := ItemsCatalog.nom(item_id)
		WalletScript.add_item(nom_item, qty)
		lines.append(nom_item + " x" + str(qty))
		if item_id == "fragment_galactite":
			ProfileScript.progresser_succes("Mineur de Galactite", qty)
	return {"gold": gold, "xp": xp, "lines": lines, "stars": stars(waves.reference_floor(), members)}


## CombatRewards.sectorDefeat : le Java restaure les PV du héros (le hub n'a pas
## de PV de héros persistés — les compagnons KO le restent, comme dans le Java).
static func sector_defeat() -> void:
	ProfileScript.terminer_combat_succes(false)


## CombatRewards.fled : PV reportés, sans récompense.
static func fled(members: Array) -> void:
	sync_back(members)


## CombatRewards.stars : étoiles via CampagneEtoiles (victoire, moitié vivante,
## escouade intacte). Le Java calcule aussi above50 / ratioPvHeros, mais aucun
## objectif ne les consulte.
static func stars(etage: int, members: Array) -> Dictionary:
	var vivants := 0
	for m: Dictionary in members:
		var u: Dictionary = m.get("unit", {})
		if int(u.get("hp", 0)) > 0:
			vivants += 1
	return CampagneData.evaluer_objectifs(members.size(), vivants)


## AllyTeamBuilder.syncBack : les PV de fin de combat sont reportés sur les
## compagnons (le héros n'a pas de PV persistés dans le hub ; le familier n'est
## pas persisté, exactement comme dans le Java). Un compagnon à 0 PV est KO
## (indisponible au combat suivant), ce que le Java complète d'un cooldown mourir().
static func sync_back(members: Array) -> void:
	for m: Dictionary in members:
		if bool(m.get("is_hero", false)):
			continue
		var nom := str(m.get("compagnon_nom", ""))
		if nom.is_empty():
			continue
		var u: Dictionary = m.get("unit", {})
		ProfileScript.compagnon_set_hp(nom, int(u.get("hp", 0)))


## CombatRewards.lootTable : butin par secteur (1-2, 3-4, 5-6, 7-8, 9, 10).
static func loot_table(sector: int, boss: bool) -> Array:
	var s := int(sector)
	var potion := "potion_soin" if s % 2 == 1 else "potion_mana"
	if s == 1 or s == 2:
		return [
			{"item_id": potion, "min": 1, "max": 1 if not boss else 2, "chance": 1.0},
			{"item_id": "peau_tannee", "min": 1, "max": 2 if not boss else 3, "chance": 0.55 if not boss else 0.85},
			{"item_id": "cle_roulette", "min": 1, "max": 1, "chance": 0.10 if not boss else 0.40},
		]
	if s == 3 or s == 4:
		return [
			{"item_id": potion, "min": 1, "max": 2, "chance": 1.0},
			{"item_id": "lingot_fer", "min": 1, "max": 2 if not boss else 3, "chance": 0.45 if not boss else 0.80},
			{"item_id": "fragment_adamantine", "min": 1, "max": 1, "chance": 0.08 if not boss else 0.30},
		]
	if s == 5 or s == 6:
		return [
			{"item_id": "fragment_adamantine", "min": 1, "max": 1 if not boss else 2, "chance": 0.90},
			{"item_id": "cristal_etherium", "min": 1, "max": 1, "chance": 0.10 if not boss else 0.35},
			{"item_id": "cle_invocation_familier", "min": 1, "max": 1, "chance": 0.04 if not boss else 0.18},
		]
	if s == 7 or s == 8:
		return [
			{"item_id": "eclat_celestial", "min": 1, "max": 1 if not boss else 2, "chance": 0.90},
			{"item_id": "noyau_infernal", "min": 1, "max": 1, "chance": 0.10 if not boss else 0.35},
			{"item_id": "oeuf_pixel_celeste", "min": 1, "max": 1, "chance": 0.03 if not boss else 0.16},
		]
	if s == 9:
		return [
			{"item_id": "poussiere_astrale", "min": 1, "max": 1 if not boss else 2, "chance": 0.95},
			{"item_id": "cristal_sinaris", "min": 1, "max": 1, "chance": 0.10 if not boss else 0.35},
			{"item_id": "oeuf_pixel_ombre", "min": 1, "max": 1, "chance": 0.03 if not boss else 0.16},
		]
	return [
		{"item_id": "cristal_sinaris", "min": 1, "max": 1 if not boss else 2, "chance": 0.95},
		{"item_id": "alliage_nerarium", "min": 1, "max": 1, "chance": 0.08 if not boss else 0.32},
		{"item_id": "fragment_galactite" if boss else "oeuf_pixel_ancien_legendaire", "min": 1, "max": 1,
			"chance": 0.03 if not boss else 0.20},
	]


## Player.aUtilisePotionCombat : pas de potions dans les combats du hub — toujours faux
## (le succès "Boss sans Potion" est donc toujours accordé sur un boss de secteur).
static func _a_utilise_potion_combat() -> bool:
	return false


## PlayerEconomie.previsualiserGainExperienceAcademie / appliquerBonusExperienceAcademie.
static func _xp_avec_bonus_academie(montant: int) -> int:
	var base := int(montant)
	if base <= 0:
		return 0
	var pct := ProfileScript.get_academie_level("strategie_experience") * 5
	var bonus := int(roundi(float(base) * float(pct) / 100.0))
	return maxi(1, base + bonus)


## Degâts subis par l'équipe pendant le combat (adaptation du flag Java
## degatsRecusCombat, qui ne suit que les PV du héros).
static func _degats_recus(members: Array) -> bool:
	for m: Dictionary in members:
		var u: Dictionary = m.get("unit", {})
		if u.is_empty():
			continue
		if int(u.get("hp", 0)) < UnitClass.max_hp(u):
			return true
	return false


## Ratio de PV final de l'équipe (adaptation du ratio du héros seul du Java).
static func _ratio_pv(members: Array) -> float:
	var hp := 0
	var max_hp := 0
	for m: Dictionary in members:
		var u: Dictionary = m.get("unit", {})
		if u.is_empty():
			continue
		hp += int(u.get("hp", 0))
		max_hp += UnitClass.max_hp(u)
	return 0.0 if max_hp <= 0 else float(hp) / float(max_hp)
