class_name StatView
extends HBoxContainer

@export var entity : Entity

@onready var _attack_label : Label = $Attack/Label
@onready var _health_label : Label = $Health/Label
@onready var _defense_label : Label = $Defense/Label
@onready var _magic_label : Label = $Magic/Label

func _ready() -> void:
	EventBus.stats_changed.connect(refresh)
	call_deferred("refresh")

func refresh() -> void:
	if entity == null or entity.health == null:
		return
	_health_label.text = str(entity.health.effected_value)
	_attack_label.text = str(entity.attack.effected_value)
	_defense_label.text = str(entity.defense.effected_value)
	_magic_label.text = str(entity.magic.effected_value)
