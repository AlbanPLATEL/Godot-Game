extends RefCounted
class_name BattleEngine

## Moteur de combat tour par tour a jauge d'action (ATB) - portage fidele de BattleEngine.java.
##
## Jauge : a chaque tick, atb += SPD x 0,07 (unites vivantes seulement). A 100, l'unite prete
## ayant la jauge la plus haute joue (egalite : la plus rapide) ; apres son tour endTurn retire 100
## (le surplus est conserve). Recharges : -1 au debut du tour de l'unite, puis la competence
## utilisee repart a N.
##
## Utilisation : advance() joue au plus UN tour et renvoie les evenements. En mode manuel
## (auto = false), quand un allie est actif, needs_player_input() vrai : appelez player_action(...).
## run_to_end() force le mode auto jusqu'a la fin (simulation).

const ATB_PER_SPD := 0.07
const ATB_READY := 100.0
const MAX_TURNS := 3000
const PREVIEW_LENGTH := 8

const Unit := preload("res://scripts/battle/battle_unit.gd")
const Fx := preload("res://scripts/battle/effect_processor.gd")
const AI := preload("res://scripts/battle/auto_ai.gd")
const Calc := preload("res://scripts/battle/damage_calculator.gd")
const Data := preload("res://scripts/battle/battle_data.gd")
const Ev := preload("res://scripts/battle/battle_events.gd")

var allies: Array = []
var waves: Array = []        # Array de Array d'unites ennemies (dictionnaires)
var rng: RandomNumberGenerator
var wave_index: int = -1
var enemies: Array = []
var started: bool = false
var over: bool = false
var victory: bool = false
var auto: bool = false
var active: Dictionary = {}
var needs_input: bool = false
var turn_count: int = 0


func _init(allies_list: Array, waves_list: Array, generator: RandomNumberGenerator) -> void:
	allies = allies_list
	waves = waves_list
	rng = generator


# ---------------------------------------------------------------- etat consultable

func is_over() -> bool:
	return over


func is_victory() -> bool:
	return over and victory


func is_auto() -> bool:
	return auto


func set_auto(on: bool) -> void:
	auto = on


func wave_number() -> int:
	return wave_index + 1


func total_waves() -> int:
	return waves.size()


func living_allies() -> Array:
	return _living_of(allies)


func living_enemies() -> Array:
	return _living_of(enemies)


func active_unit() -> Dictionary:
	return active


## Vrai quand le moteur attend le choix du joueur pour l'unite active.
func needs_player_input() -> bool:
	return started and not over and not active.is_empty() and bool(active.get("ally", false)) and not auto


## Recherche une unite par id chez les allies et dans TOUTES les vagues (pas seulement la courante).
func find_unit(unit_id: String) -> Dictionary:
	for a: Dictionary in allies:
		if str(a.get("id", "")) == unit_id:
			return a
	for w: Array in waves:
		for u: Dictionary in w:
			if str(u.get("id", "")) == unit_id:
				return u
	return {}


## Resultat : {victory, stars, members:[{name, hp, max_hp} de TOUS les allies]}.
func result() -> Dictionary:
	var members: Array = []
	var alive := 0
	for a: Dictionary in allies:
		members.append({"name": str(a.get("name", "")), "hp": int(a.get("hp", 0)), "max_hp": Unit.max_hp(a)})
		if Unit.is_alive(a):
			alive += 1
	var stars := 0
	if victory:
		stars = 3 if alive >= allies.size() else (2 if alive >= 1 else 1)
	return {"victory": over and victory, "stars": stars, "members": members}


# ---------------------------------------------------------------- deroulement

## Joue jusqu'a la fin du prochain tour (ou jusqu'a l'attente d'un choix du joueur).
func advance() -> Array:
	var out: Array = []
	if over:
		return out
	if not started:
		started = true
		_start_wave(0, out)
		return out
	if active.is_empty() and not _begin_turn(out):
		return out
	if needs_player_input():
		return out
	var active_ally: bool = bool(active.get("ally", false))
	var team: Array = allies if active_ally else enemies
	var foes: Array = enemies if active_ally else allies
	var decision: Dictionary = AI.choose(active, team, foes)
	_perform(int(decision.get("skill_index", 0)), str(decision.get("target_id", "")), out)
	return out


## Action du joueur (un allie est actif en mode manuel). Validation souple : renvoie [] si impossible.
func player_action(skill_index: int, target_id: String) -> Array:
	var out: Array = []
	if not needs_player_input():
		return out
	if not can_use(skill_index):
		return out
	var skills: Array = active.get("skills", [])
	var s: Dictionary = skills[skill_index]
	if not Data.is_multi_target(str(s.get("target", ""))):
		var found := false
		for t: Dictionary in valid_targets(skill_index):
			if str(t.get("id", "")) == target_id:
				found = true
				break
		if not found:
			return out
	_perform(skill_index, target_id, out)
	return out


## Mode auto jusqu'a la fin (simulation / tests). Restaure le mode auto precedent.
func run_to_end() -> Array:
	var all_events: Array = []
	var previous := auto
	auto = true
	while not over:
		all_events.append_array(advance())
	auto = previous
	return all_events


## La competence d'index donne de l'unite active est-elle utilisable (index valide + recharge 0).
func can_use(index: int) -> bool:
	if active.is_empty():
		return false
	var skills: Array = active.get("skills", [])
	return index >= 0 and index < skills.size() and Unit.cooldown(active, index) == 0


## Cibles valides pour la competence d'index donne de l'unite active.
## Logique de camp du Java : une competence "ennemis" touche le camp adverse a l'attaquant,
## une competence "allies" touche le camp de l'attaquant (soi inclus pour ALLY/ALL_ALLIES/SELF).
func valid_targets(index: int) -> Array:
	if active.is_empty():
		return []
	var skills: Array = active.get("skills", [])
	if index < 0 or index >= skills.size():
		return []
	var target: String = str(skills[index].get("target", ""))
	var pool: Array
	if target == Data.TGT_SELF:
		pool = [active]
	else:
		var targets_enemies: bool = Data.targets_enemies(target)
		var active_ally: bool = bool(active.get("ally", false))
		pool = enemies if targets_enemies == active_ally else allies
	var r: Array = []
	for u: Dictionary in pool:
		if Unit.is_alive(u):
			r.append(u)
	return r


## Previsualisation des n prochains tours (simulation sur copies des jauges).
func preview_turn_order(count: int) -> Array:
	var units: Array = _living()
	var atb: Array = []
	var spd: Array = []
	for u: Dictionary in units:
		atb.append(float(u.get("atb", 0.0)))
		spd.append(float(Unit.spd(u)))
	var order: Array = []
	var guard := 0
	while order.size() < count and not units.is_empty():
		guard += 1
		if guard > 500:
			break
		var best := -1
		for i: int in range(atb.size()):
			if atb[i] < ATB_READY:
				continue
			if best < 0 or atb[i] > atb[best] or (atb[i] == atb[best] and spd[i] > spd[best]):
				best = i
		if best < 0:
			for i: int in range(atb.size()):
				atb[i] += spd[i] * ATB_PER_SPD
			continue
		order.append(str(units[best].get("id", "")))
		atb[best] = maxf(0.0, atb[best] - ATB_READY)
	return order


# ---------------------------------------------------------------- internes

## Cherche l'unite prete (ticks si besoin) puis traite le debut de tour.
## Renvoie faux si le tour est perdu (mort au depart de tour, controle, ou limite de tours).
func _begin_turn(out: Array) -> bool:
	turn_count += 1
	if turn_count > MAX_TURNS:
		_finish(false, out)
		return false
	var next_unit: Dictionary = {}
	while next_unit.is_empty():
		next_unit = _ready_unit()
		if next_unit.is_empty():
			_tick()
	active = next_unit
	out.append(Ev.turn_started(str(active.get("id", ""))))
	var disabled: String = Fx.start_of_turn(active, out)
	_announce_deaths(out)
	if not Unit.is_alive(active) or disabled != "":
		if Unit.is_alive(active):
			out.append(Ev.turn_skipped(str(active.get("id", "")), disabled))
		_end_turn(-1, out)
		return false
	return true


func _tick() -> void:
	for u: Dictionary in _living():
		u["atb"] = float(u.get("atb", 0.0)) + float(Unit.spd(u)) * ATB_PER_SPD


## L'unite vivante prete ayant la jauge la plus haute (egalite : la plus rapide).
func _ready_unit() -> Dictionary:
	var best: Dictionary = {}
	for u: Dictionary in _living():
		if float(u.get("atb", 0.0)) < ATB_READY:
			continue
		if best.is_empty() or float(u.get("atb", 0.0)) > float(best.get("atb", 0.0)) \
				or (float(u.get("atb", 0.0)) == float(best.get("atb", 0.0)) and Unit.spd(u) > Unit.spd(best)):
			best = u
	return best


func _perform(skill_index: int, target_id: String, out: Array) -> void:
	var u: Dictionary = active
	var skills: Array = u.get("skills", [])
	if skill_index < 0 or skill_index >= skills.size():
		return
	var s: Dictionary = skills[skill_index]
	var targets: Array = _resolve_targets(u, s, target_id)
	var ids: Array = []
	for t: Dictionary in targets:
		ids.append(str(t.get("id", "")))
	out.append(Ev.skill_used(str(u.get("id", "")), skill_index, str(s.get("name", "")), ids))
	for t: Dictionary in targets:
		if Data.is_damage(s):
			_hit_target(u, t, s, out)
		if not Unit.is_alive(t):
			continue
		if Data.is_heal(s):
			Fx.heal(t, int(roundi(float(Unit.max_hp(t)) * float(s.get("heal", 0)) / 100.0)), out)
		for e: Dictionary in s.get("effects", []):
			Fx.apply(u, t, e, rng, out)
		if int(s.get("atb", 0)) != 0 and str(t.get("id", "")) != str(u.get("id", "")):
			t["atb"] = minf(ATB_READY, float(t.get("atb", 0.0)) + float(s.get("atb", 0)))
			out.append(Ev.atb_changed(str(t.get("id", "")), float(t.get("atb", 0.0))))
	_announce_deaths(out)
	_end_turn(skill_index, out)


func _hit_target(attacker: Dictionary, target: Dictionary, s: Dictionary, out: Array) -> void:
	var hits: int = maxi(1, int(s.get("hits", 1)))
	for i: int in range(hits):
		if not Unit.is_alive(target):
			break
		var r: Dictionary = Calc.compute(attacker, target, s, rng)
		_deal_damage(str(attacker.get("id", "")), target, r, Ev.DAMAGE_SKILL, out)
	var counter: Dictionary = Unit.effect_of(target, "COUNTER")
	if not counter.is_empty() and Unit.is_alive(target) and Unit.is_alive(attacker) \
			and bool(target.get("ally", false)) != bool(attacker.get("ally", false)):
		var r2: Dictionary = Calc.compute_full(target, attacker, float(counter.get("value", 0)) / 100.0, false, false, rng)
		_deal_damage(str(target.get("id", "")), attacker, r2, Ev.DAMAGE_COUNTER, out)


func _deal_damage(source_id: String, target: Dictionary, r: Dictionary, kind: String, out: Array) -> void:
	var amount: int = int(r.get("amount", 0))
	var absorbed: int = Fx.absorb_with_shield(target, amount, out)
	Unit.apply_damage(target, amount - absorbed)
	out.append(Ev.damage_dealt(source_id, str(target.get("id", "")), amount, absorbed,
		bool(r.get("crit", false)), str(r.get("relation", "NEUTRAL")), bool(r.get("glancing", false)),
		int(target.get("hp", 0)), kind))


func _resolve_targets(u: Dictionary, s: Dictionary, target_id: String) -> Array:
	active = u
	var skills: Array = u.get("skills", [])
	var index: int = skills.find(s)
	var valid: Array = valid_targets(index)
	if Data.is_multi_target(str(s.get("target", ""))):
		return valid
	for t: Dictionary in valid:
		if str(t.get("id", "")) == target_id:
			return [t]
	return valid if valid.is_empty() else [valid[0]]


func _end_turn(used_skill: int, out: Array) -> void:
	var u: Dictionary = active
	active = {}
	u["atb"] = maxf(0.0, float(u.get("atb", 0.0)) - ATB_READY)
	var cds: Array = u.get("cooldowns", [])
	for i: int in range(cds.size()):
		if int(cds[i]) > 0:
			cds[i] = int(cds[i]) - 1
	if used_skill >= 0:
		var skills: Array = u.get("skills", [])
		if used_skill < skills.size():
			Unit.set_cooldown(u, used_skill, int(skills[used_skill].get("cooldown", 0)))
	_check_end(out)


func _announce_deaths(out: Array) -> void:
	for a: Dictionary in allies:
		if Unit.announce_death(a):
			out.append(Ev.unit_died(str(a.get("id", ""))))
	for e: Dictionary in enemies:
		if Unit.announce_death(e):
			out.append(Ev.unit_died(str(e.get("id", ""))))


func _check_end(out: Array) -> void:
	if over:
		return
	if _living_of(allies).is_empty():
		_finish(false, out)
	elif _living_of(enemies).is_empty():
		out.append(Ev.wave_cleared(wave_index + 1))
		if wave_index + 1 >= waves.size():
			_finish(true, out)
		else:
			for a: Dictionary in allies:
				Fx.clear_all(a, out)
			_start_wave(wave_index + 1, out)


func _finish(won: bool, out: Array) -> void:
	over = true
	victory = won
	active = {}
	out.append(Ev.battle_ended(won))


func _start_wave(index: int, out: Array) -> void:
	wave_index = index
	enemies = waves[index] if index < waves.size() else []
	out.append(Ev.wave_started(index + 1, waves.size(), _snapshots(allies), _snapshots(enemies)))


func _living() -> Array:
	var r: Array = _living_of(allies)
	r.append_array(_living_of(enemies))
	return r


func _living_of(units: Array) -> Array:
	var r: Array = []
	for u: Dictionary in units:
		if Unit.is_alive(u):
			r.append(u)
	return r


func _snapshots(units: Array) -> Array:
	var r: Array = []
	for u: Dictionary in units:
		r.append(Ev.snapshot(u))
	return r
