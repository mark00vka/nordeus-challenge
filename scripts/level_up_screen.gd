extends CanvasLayer

@onready var xp_progress_bar: TextureProgressBar = $VBoxContainer/XPProgressBar
@onready var label: Label = $VBoxContainer/XPProgressBar/Label
@onready var hero_level: Label = $VBoxContainer/HeroLevel

func _ready() -> void:
	hero_level.text = "Level: %d" % GameManager.hero_level

func _on_continue_button_pressed() -> void:
	EventBus.continue_on_levelup.emit()
	queue_free()
