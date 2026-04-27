class_name CombatLog

const _STAT_NAMES := {
	Effect.Stat.NONE: "none",
	Effect.Stat.HEALTH: "health",
	Effect.Stat.ATTACK: "attack",
	Effect.Stat.DEFENSE: "defense",
	Effect.Stat.MAGIC: "magic",
}

static func _stat_name(s: Effect.Stat) -> String:
	return _STAT_NAMES.get(s, "unknown")

static func _cap(name: String) -> String:
	return name.substr(0, 1).to_upper() + name.substr(1)

static func _tgt(actor: String, recipient: String) -> String:
	return "self" if actor == recipient else _cap(recipient)

static func _stats(e: Entity) -> String:
	return "HP %d/%d ATK %d DEF %d MAG %d" % [
		e.health.effective_value, e.health.base_value,
		e.attack.effective_value, e.defense.effective_value, e.magic.effective_value,
	]

static func _stat_on(e: Entity, s: Effect.Stat) -> Stat:
	match s:
		Effect.Stat.HEALTH: return e.health
		Effect.Stat.ATTACK: return e.attack
		Effect.Stat.DEFENSE: return e.defense
		Effect.Stat.MAGIC: return e.magic
	return null

static func _skill_key(skill: Skill) -> String:
	for key in DB.skills:
		if DB.skills[key] == skill:
			return key
	return "<unknown>"

static func read_stat(entity: Entity, stat_enum: Effect.Stat) -> int:
	var s := _stat_on(entity, stat_enum)
	return s.effective_value if s != null else 0

static func combat_start(player: Entity, enemy: Entity) -> void:
	print("=== Combat start: Player (%s) vs Enemy (%s) ===" % [_stats(player), _stats(enemy)])

static func skill_used(turn: int, actor: String, skill: Skill) -> void:
	var only_self := true
	for se in skill.effects:
		if se.target != Skill.Target.SELF:
			only_self = false
			break
	var headline : String = "self" if only_self else ("player" if actor == "enemy" else "enemy")
	if not only_self:
		headline = _cap(headline)
	print("[Turn %d] %s used %s on %s" % [turn, _cap(actor), _skill_key(skill), headline])

static func effect_applied(turn: int, actor: String,
		recipient_entity: Entity, recipient_name: String,
		eff: Effect, before: int) -> void:

	var after := read_stat(recipient_entity, eff.affected_stat)
	var amount := eff.effective_value
	var stat_label := _stat_name(eff.affected_stat)

	if eff.affected_stat == Effect.Stat.HEALTH:
		if amount < 0:
			_damage(turn, actor, recipient_name, -amount, before, after)
		elif amount > 0:
			_heal(turn, actor, recipient_name, amount, before, after)
		else:
			_zero(turn, actor, recipient_name)
		return

	_buff(turn, actor, recipient_name, stat_label, amount, eff.turns_left, before, after)

static func _damage(turn: int, actor: String, recipient: String, amount: int, before: int, after: int) -> void:
	print("[Turn %d]   → %s dealt %d damage to %s (HP %d → %d)" % [
		turn, _cap(actor), amount, _cap(recipient), before, after])

static func _heal(turn: int, actor: String, recipient: String, amount: int, before: int, after: int) -> void:
	print("[Turn %d]   → %s healed %s for %d (HP %d → %d)" % [
		turn, _cap(actor), _tgt(actor, recipient), amount, before, after])

static func _zero(turn: int, actor: String, recipient: String) -> void:
	print("[Turn %d]   → %s's effect on %s had no impact" % [
		turn, _cap(actor), _cap(recipient)])

static func _buff(turn: int, actor: String, recipient: String, stat: String,
		amount: int, turns: int, before: int, after: int) -> void:
	var sign : String = "+" if amount >= 0 else ""
	var verb : String = "buffed" if amount >= 0 else "debuffed"
	var duration : String = "%d turn(s)" % turns if turns > 0 else "permanently"
	print("[Turn %d]   → %s %s %s: %s%d %s for %s (%s %d → %d)" % [
		turn, _cap(actor), verb, _tgt(actor, recipient),
		sign, amount, stat, duration, stat, before, after])

static func buff_expired(turn: int, owner: String, eff: Effect) -> void:
	var sign : String = "+" if eff.effective_value >= 0 else ""
	print("[Turn %d]   → %s's %s%d %s wore off" % [
		turn, _cap(owner), sign, eff.effective_value, _stat_name(eff.affected_stat)])

static func death(turn: int, entity: String) -> void:
	print("[Turn %d] *** %s died ***" % [turn, _cap(entity)])

static func turn_end(turn: int, player: Entity, enemy: Entity) -> void:
	print("[Turn %d end] Player %s · Enemy %s" % [turn, _stats(player), _stats(enemy)])

static func ignored(reason: String) -> void:
	print("(skill press ignored: %s)" % reason)
