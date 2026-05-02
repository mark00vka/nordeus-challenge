class_name StatView
extends Control

const STATUS_PANEL = preload("uid://cw8jlofst4wpd")

@export var entity : Entity

@onready var attack : StatPanel = %Attack
@onready var health : StatPanel = %Health
@onready var defense : StatPanel = %Defense
@onready var magic : StatPanel = %Magic
@onready var status_container: HBoxContainer = $VBoxContainer/StatusContainer

func _ready() -> void:
	EventBus.stats_changed.connect(refresh)
	EventBus.effect_applied.connect(_on_effect_applied)
	refresh.call_deferred()
	
	if entity is Enemy:
		status_container.alignment = BoxContainer.ALIGNMENT_END

func refresh() -> void:
	for child in status_container.get_children():
		child.queue_free()
	
	if not entity:
		health.label.text = str(int(GameManager.hero_stats["health"]))
		attack.label.text = str(int(GameManager.hero_stats["attack"]))
		defense.label.text = str(int(GameManager.hero_stats["defense"]))
		magic.label.text = str(int(GameManager.hero_stats["magic"]))
		return
		
	health.label.text = str(entity.health.effective_value) #+ "/" + str(entity.health.base_value)
	attack.label.text = str(entity.attack.effective_value)
	defense.label.text = str(entity.defense.effective_value)
	magic.label.text = str(entity.magic.effective_value)
	
	for effect in entity.effects:
		var status : StatusPanel = STATUS_PANEL.instantiate()
		status_container.add_child(status)
		status.set_effect(effect)

func _on_effect_applied(effect: Effect) -> void:
	if effect.target != entity: return
	
	match effect.affected_stat:
		Effect.Stat.HEALTH: health.blink()
		Effect.Stat.ATTACK: attack.blink()
		Effect.Stat.DEFENSE: defense.blink()
		Effect.Stat.MAGIC: magic.blink()
		
	
