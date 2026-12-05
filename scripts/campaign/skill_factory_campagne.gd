extends RefCounted
class_name SkillFactoryCampagne

## Fabrique des compétences du moteur pour les ennemis de campagne, port de
## battle/bridge/SkillFactory.java. L'interface n'affiche que trois compétences
## (MAX_SKILLS) : attaque de base + technique signature + pouvoir élémentaire
## (ou ultime de boss). Adaptations documentées : fromCompetence (compétences
## texte des compagnons du Java) et fromHeroSkill (compétences de classe) ne sont
## pas portées — les alliés du hub sont construits par TourAllyBuilder
## (attaque + spéciale), comme pour la Tour des Défis.

const DataClass := preload("res://scripts/battle/battle_data.gd")

## SkillFactory.MAX_SKILLS : le panneau de combat n'affiche que 3 compétences.
const MAX_SKILLS := 3


## Attaque de base d'un ennemi.
static func basic(id: String, name: String, multiplier: float) -> Dictionary:
	return {"id": str(id), "name": str(name), "target": DataClass.TGT_ENEMY,
		"multiplier": float(multiplier), "hits": 1, "cooldown": 0, "effects": [],
		"heal": 0, "ignoreDefense": false}


## Compétence de dégâts ciblée avec effets.
static func damage(id: String, name: String, multiplier: float, cooldown: int, effects: Array = []) -> Dictionary:
	return {"id": str(id), "name": str(name), "target": DataClass.TGT_ENEMY,
		"multiplier": float(multiplier), "hits": 1, "cooldown": int(cooldown),
		"effects": effects, "heal": 0, "ignoreDefense": false}


## Compétence de zone (tous les ennemis).
static func zone(id: String, name: String, multiplier: float, cooldown: int) -> Dictionary:
	return {"id": str(id), "name": str(name), "target": DataClass.TGT_ALL_ENEMIES,
		"multiplier": float(multiplier), "hits": 1, "cooldown": int(cooldown),
		"effects": [], "heal": 0, "ignoreDefense": false}


## Soin (multiplier 0, heal en % des PV max).
static func heal(id: String, name: String, target: String, percent: int, cooldown: int) -> Dictionary:
	return {"id": str(id), "name": str(name), "target": str(target), "multiplier": 0.0,
		"hits": 1, "cooldown": int(cooldown), "effects": [], "heal": int(percent),
		"ignoreDefense": false}


## Compétence de soutien sans dégâts (buffs/débuffs).
static func support(id: String, name: String, target: String, cooldown: int, effects: Array = []) -> Dictionary:
	return {"id": str(id), "name": str(name), "target": str(target), "multiplier": 0.0,
		"hits": 1, "cooldown": int(cooldown), "effects": effects, "heal": 0,
		"ignoreDefense": false}


## Compétences d'un monstre ennemi — SkillFactory.enemySkills : attaque de base,
## technique signature (avec effets selon les traits), puis pouvoir élémentaire
## (vague >= 2) ou ultime de zone pour un boss.
static func enemy_skills(prefix: String, m: Dictionary, element: String, wave: int, boss: bool) -> Array:
	var skills: Array = []
	var competence: String = str(m.get("competence", "Attaque"))
	skills.append(basic(prefix + "_a", "Attaque", 1.0))
	skills.append(damage(prefix + "_s",
		(competence + " suprême") if boss else competence,
		1.6, 3, signature_effects(m.get("traits", []))))
	if boss:
		skills.append(zone(prefix + "_u", competence + " absolue", 2.0, 5))
	elif int(wave) >= 2:
		skills.append(element_skill(prefix, element, int(wave)))
	return skills


## Pouvoir élémentaire d'un ennemi — SkillFactory.elementSkill.
static func element_skill(prefix: String, element: String, wave: int) -> Dictionary:
	var e: String = str(element)
	var w: int = int(wave)
	if e == DataClass.ELEMENT_WATER:
		return damage(prefix + "_e", "Prison boréale", 1.2, 3,
			[_fx(DataClass.FX_SPD_DOWN, 30, 2, 70)])
	if e == DataClass.ELEMENT_WIND:
		return damage(prefix + "_e", "Lame de courant", 1.5, 2)
	if e == DataClass.ELEMENT_LIGHT:
		return damage(prefix + "_e", "Rayon sacré", 1.7, 3)
	if e == DataClass.ELEMENT_DARK:
		return damage(prefix + "_e", "Poids du néant", 1.2, 3,
			[_fx(DataClass.FX_ATK_DOWN, 25, 2, 75)])
	if w >= 3:
		return support(prefix + "_e", "Instinct prédateur", DataClass.TGT_SELF, 4,
			[_fx(DataClass.FX_ATK_UP, 30, 3, 100)])
	return damage(prefix + "_e", "Braise férale", 1.5, 3)


## Effets de la technique signature selon les traits du monstre — SkillFactory.signatureEffects.
static func signature_effects(traits: Array) -> Array:
	for t: Variant in traits:
		var nom_trait: String = str(t).to_upper()
		if nom_trait == "POISON" or nom_trait == "BRULURE" or nom_trait == "ENTAILLE":
			return [_fx(DataClass.FX_POISON, 6, 3, 70)]
		if nom_trait == "CONTROLE" or nom_trait == "SILENCE":
			return [_fx(DataClass.FX_STUN, 0, 1, 35)]
		if nom_trait == "RALENTI" or nom_trait == "TEMPS" or nom_trait == "GRAVITE":
			return [_fx(DataClass.FX_SPD_DOWN, 30, 2, 70)]
	return []


## Spec d'effet moteur (type, value, duration, chance) — port de EffectSpec.
static func _fx(type: String, value: int, duration: int, chance: int) -> Dictionary:
	return {"type": str(type), "value": int(value), "duration": int(duration), "chance": int(chance)}


## Nom lisible d'un identifiant de compétence — SkillFactory.readableName.
static func readable_name(id: String) -> String:
	var identifiant: String = str(id)
	if identifiant.strip_edges().is_empty():
		return "Compétence"
	var nom := ""
	for word: String in identifiant.replace("_", " ").split(" "):
		if word.is_empty():
			continue
		if not nom.is_empty():
			nom += " "
		nom += word.left(1).to_upper() + word.substr(1)
	return nom
