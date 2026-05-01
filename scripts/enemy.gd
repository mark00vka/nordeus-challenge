class_name Enemy
extends Entity

var skills : Array[Skill]

func _ready() -> void:
	var id := GameManager.next_enemy_id
	assert(not id.is_empty() and DB.enemies.has(id),
		"Enemy._ready: GameManager.next_enemy_id missing or unknown")

	var d := DB.enemies[id]
	init_stats(d.health, d.attack, d.defense, d.magic)
	name = d.display_name

	skills.clear()
	for sid in d.skill_ids:
		skills.append(DB.skills[sid])

	var atlas := (self as Sprite2D).texture as AtlasTexture
	atlas.region = d.texture_region

func next_move(player: Player, turn: int) -> Skill:
	if skills.is_empty():
		return null

	var state := _build_state(player, turn)
	var move_name : String = await ApiClient.request_enemy_move(state)
	if move_name != "" and DB.skills.has(move_name):
		return DB.skills[move_name]

	push_warning("[Enemy] Falling back to random move (server returned '%s')" % move_name)
	return skills[randi() % skills.size()]

func _build_state(player: Player, turn: int) -> Dictionary:
	return {
		"monster_id": GameManager.next_enemy_id,
		"turn": turn,
		"monster": _serialize_self(),
		"hero": _serialize_entity(player),
	}

func _serialize_self() -> Dictionary:
	var moves : Array[String] = []
	for s in skills:
		moves.append(s.name)
	var d := _serialize_entity(self)
	d["moveset"] = moves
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
