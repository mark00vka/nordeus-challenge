class_name Effect
extends RefCounted

enum Stat {NONE, HEALTH, ATTACK, DEFENSE, MAGIC}
enum Special {NONE, BLEED, BURN}

var affected_stat := Stat.NONE
var scale := Stat.NONE
var special := Special.NONE
var base_value : float
var effective_value : int
var source : Entity
var target : Entity
var turns_left : int = -1
var first_time : bool = true

func _init(val: float, stat: Effect.Stat) -> void:
	base_value = val
	affected_stat = stat

func tick() -> void:
	match special:
		Special.BLEED, Special.BURN:
			apply(target)
			EventBus.effect_ticked.emit(self)

func set_scale(s: Effect.Stat) -> Effect:
	scale = s
	return self

func set_temporary(turns: int) -> Effect:
	turns_left = turns
	return self

func set_special(s: Effect.Special) -> Effect:
	special = s
	return self

func duplicate() -> Effect:
	var e := Effect.new(base_value, affected_stat)
	e.scale = scale
	e.special = special
	e.turns_left = turns_left
	e.source = source
	return e

func apply(entity: Entity) -> void:
	target = entity
	if first_time:
		_compute_effective_value()
		first_time = false
		EventBus.effect_applied.emit(self)
		
		if special != Special.NONE: return
		
	target.get_stat(affected_stat).effective_value += effective_value

func remove() -> void:
	target.get_stat(affected_stat).effective_value -= effective_value

func _compute_effective_value() -> void:
	var value := base_value
	var sgn = sign(base_value)
	if scale and source:
		value *= source.get_stat(scale).effective_value
		if scale == Stat.ATTACK:
			value -= sgn * target.get_stat(Stat.DEFENSE).effective_value
			
	if sgn > 0: value = max(0, value)
	else: value = min(0, value)

	if affected_stat == Stat.HEALTH and sgn > 0 and target:
		var hp := target.health
		value = min(value, hp.base_value - hp.effective_value)

	effective_value = int(value)
	
