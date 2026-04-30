class_name Effect
extends RefCounted

enum Stat {NONE, HEALTH, ATTACK, DEFENSE, MAGIC}

const BASE_STAT := 0
const STAT_SCALE := 1

var affected_stat := Stat.NONE
var scale := Stat.NONE
var base_value : int
var effective_value : int
var source : Entity
var target : Entity
var turns_left : int = -1
var first_time : bool = true

func _init(val: int, stat: Effect.Stat) -> void:
	base_value = val
	affected_stat = stat

func set_scale(s: Effect.Stat) -> Effect:
	scale = s
	return self

func set_temporary(turns: int) -> Effect:
	turns_left = turns
	return self

func duplicate() -> Effect:
	var e := Effect.new(base_value, affected_stat)
	e.scale = scale
	e.turns_left = turns_left
	e.source = source
	return e

func apply(entity: Entity) -> void:
	target = entity
	if first_time:
		_compute_effective_value()
		first_time = false
		EventBus.effect_applied.emit(self)
	target.get_stat(affected_stat).effective_value += effective_value

func remove() -> void:
	target.get_stat(affected_stat).effective_value -= effective_value

func _compute_effective_value() -> void:
	effective_value = base_value
	var sgn = sign(base_value)
	if scale and source:
		effective_value += sgn * (source.get_stat(scale).effective_value - BASE_STAT) * STAT_SCALE
		if scale == Stat.ATTACK:
			effective_value -= sgn * (target.get_stat(Stat.DEFENSE).effective_value - BASE_STAT) * STAT_SCALE
			
	if sgn > 0: effective_value = max(0, effective_value)
	else: effective_value = min(0, effective_value)
	
