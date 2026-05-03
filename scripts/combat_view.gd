extends Node2D

const ATTACK_UP = preload("uid://cok61nq7e8d7a")
const MAGIC_UP = preload("uid://mfhtcytcknmq")
const HEALTH_UP = preload("uid://it533c10pqqk")
const DEFENSE_UP = preload("uid://cvbj5ogrs5jr3")
const ATTACK_DOWN = preload("uid://b40nf32fm2im7")
const MAGIC_DOWN = preload("uid://qkoj8k8l8yja")
const HEALTH_DOWN = preload("uid://dkofa0208w65g")
const DEFENSE_DOWN = preload("uid://bmxxuudo5n87i")
const BLEED = preload("uid://t5pgbvt7236l")
const BURN = preload("uid://2km0je84i2c2")

const EFFECT_PARTICLES = preload("uid://q160c5wxgeia")

@export var hero : Hero
@export var enemy : Enemy
@export var hero_moves_view : MovesView

var _persistent_particles : Dictionary = {}

func _ready() -> void:
	for i in hero.moves.size():
		hero_moves_view.set_move(i, hero.moves[i])

	var sequence := CombatSequence.new(hero, enemy)
	add_child(sequence)

	EventBus.effect_applied.connect(_on_effect_applied)
	EventBus.effect_expired.connect(_on_effect_expired)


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

	if effect.special != Effect.Special.NONE:
		var tex : Texture2D
		var dir_y : float
		match effect.special:
			Effect.Special.BLEED:
				tex = BLEED
				dir_y = 1
			Effect.Special.BURN:
				tex = BURN
				dir_y = -1
		front_particles.texture = tex
		back_particles.texture = tex
		front_particles.direction.y = dir_y
		back_particles.direction.y = dir_y
		front_particles.restart()
		back_particles.restart()

		_spawn_persistent_particles(effect, e, tex, dir_y)

		e.self_modulate.r = 3.0
		_shake_entity(e)
		await get_tree().create_timer(0.4).timeout
		e.self_modulate = Color(1, 1, 1)
		return

	if effect.effective_value == 0: return
	var up = effect.effective_value > 0

	if effect.affected_stat == Effect.Stat.HEALTH:
		if up: e.self_modulate.g = 2.0
		else:
			e.self_modulate.r = 3.0
			_shake_entity(e)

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


func _spawn_persistent_particles(effect: Effect, e: Entity, tex: Texture2D, dir_y: float) -> void:
	var pf: CPUParticles2D = EFFECT_PARTICLES.instantiate()
	var pb: CPUParticles2D = EFFECT_PARTICLES.instantiate()
	e.add_child(pf)
	e.add_child(pb)
	
	pb.show_behind_parent = true
	for p in [pf, pb]:
		p.texture = tex
		p.direction.y = dir_y
		p.one_shot = false
		p.emitting = true
		p.amount /= 3
	_persistent_particles[effect] = [pf, pb]


func _shake_entity(e: Entity) -> void:
	var tween := create_tween()
	for i in 5:
		var off := Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0))
		tween.tween_property(e, "offset", off, 0.04)
	tween.tween_property(e, "offset", Vector2.ZERO, 0.04)


func _on_effect_expired(_turn: int, effect: Effect, _owner: Entity) -> void:
	if not _persistent_particles.has(effect): return
	for p in _persistent_particles[effect]:
		if is_instance_valid(p):
			p.queue_free()
	_persistent_particles.erase(effect)
