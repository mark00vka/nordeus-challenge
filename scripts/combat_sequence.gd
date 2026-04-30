class_name CombatSequence
extends Node

const TURN_TIME_DELAY := 0.5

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
	CombatLog.combat_start(player, enemy)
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
		
		var e_skill: Skill = enemy_turn()
		if e_skill != null:
			_cast_enemy(e_skill)
			if _check_deaths():
				break

		_tick(player, "player")
		_tick(enemy, "enemy")

		CombatLog.turn_end(turn, player, enemy)
		EventBus.stats_changed.emit()
		EventBus.turn_ended.emit()
		
		await get_tree().create_timer(TURN_TIME_DELAY).timeout

func player_turn() -> void:
	turn += 1

func enemy_turn() -> Skill:
	return enemy.next_move()

func _cast_player(skill: Skill) -> void:
	_cast(player, enemy, skill, "player", "enemy")

func _cast_enemy(skill: Skill) -> void:
	_cast(enemy, player, skill, "enemy", "player")

func _cast(source: Entity, target: Entity, skill: Skill,
		source_name: String, target_name: String) -> void:
	CombatLog.skill_used(turn, source_name, skill)
	
	for se in skill.effects:
		var recipient : Entity = source if se.target == Skill.Target.SELF else target
		var recipient_name : String = source_name if se.target == Skill.Target.SELF else target_name
		var eff := se.effect.duplicate()
		
		eff.source = source
		var before := CombatLog.read_stat(recipient, eff.affected_stat)
		recipient.apply_effect(eff)
		CombatLog.effect_applied(turn, source_name, recipient, recipient_name, eff, before)
		
	EventBus.stats_changed.emit()

func _tick(entity: Entity, entity_name: String) -> void:
	for e in entity.effects:
		if e.turns_left < 0: continue
		if e.turns_left - 1 <= 0:
			CombatLog.buff_expired(turn, entity_name, e)
	entity.tick_effects()

func _check_deaths() -> bool:
	if player.health.effective_value <= 0:
		combat_over = true
		CombatLog.death(turn, "player")
		EventBus.stats_changed.emit()
		EventBus.player_died.emit()
		return true
		
	if enemy.health.effective_value <= 0:
		combat_over = true
		CombatLog.death(turn, "enemy")
		EventBus.stats_changed.emit()
		EventBus.enemy_died.emit()
		return true
	return false
