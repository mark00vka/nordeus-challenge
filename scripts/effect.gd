class_name Effect
extends RefCounted

enum Stat {NONE, HEALTH, ATTACK, DEFENSE, MAGIC}

const BASE_STAT := 5
const STAT_SCALE := 0.25

var stat_affected := Stat.NONE
var scale := Stat.NONE
var value : int
var source : Entity
var turns_left : int = -1

func _init(val: int, stat: Effect.Stat) -> void:
	value = val
	stat_affected = stat

func set_scale(s: Effect.Stat) -> Effect:
	scale = s
	return self

func set_temporary(turns: int) -> Effect:
	turns_left = turns
	return self

func duplicate() -> Effect:
	var e := Effect.new(value, stat_affected)
	e.scale = scale
	e.turns_left = turns_left
	e.source = source
	return e

func compute_amount(src: Entity) -> int:
	var multiplier := 1.0
	if src != null:
		match scale:
			Stat.HEALTH: multiplier += (src.health.effected_value - BASE_STAT) * STAT_SCALE
			Stat.ATTACK: multiplier += (src.attack.effected_value - BASE_STAT) * STAT_SCALE
			Stat.DEFENSE: multiplier += (src.defense.effected_value - BASE_STAT) * STAT_SCALE
			Stat.MAGIC: multiplier += (src.magic.effected_value - BASE_STAT) * STAT_SCALE
	return int(value * multiplier)
