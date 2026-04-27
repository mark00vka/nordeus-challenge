class_name StatView
extends HBoxContainer

@export var entity : Entity

@onready var _attack : StatPanel = $Attack
@onready var _health : StatPanel = $Health
@onready var _defense : StatPanel = $Defense
@onready var _magic : StatPanel = $Magic

func _ready() -> void:
	EventBus.stats_changed.connect(refresh)
	EventBus.effect_applied.connect(_on_effect_applied)
	call_deferred("refresh")

func refresh() -> void:
	if entity == null or entity.health == null:
		return
	_health.change_amount(entity.health.effective_value)
	_attack.change_amount(entity.attack.effective_value)
	_defense.change_amount(entity.defense.effective_value)
	_magic.change_amount(entity.magic.effective_value)

func _on_effect_applied(effect: Effect) -> void:
	if effect.target != entity: return
	
	match effect.affected_stat:
		Effect.Stat.HEALTH: _health.blink()
		Effect.Stat.ATTACK: _attack.blink()
		Effect.Stat.DEFENSE: _defense.blink()
		Effect.Stat.MAGIC: _magic.blink()
			
