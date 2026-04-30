extends Node

func _ready() -> void:
	EventBus.combat_started.connect(_on_combat_started)
	EventBus.turn_ended.connect(_on_turn_ended)
	EventBus.skill_cast.connect(_on_skill_cast)
	EventBus.effect_resolved.connect(_on_effect_resolved)
	EventBus.effect_expired.connect(_on_effect_expired)
	EventBus.entity_died.connect(_on_entity_died)

func _on_combat_started(player: Entity, enemy: Entity) -> void:
	print(LogFormatter.combat_start(player, enemy))

func _on_turn_ended(turn: int, player: Entity, enemy: Entity) -> void:
	print(LogFormatter.turn_end(turn, player, enemy))

func _on_skill_cast(turn: int, skill: Skill, source: Entity, target: Entity) -> void:
	print(LogFormatter.skill_cast(turn, skill, source, target))

func _on_effect_resolved(turn: int, eff: Effect, source: Entity, recipient: Entity, before: int) -> void:
	print(LogFormatter.effect_resolved(turn, eff, source, recipient, before))

func _on_effect_expired(turn: int, eff: Effect, owner: Entity) -> void:
	print(LogFormatter.effect_expired(turn, eff, owner))

func _on_entity_died(turn: int, entity: Entity) -> void:
	print(LogFormatter.entity_died(turn, entity))
