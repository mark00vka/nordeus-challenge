extends Control

@onready var start_button : Button = %StartButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	start_button.pressed.connect(GameManager.start_run)
	quit_button.pressed.connect(get_tree().quit.bind(0))

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		start_button.pressed.emit()
