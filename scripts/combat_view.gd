extends Node2D

const ATTACK_UP = preload("uid://cok61nq7e8d7a")
const MAGIC_UP = preload("uid://mfhtcytcknmq")
const HEALTH_UP = preload("uid://it533c10pqqk")
const DEFENSE_UP = preload("uid://cvbj5ogrs5jr3")
const ATTACK_DOWN = preload("uid://b40nf32fm2im7")
const MAGIC_DOWN = preload("uid://qkoj8k8l8yja")
const HEALTH_DOWN = preload("uid://dkofa0208w65g")
const DEFENSE_DOWN = preload("uid://bmxxuudo5n87i")

@export var hero : Hero
@export var enemy : Enemy
@export var hero_moves_view : MovesView

func _ready() -> void:
	for i in hero.moves.size():
		hero_moves_view.set_move(i, hero.moves[i])

	var sequence := CombatSequence.new(hero, enemy)
	add_child(sequence)


func _on_effect_applied(effect: Effect) -> void:
	if effect.effective_value == 0: queue_free()
	
	var up = effect.effective_value > 0
	
	match effect.affected_stat:
		Effect.Stat.HEALTH: 
			queue_free()
			#texture = HEALTH_UP if up else HEALTH_DOWN
		Effect.Stat.ATTACK: texture = ATTACK_UP if up else ATTACK_DOWN
		Effect.Stat.DEFENSE: texture = DEFENSE_UP if up else DEFENSE_DOWN
		Effect.Stat.MAGIC: texture = MAGIC_UP if up else MAGIC_DOWN

	$Label.text = "%s%d" % ["+" if up else "", effect.effective_value]
