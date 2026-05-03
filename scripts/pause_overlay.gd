extends CanvasLayer

@onready var pause_button: Button = %PauseButton
@onready var panel: Control = %PausePanel
@onready var continue_button: Button = %ContinueButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	panel.hide()
	pause_button.pressed.connect(_show_pause)
	continue_button.pressed.connect(_hide_pause)
	quit_button.pressed.connect(_quit)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if panel.visible and event.is_action_pressed("ui_accept"):
		_hide_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if panel.visible:
		_hide_pause()
	else:
		_show_pause()

func _show_pause() -> void:
	panel.show()
	get_tree().paused = true

func _hide_pause() -> void:
	panel.hide()
	get_tree().paused = false

func _quit() -> void:
	_hide_pause()
	GameManager.go_to_main_menu()
