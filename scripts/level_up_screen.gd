extends CanvasLayer

@onready var xp_progress_bar: TextureProgressBar = $VBoxContainer/XPProgressBar
@onready var label: Label = $VBoxContainer/XPProgressBar/Label
@onready var hero_level: Label = $VBoxContainer/HeroLevel
@onready var continue_button: Button = $VBoxContainer/ContinueButton

func _ready() -> void:
	hero_level.text = "Level: %d" % GameManager.hero_level

func _on_continue_button_pressed() -> void:
	EventBus.continue_on_levelup.emit()
	queue_free()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		continue_button.pressed.emit()
