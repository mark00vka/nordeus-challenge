class_name CombatSequence
extends Node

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
	EventBus.player_skill_pressed.connect(_on_player_skill)
	CombatLog.combat_start(player, enemy)
	EventBus.stats_changed.emit()

func _on_player_skill(skill: Skill) -> void:
	if combat_over:
		CombatLog.ignored("combat already over")
		return

	turn += 1
	_cast(player, enemy, skill, "player", "enemy")
	if _check_deaths():
		return

	var enemy_skill := enemy.next_move()
	if enemy_skill != null:
		_cast(enemy, player, enemy_skill, "enemy", "player")
		if _check_deaths():
			return

	_tick(player, "player")
	_tick(enemy, "enemy")

	CombatLog.turn_end(turn, player, enemy)
	EventBus.stats_changed.emit()
	EventBus.turn_ended.emit()

func _cast(source: Entity, target: Entity, skill: Skill,
		source_name: String, target_name: String) -> void:
	CombatLog.skill_used(turn, source_name, skill)
	
	for se in skill.effects:
		var recipient : Entity = source if se.target == Skill.Target.SELF else target
		var recipient_name : String = source_name if se.target == Skill.Target.SELF else target_name
		var eff := se.effect.duplicate()
		
		eff.source = source
		var before := CombatLog.read_stat(recipient, eff.stat_affected)
		recipient.apply_effect(eff)
		CombatLog.effect_applied(turn, source_name, recipient, recipient_name, eff, before)
		
	EventBus.stats_changed.emit()

func _tick(entity: Entity, entity_name: String) -> void:
	for e in entity.effects:
		if e.turns_left - 1 <= 0:
			CombatLog.buff_expired(turn, entity_name, e)
	entity.tick_effects()

func _check_deaths() -> bool:
	if player.health.effected_value <= 0:
		combat_over = true
		CombatLog.death(turn, "player")
		EventBus.stats_changed.emit()
		EventBus.player_died.emit()
		return true
		
	if enemy.health.effected_value <= 0:
		combat_over = true
		CombatLog.death(turn, "enemy")
		EventBus.stats_changed.emit()
		EventBus.enemy_died.emit()
		return true
	return false
