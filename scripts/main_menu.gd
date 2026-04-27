extends Control

@onready var start_button : Button = %StartButton

func _ready() -> void:
	start_button.pressed.connect(GameManager.start_run)
