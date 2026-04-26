class_name Entity
extends Node

var health : Health
var attack : Attack
var defense : Defense
var magic : Magic

var effects : Array[Effect]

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
	health.effected_value = health.base_value
	attack.effected_value = attack.base_value
	defense.effected_value = defense.base_value
	magic.effected_value = magic.base_value
	effects.clear()

func apply_effect(e: Effect) -> void:
	var amount := e.compute_amount(e.source)
	if e.stat_affected == Effect.Stat.HEALTH:
		health.effected_value = clampi(
			health.effected_value + amount, 0, health.base_value)
		return
	if e.turns_left > 0:
		effects.append(e)
		recompute_buffed_stats()
	else:
		var stat := _get_stat(e.stat_affected)
		if stat != null:
			stat.base_value += amount
			stat.effected_value += amount

func recompute_buffed_stats() -> void:
	attack.effected_value = attack.base_value
	defense.effected_value = defense.base_value
	magic.effected_value = magic.base_value
	for e in effects:
		var stat := _get_stat(e.stat_affected)
		if stat != null:
			stat.effected_value += e.compute_amount(e.source)

func tick_effects() -> void:
	var remaining : Array[Effect] = []
	for e in effects:
		e.turns_left -= 1
		if e.turns_left > 0:
			remaining.append(e)
	effects = remaining
	recompute_buffed_stats()

func _get_stat(s: Effect.Stat) -> Stat:
	match s:
		Effect.Stat.HEALTH: return health
		Effect.Stat.ATTACK: return attack
		Effect.Stat.DEFENSE: return defense
		Effect.Stat.MAGIC: return magic
	return null
