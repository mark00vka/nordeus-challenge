@abstract
class_name Entity
extends Sprite2D

const XP_FOR_LEVEL = [0, 0,]

var health : Health
var attack : Attack
var defense : Defense
var magic : Magic

var effects : Array[Effect]

var level : int :
	get(): return int(log(xp / 100.0) / log(2))
var xp : int = 0 :
	set(value):
		xp = value

func init_stats(h: int, a: int, d: int, m: int) -> void:
	health = Health.new()
	attack = Attack.new()
	defense = Defense.new()
	magic = Magic.new()
	health.base_value = h
	attack.base_value = a
	defense.base_value = d
	magic.base_value = m
	reset_for_combat()

func reset_for_combat() -> void:
	health.effective_value = health.base_value
	attack.effective_value = attack.base_value
	defense.effective_value = defense.base_value
	magic.effective_value = magic.base_value
	effects.clear()

func apply_effect(e: Effect) -> void:
	e.apply(self)
	effects.append(e)

func recompute_buffed_stats() -> void:
	attack.effective_value = attack.base_value
	defense.effective_value = defense.base_value
	magic.effective_value = magic.base_value
	for e in effects:
		e.apply(self)

func tick_effects() -> void:
	var remaining : Array[Effect] = []
	for e in effects:
		if e.turns_left < 0:
			remaining.append(e)
			continue
			
		e.turns_left -= 1
		if e.turns_left >= 0:
			remaining.append(e)
		else:
			e.remove()
	effects = remaining

func get_stat(s: Effect.Stat) -> Stat:
	match s:
		Effect.Stat.HEALTH: return health
		Effect.Stat.ATTACK: return attack
		Effect.Stat.DEFENSE: return defense
		Effect.Stat.MAGIC: return magic
	return null
