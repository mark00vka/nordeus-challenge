class_name DB

static var moves : Dictionary[String, Move] = {}
static var enemies : Dictionary[String, EnemyDef] = {}

static func populate_from_run_config(cfg: Dictionary) -> void:
	moves.clear()
	enemies.clear()

	var moves_dict : Dictionary = cfg.get("moves", {})
	for move_name in moves_dict:
		moves[move_name] = _build_move(move_name, moves_dict[move_name])

	var enemies_dict : Dictionary = cfg.get("monsters", {})
	for enemy_id in enemies_dict:
		enemies[enemy_id] = _build_enemy_def(enemy_id, enemies_dict[enemy_id])

static func _build_move(name: String, data: Dictionary) -> Move:
	var move_effects : Array[Move.MoveEffect] = []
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
			
		var special = ed.get("special") 
		if special is String and special != "":
			eff.set_special(_special_from_str(special))
			
		var target := _target_from_str(ed.get("target", "enemy"))
		move_effects.append(Move.MoveEffect.new(eff, target))
		
	return Move.new(name, move_effects, int(data.get("icon_index", 1)))

static func _build_enemy_def(enemy_id: String, data: Dictionary) -> EnemyDef:
	var s : Dictionary = data.get("stats", {})
	var enemy_moves : Array[String] = []
	for m in data.get("moves", []):
		enemy_moves.append(m)
	return EnemyDef.new(
		data.get("display_name", enemy_id),
		int(s.get("health", 1)),
		int(s.get("attack", 0)),
		int(s.get("defense", 0)),
		int(s.get("magic", 0)),
		enemy_moves,
		EnemyVisuals.region_for(enemy_id))

static func _stat_from_str(s: String) -> Effect.Stat:
	match s:
		"health": return Effect.Stat.HEALTH
		"attack": return Effect.Stat.ATTACK
		"defense": return Effect.Stat.DEFENSE
		"magic": return Effect.Stat.MAGIC
	return Effect.Stat.NONE
	
static func _special_from_str(s: String) -> Effect.Special:
	match s:
		"burn": return Effect.Special.BURN
		"bleed": return Effect.Special.BLEED
	return Effect.Special.NONE

static func _target_from_str(s: String) -> Move.Target:
	match s:
		"self": return Move.Target.SELF
		"enemy": return Move.Target.ENEMY
	return Move.Target.ENEMY

static func stat_to_str(stat: Effect.Stat) -> String:
	match stat:
		Effect.Stat.HEALTH: return "health"
		Effect.Stat.ATTACK: return "attack"
		Effect.Stat.DEFENSE: return "defense"
		Effect.Stat.MAGIC: return "magic"
	return ""
