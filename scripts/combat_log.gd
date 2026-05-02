extends Node

func _ready() -> void:
	EventBus.combat_started.connect(_on_combat_started)
	EventBus.turn_ended.connect(_on_turn_ended)
	EventBus.move_cast.connect(_on_move_cast)
	EventBus.effect_resolved.connect(_on_effect_resolved)
	EventBus.effect_expired.connect(_on_effect_expired)
	EventBus.entity_died.connect(_on_entity_died)

func _on_combat_started(hero: Entity, enemy: Entity) -> void:
	print(LogFormatter.combat_start(hero, enemy))

func _on_turn_ended(turn: int, hero: Entity, enemy: Entity) -> void:
	print(LogFormatter.turn_end(turn, hero, enemy))

func _on_move_cast(turn: int, move: Move, source: Entity, target: Entity) -> void:
	print(LogFormatter.move_cast(turn, move, source, target))

func _on_effect_resolved(turn: int, eff: Effect, source: Entity, recipient: Entity, before: int) -> void:
	print(LogFormatter.effect_resolved(turn, eff, source, recipient, before))

func _on_effect_expired(turn: int, eff: Effect, owner: Entity) -> void:
	print(LogFormatter.effect_expired(turn, eff, owner))

func _on_entity_died(turn: int, entity: Entity) -> void:
	print(LogFormatter.entity_died(turn, entity))
