class_name LogFormatter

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

static func _skill_key(skill: Skill) -> String:
	for key in DB.skills:
		if DB.skills[key] == skill:
			return key
	return "<unknown>"

static func combat_start(player: Entity, enemy: Entity) -> String:
	return "=== Combat start: Player (%s) vs Enemy (%s) ===" % [_stats(player), _stats(enemy)]

static func turn_end(turn: int, player: Entity, enemy: Entity) -> String:
	return "[Turn %d end] Player %s · Enemy %s" % [turn, _stats(player), _stats(enemy)]

static func skill_cast(turn: int, skill: Skill, source: Entity, target: Entity) -> String:
	var actor := source.name
	var only_self := true
	for se in skill.effects:
		if se.target != Skill.Target.SELF:
			only_self = false
			break
	var headline : String = "self" if only_self else target.name
	if not only_self:
		headline = _cap(headline)
	return "[Turn %d] %s used %s on %s" % [turn, _cap(actor), _skill_key(skill), headline]

static func effect_resolved(turn: int, eff: Effect, source: Entity, recipient: Entity, before: int) -> String:
	var actor := source.name
	var recipient_name := recipient.name
	var after := before + eff.effective_value
	var amount := eff.effective_value

	if eff.affected_stat == Effect.Stat.HEALTH:
		if amount < 0:
			return "[Turn %d]   → %s dealt %d damage to %s (HP %d → %d)" % [
				turn, _cap(actor), -amount, _cap(recipient_name), before, after]
		elif amount > 0:
			return "[Turn %d]   → %s healed %s for %d (HP %d → %d)" % [
				turn, _cap(actor), _tgt(actor, recipient_name), amount, before, after]
		else:
			return "[Turn %d]   → %s's effect on %s had no impact" % [
				turn, _cap(actor), _cap(recipient_name)]

	var stat_label := _stat_name(eff.affected_stat)
	var sign : String = "+" if amount >= 0 else ""
	var verb : String = "buffed" if amount >= 0 else "debuffed"
	var duration : String = "%d turn(s)" % eff.turns_left if eff.turns_left > 0 else "permanently"
	return "[Turn %d]   → %s %s %s: %s%d %s for %s (%s %d → %d)" % [
		turn, _cap(actor), verb, _tgt(actor, recipient_name),
		sign, amount, stat_label, duration, stat_label, before, after]

static func effect_expired(turn: int, eff: Effect, owner: Entity) -> String:
	var owner_name := owner.name
	var sign : String = "+" if eff.effective_value >= 0 else ""
	return "[Turn %d]   → %s's %s%d %s wore off" % [
		turn, _cap(owner_name), sign, eff.effective_value, _stat_name(eff.affected_stat)]

static func entity_died(turn: int, entity: Entity) -> String:
	return "[Turn %d] *** %s died ***" % [turn, _cap(entity.name)]


# --- on-screen variants (no [Turn N], inline icon for skills) ---

static func _icon_bb(tex: Texture2D) -> String:
	if tex == null or tex.resource_path.is_empty():
		return ""
	return "[img]%s[/img]" % [tex.resource_path]

static func skill_cast_screen(skill: Skill, source: Entity, target: Entity) -> String:
	var actor := source.name
	var icon := _icon_bb(skill.icon32)
	return "%s used %s %s" % [_cap(actor), icon, _skill_key(skill)]

static func effect_resolved_screen(eff: Effect, source: Entity, recipient: Entity, before: int) -> String:
	var actor := source.name
	var recipient_name := recipient.name
	var after := before + eff.effective_value
	var amount := eff.effective_value

	if eff.affected_stat == Effect.Stat.HEALTH:
		if amount < 0:
			return "  → %s dealt %d damage to %s (HP %d → %d)" % [
				_cap(actor), -amount, _cap(recipient_name), before, after]
		elif amount > 0:
			return "  → %s healed %s for %d (HP %d → %d)" % [
				_cap(actor), _tgt(actor, recipient_name), amount, before, after]
		else:
			return "  → %s's effect on %s had no impact" % [
				_cap(actor), _cap(recipient_name)]

	var stat_label := _stat_name(eff.affected_stat)
	var sign : String = "+" if amount >= 0 else ""
	var verb : String = "buffed" if amount >= 0 else "debuffed"
	var duration : String = "%d turn(s)" % eff.turns_left if eff.turns_left > 0 else "permanently"
	return "  → %s %s %s: %s%d %s for %s (%s %d → %d)" % [
		_cap(actor), verb, _tgt(actor, recipient_name),
		sign, amount, stat_label, duration, stat_label, before, after]

static func effect_expired_screen(eff: Effect, owner: Entity) -> String:
	var owner_name := owner.name
	var sign : String = "+" if eff.effective_value >= 0 else ""
	return "  → %s's %s%d %s wore off" % [
		_cap(owner_name), sign, eff.effective_value, _stat_name(eff.affected_stat)]

static func entity_died_screen(entity: Entity) -> String:
	return "*** %s died ***" % _cap(entity.name)
