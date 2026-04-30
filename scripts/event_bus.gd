extends Node

signal player_died
signal enemy_died
signal player_skill_pressed(skill: Skill)
signal stats_changed

signal effect_applied(effect: Effect)
signal skill_used(skill: Skill)

signal combat_started(player: Entity, enemy: Entity)
signal turn_started(turn: int)
signal turn_ended(turn: int, player: Entity, enemy: Entity)
signal skill_cast(turn: int, skill: Skill, source: Entity, target: Entity)
signal effect_resolved(turn: int, effect: Effect, source: Entity, recipient: Entity, before: int)
signal effect_expired(turn: int, effect: Effect, owner: Entity)
signal entity_died(turn: int, entity: Entity)
