extends Node2D

const ATTACK_UP = preload("uid://cok61nq7e8d7a")
const MAGIC_UP = preload("uid://mfhtcytcknmq")
const HEALTH_UP = preload("uid://it533c10pqqk")
const DEFENSE_UP = preload("uid://cvbj5ogrs5jr3")
const ATTACK_DOWN = preload("uid://b40nf32fm2im7")
const MAGIC_DOWN = preload("uid://qkoj8k8l8yja")
const HEALTH_DOWN = preload("uid://dkofa0208w65g")
const DEFENSE_DOWN = preload("uid://bmxxuudo5n87i")

const EFFECT_PARTICLES = preload("uid://q160c5wxgeia")

@export var hero : Hero
@export var enemy : Enemy
@export var hero_moves_view : MovesView

func _ready() -> void:
	for i in hero.moves.size():
		hero_moves_view.set_move(i, hero.moves[i])

	var sequence := CombatSequence.new(hero, enemy)
	add_child(sequence)
	
	EventBus.effect_applied.connect(_on_effect_applied)


func _on_effect_applied(effect: Effect) -> void:
	var e : Entity = effect.target
	
	var front_particles: CPUParticles2D = EFFECT_PARTICLES.instantiate()
	var back_particles: CPUParticles2D = EFFECT_PARTICLES.instantiate()
	add_child(front_particles)
	add_child(back_particles)
	
	front_particles.global_position = e.global_position
	back_particles.global_position = e.global_position
	back_particles.show_behind_parent = true
	
	front_particles.finished.connect(front_particles.queue_free)
	back_particles.finished.connect(back_particles.queue_free)
	
	if effect.effective_value == 0: return
	var up = effect.effective_value > 0
	
	if effect.affected_stat == Effect.Stat.HEALTH: 
		if up: e.self_modulate.g = 2.0
		else: e.self_modulate.r = 3.0
		
		await get_tree().create_timer(0.4).timeout
		e.self_modulate = Color(1, 1, 1)
		return
	
	match effect.affected_stat:
		Effect.Stat.ATTACK: 
			front_particles.texture = ATTACK_UP if up else ATTACK_DOWN
			back_particles.texture = ATTACK_UP if up else ATTACK_DOWN
		Effect.Stat.DEFENSE: 
			front_particles.texture = DEFENSE_UP if up else DEFENSE_DOWN
			back_particles.texture = DEFENSE_UP if up else DEFENSE_DOWN
		Effect.Stat.MAGIC: 
			front_particles.texture = MAGIC_UP if up else MAGIC_DOWN
			back_particles.texture = MAGIC_UP if up else MAGIC_DOWN
			
	front_particles.direction.y = -1 if up else 1
	back_particles.direction.y = -1 if up else 1
	front_particles.restart()
	back_particles.restart()
