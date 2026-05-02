class_name Enemy
extends Entity

var moves : Array[Move]

func _ready() -> void:
	var id := GameManager.current_enemy_id

	var d := DB.enemies[id]
	init_stats(d.health, d.attack, d.defense, d.magic)
	name = d.display_name

	moves.clear()
	for mid in d.move_ids:
		moves.append(DB.moves[mid])

	var atlas := (self as Sprite2D).texture as AtlasTexture
	atlas.region = d.texture_region

func init_stats(h: int, a: int, d: int, m: int) -> void:
	var lvl := GameManager.enemy_level(GameManager.current_enemy_id)
	var mul = 1.2 ** (lvl - 1)
	h = int(h * mul)
	a = int(a * mul)
	d = int(d * mul)
	m = int(m * mul)
	super.init_stats(h, a, d, m)

func next_move(hero: Hero, turn: int) -> Move:
	if moves.is_empty():
		return null

	var state := _build_state(hero, turn)
	var move_name : String = await ApiClient.request_enemy_move(state)
	if move_name != "" and DB.moves.has(move_name):
		return DB.moves[move_name]

	push_warning("[Enemy] Falling back to random move (server returned '%s')" % move_name)
	return moves[randi() % moves.size()]

func _build_state(hero: Hero, turn: int) -> Dictionary:
	return {
		"monster_id": GameManager.current_enemy_id,
		"turn": turn,
		"monster": _serialize_self(),
		"hero": _serialize_entity(hero),
	}

func _serialize_self() -> Dictionary:
	var move_names : Array[String] = []
	for m in moves:
		move_names.append(m.name)
	var d := _serialize_entity(self)
	d["moveset"] = move_names
	return d

static func _serialize_entity(entity: Entity) -> Dictionary:
	return {
		"hp": entity.health.effective_value,
		"max_hp": entity.health.base_value,
		"attack": entity.attack.effective_value,
		"defense": entity.defense.effective_value,
		"magic": entity.magic.effective_value,
		"active_effects": _serialize_active_effects(entity),
	}

static func _serialize_active_effects(entity: Entity) -> Array:
	var out : Array = []
	for e in entity.effects:
		# Skip already-applied permanent deltas (HP damage/heal) — they aren't
		# "active" buffs the AI needs to reason about.
		if e.turns_left < 0:
			continue
		out.append({
			"stat": DB.stat_to_str(e.affected_stat),
			"value": e.effective_value,
			"turns_left": e.turns_left,
		})
	return out
