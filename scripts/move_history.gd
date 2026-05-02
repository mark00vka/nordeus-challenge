extends RichTextLabel

func _ready() -> void:
	bbcode_enabled = true
	text = ""
	EventBus.move_cast.connect(_on_move_cast)

func _on_move_cast(_turn: int, move: Move, source: Entity, target: Entity) -> void:
	text += LogFormatter.move_cast_history_log(move, source, target) + "\n"
