extends RefCounted
class_name BattleEffect

## Effet actif sur une unite, represente par un dictionnaire :
## {type, value, duration, source_id, shield_left}


static func make(effect_type: String, effect_value: int, effect_duration: int, source_id: String) -> Dictionary:
	return {"type": effect_type, "value": effect_value, "duration": effect_duration,
		"source_id": source_id, "shield_left": 0}


## Retire des points de bouclier et renvoie la quantite reellement absorbee.
static func absorb(effect: Dictionary, damage: int) -> int:
	var absorbed: int = mini(damage, int(effect.get("shield_left", 0)))
	effect["shield_left"] = int(effect.get("shield_left", 0)) - absorbed
	return absorbed


## Decremente la duree ; renvoie vrai si l'effet est expire.
static func tick(effect: Dictionary) -> bool:
	effect["duration"] = int(effect.get("duration", 0)) - 1
	return int(effect.get("duration", 0)) <= 0


## Fusion "le plus fort / le plus long gagne" : aucune valeur ne peut diminuer.
## Renvoie vrai si l'effet existant a été remplace/renforce.
static func merge_stronger(existing: Dictionary, other: Dictionary) -> bool:
	var stronger: bool = int(other.get("value", 0)) > int(existing.get("value", 0)) or int(other.get("duration", 0)) > int(existing.get("duration", 0))
	if not stronger:
		return false
	existing["value"] = maxi(int(existing.get("value", 0)), int(other.get("value", 0)))
	existing["duration"] = maxi(int(existing.get("duration", 0)), int(other.get("duration", 0)))
	existing["shield_left"] = maxi(int(existing.get("shield_left", 0)), int(other.get("shield_left", 0)))
	return true
