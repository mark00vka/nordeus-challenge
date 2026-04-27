extends Control

@onready var restart_button : Button = %RestartButton
@onready var main_menu_button : Button = %MainMenuButton

func _ready() -> void:
	restart_button.pressed.connect(GameManager.restart)
	main_menu_button.pressed.connect(GameManager.go_to_main_menu)
