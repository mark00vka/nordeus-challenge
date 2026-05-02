extends CanvasLayer

@onready var move_button: MoveButton = $VBoxContainer/MoveButton

func set_move(move: Move) -> void:
	move_button.move = move

func _ready() -> void:
	move_button.disabled = true

func _on_continue_button_pressed() -> void:
	EventBus.continue_on_new_move.emit()
	queue_free()
