class_name DB

static var skills : Dictionary[String, Skill] = {}
static var enemies : Dictionary[String, EnemyDef] = {}

static func populate_from_run_config(cfg: Dictionary) -> void:
	skills.clear()
	enemies.clear()

	var moves_dict : Dictionary = cfg.get("moves", {})
	for move_name in moves_dict:
		skills[move_name] = _build_skill(move_name, moves_dict[move_name])

	var monsters_dict : Dictionary = cfg.get("monsters", {})
	for monster_id in monsters_dict:
		enemies[monster_id] = _build_enemy_def(monster_id, monsters_dict[monster_id])

static func _build_skill(name: String, data: Dictionary) -> Skill:
	var skill_effects : Array[Skill.SkillEffect] = []
	for ed in data.get("effects", []):
		var stat := _stat_from_str(ed.get("stat", ""))
		var value : float = ed.get("value", 0)
		var eff := Effect.new(value, stat)
		var scale_raw = ed.get("scale")
		if scale_raw is String and scale_raw != "":
			eff.set_scale(_stat_from_str(scale_raw))
		var duration : int = int(ed.get("duration", -1))
		if duration > 0:
			eff.set_temporary(duration)
		var target := _target_from_str(ed.get("target", "enemy"))
		skill_effects.append(Skill.SkillEffect.new(eff, target))
	return Skill.new(name, skill_effects, int(data.get("icon_index", 1)))

static func _build_enemy_def(monster_id: String, data: Dictionary) -> EnemyDef:
	var s : Dictionary = data.get("stats", {})
	var moves : Array[String] = []
	for m in data.get("moves", []):
		moves.append(m)
	return EnemyDef.new(
		data.get("display_name", monster_id),
		int(s.get("health", 1)),
		int(s.get("attack", 0)),
		int(s.get("defense", 0)),
		int(s.get("magic", 0)),
		moves,
		MonsterVisuals.region_for(monster_id))

static func _stat_from_str(s: String) -> Effect.Stat:
	match s:
		"health": return Effect.Stat.HEALTH
		"attack": return Effect.Stat.ATTACK
		"defense": return Effect.Stat.DEFENSE
		"magic": return Effect.Stat.MAGIC
	return Effect.Stat.NONE

static func _target_from_str(s: String) -> Skill.Target:
	match s:
		"self": return Skill.Target.SELF
		"enemy": return Skill.Target.ENEMY
	return Skill.Target.ENEMY

static func stat_to_str(stat: Effect.Stat) -> String:
	match stat:
		Effect.Stat.HEALTH: return "health"
		Effect.Stat.ATTACK: return "attack"
		Effect.Stat.DEFENSE: return "defense"
		Effect.Stat.MAGIC: return "magic"
	return ""
