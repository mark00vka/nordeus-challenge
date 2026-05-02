class_name CombatSequence
extends Node

const TURN_TIME_DELAY := 2

var hero : Hero
var enemy : Enemy
var combat_over : bool = false
var turn : int = 0

func _init(h: Hero, e: Enemy) -> void:
	hero = h
	enemy = e

func _ready() -> void:
	hero.reset_for_combat()
	enemy.reset_for_combat()
	EventBus.combat_started.emit(hero, enemy)
	EventBus.stats_changed.emit()
	_run()

func _run() -> void:
	while not combat_over:
		hero_turn()
		var h_move: Move = await EventBus.hero_move_pressed
		_cast_hero(h_move)
		if _check_deaths():
			break

		await get_tree().create_timer(TURN_TIME_DELAY).timeout

		var e_move: Move = await enemy_turn()
		if e_move != null:
			_cast_enemy(e_move)
			if _check_deaths():
				break

		_tick(hero)
		_tick(enemy)

		if _check_deaths():
			break

		EventBus.stats_changed.emit()
		EventBus.turn_ended.emit(turn, hero, enemy)

		#await get_tree().create_timer(TURN_TIME_DELAY).timeout

func hero_turn() -> void:
	turn += 1
	EventBus.turn_started.emit(turn)

func enemy_turn() -> Move:
	return await enemy.next_move(hero, turn)

func _cast_hero(move: Move) -> void:
	_cast(hero, enemy, move)

func _cast_enemy(move: Move) -> void:
	_cast(enemy, hero, move)

func _cast(source: Entity, target: Entity, move: Move) -> void:
	EventBus.move_used.emit(move)
	EventBus.move_cast.emit(turn, move, source, target)

	for se in move.effects:
		var recipient : Entity = source if se.target == Move.Target.SELF else target
		var eff : Effect = se.effect.duplicate()

		eff.source = source
		var before := recipient.get_stat(eff.affected_stat).effective_value
		recipient.apply_effect(eff)
		EventBus.effect_resolved.emit(turn, eff, source, recipient, before)

	EventBus.stats_changed.emit()

func _tick(entity: Entity) -> void:
	for e in entity.effects:
		if e.turns_left < 0: continue
		if e.turns_left <= 0:
			EventBus.effect_expired.emit(turn, e, entity)
	entity.tick_effects()

func _check_deaths() -> bool:
	if hero.health.effective_value <= 0:
		combat_over = true
		EventBus.entity_died.emit(turn, hero)
		EventBus.stats_changed.emit()
		EventBus.hero_died.emit()
		return true

	if enemy.health.effective_value <= 0:
		combat_over = true
		EventBus.entity_died.emit(turn, enemy)
		EventBus.stats_changed.emit()
		EventBus.enemy_died.emit()
		return true
	return false
