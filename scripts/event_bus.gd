extends Node

signal hero_died
signal enemy_died
signal hero_move_pressed(move: Move)
signal enemy_selected(enemy_id: String)
signal stats_changed

signal effect_applied(effect: Effect)
signal effect_ticked(effect: Effect)
signal move_used(move: Move)

signal combat_started(hero: Entity, enemy: Entity)
signal turn_started(turn: int)
signal turn_ended(turn: int, hero: Entity, enemy: Entity)
signal move_cast(turn: int, move: Move, source: Entity, target: Entity)
signal effect_resolved(turn: int, effect: Effect, source: Entity, recipient: Entity, before: int)
signal effect_expired(turn: int, effect: Effect, owner: Entity)
signal entity_died(turn: int, entity: Entity)

signal continue_on_levelup
signal continue_on_new_move
