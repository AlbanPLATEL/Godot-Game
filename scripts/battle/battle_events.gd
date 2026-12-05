extends RefCounted
class_name BattleEvents

## Evenements emis par le moteur ; l'interface les rejoue sous forme d'animations.
## Chaque evenement est un dictionnaire {"kind": "...", ...}.

const KIND_WAVE_STARTED := "wave_started"
const KIND_TURN_STARTED := "turn_started"
const KIND_TURN_SKIPPED := "turn_skipped"
const KIND_SKILL_USED := "skill_used"
const KIND_DAMAGE_DEALT := "damage_dealt"
const KIND_HEALED := "healed"
const KIND_EFFECT_APPLIED := "effect_applied"
const KIND_EFFECT_RESISTED := "effect_resisted"
const KIND_EFFECT_EXPIRED := "effect_expired"
const KIND_ATB_CHANGED := "atb_changed"
const KIND_UNIT_DIED := "unit_died"
const KIND_WAVE_CLEARED := "wave_cleared"
const KIND_BATTLE_ENDED := "battle_ended"

const DAMAGE_SKILL := "SKILL"
const DAMAGE_POISON := "POISON"
const DAMAGE_COUNTER := "COUNTER"


static func wave_started(wave: int, total_waves: int, allies: Array, enemies: Array) -> Dictionary:
	return {"kind": KIND_WAVE_STARTED, "wave": wave, "total_waves": total_waves,
		"allies": allies, "enemies": enemies}


static func turn_started(unit_id: String) -> Dictionary:
	return {"kind": KIND_TURN_STARTED, "unit_id": unit_id}


static func turn_skipped(unit_id: String, reason: String) -> Dictionary:
	return {"kind": KIND_TURN_SKIPPED, "unit_id": unit_id, "reason": reason}


static func skill_used(source_id: String, skill_index: int, skill_name: String, target_ids: Array) -> Dictionary:
	return {"kind": KIND_SKILL_USED, "source_id": source_id, "skill_index": skill_index,
		"skill_name": skill_name, "target_ids": target_ids}


static func damage_dealt(source_id: String, target_id: String, amount: int, absorbed: int,
		crit: bool, relation: String, glancing: bool, hp_after: int, damage_kind: String) -> Dictionary:
	return {"kind": KIND_DAMAGE_DEALT, "source_id": source_id, "target_id": target_id,
		"amount": amount, "absorbed": absorbed, "crit": crit, "relation": relation,
		"glancing": glancing, "hp_after": hp_after, "damage_kind": damage_kind}


static func healed(target_id: String, amount: int, hp_after: int) -> Dictionary:
	return {"kind": KIND_HEALED, "target_id": target_id, "amount": amount, "hp_after": hp_after}


static func effect_applied(target_id: String, effect_type: String, value: int, duration: int) -> Dictionary:
	return {"kind": KIND_EFFECT_APPLIED, "target_id": target_id, "type": effect_type,
		"value": value, "duration": duration}


static func effect_resisted(target_id: String, effect_type: String) -> Dictionary:
	return {"kind": KIND_EFFECT_RESISTED, "target_id": target_id, "type": effect_type}


static func effect_expired(target_id: String, effect_type: String) -> Dictionary:
	return {"kind": KIND_EFFECT_EXPIRED, "target_id": target_id, "type": effect_type}


static func atb_changed(unit_id: String, atb: float) -> Dictionary:
	return {"kind": KIND_ATB_CHANGED, "unit_id": unit_id, "atb": atb}


static func unit_died(unit_id: String) -> Dictionary:
	return {"kind": KIND_UNIT_DIED, "unit_id": unit_id}


static func wave_cleared(wave: int) -> Dictionary:
	return {"kind": KIND_WAVE_CLEARED, "wave": wave}


static func battle_ended(victory: bool) -> Dictionary:
	return {"kind": KIND_BATTLE_ENDED, "victory": victory}


## Photo d'une unite (dictionnaire) au moment ou elle entre en scene.
static func snapshot(unit: Dictionary) -> Dictionary:
	return {"id": unit.get("id", ""), "name": unit.get("name", ""), "sprite": unit.get("sprite", ""),
		"element": unit.get("element", ""), "hp": int(unit.get("hp", 0)),
		"max_hp": int(unit.get("stats", {}).get("hp", 0)),
		"boss": bool(unit.get("boss", false)), "ally": bool(unit.get("ally", false))}
