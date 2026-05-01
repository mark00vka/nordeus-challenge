class_name CombatSequence
extends Node

const TURN_TIME_DELAY := 4

var player : Player
var enemy : Enemy
var combat_over : bool = false
var turn : int = 0

func _init(p: Player, e: Enemy) -> void:
	player = p
	enemy = e

func _ready() -> void:
	player.reset_for_combat()
	enemy.reset_for_combat()
	EventBus.combat_started.emit(player, enemy)
	EventBus.stats_changed.emit()
	_run()

func _run() -> void:
	while not combat_over:
		player_turn()
		var p_skill: Skill = await EventBus.player_skill_pressed
		_cast_player(p_skill)
		if _check_deaths():
			break

		await get_tree().create_timer(TURN_TIME_DELAY).timeout

		var e_skill: Skill = await enemy_turn()
		if e_skill != null:
			_cast_enemy(e_skill)
			if _check_deaths():
				break

		_tick(player)
		_tick(enemy)

		EventBus.stats_changed.emit()
		EventBus.turn_ended.emit(turn, player, enemy)

		#await get_tree().create_timer(TURN_TIME_DELAY).timeout

func player_turn() -> void:
	turn += 1
	EventBus.turn_started.emit(turn)

func enemy_turn() -> Skill:
	return await enemy.next_move(player, turn)

func _cast_player(skill: Skill) -> void:
	_cast(player, enemy, skill)

func _cast_enemy(skill: Skill) -> void:
	_cast(enemy, player, skill)

func _cast(source: Entity, target: Entity, skill: Skill) -> void:
	EventBus.skill_used.emit(skill)
	EventBus.skill_cast.emit(turn, skill, source, target)

	for se in skill.effects:
		var recipient : Entity = source if se.target == Skill.Target.SELF else target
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
	if player.health.effective_value <= 0:
		combat_over = true
		EventBus.entity_died.emit(turn, player)
		EventBus.stats_changed.emit()
		EventBus.player_died.emit()
		return true

	if enemy.health.effective_value <= 0:
		combat_over = true
		EventBus.entity_died.emit(turn, enemy)
		EventBus.stats_changed.emit()
		EventBus.enemy_died.emit()
		return true
	return false
