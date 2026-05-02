extends RichTextLabel

const MESSAGE_HOLD_TIME : = 1.0

var _queue : Array[String] = []
var _hold_left : float = 0.0

var _pending_lines : PackedStringArray = []
var _flush_scheduled : bool = false

func _ready() -> void:
	bbcode_enabled = true
	text = ""
	visible_characters = 0
	EventBus.move_cast.connect(_on_move_cast)
	EventBus.effect_resolved.connect(_on_effect_resolved)
	EventBus.effect_expired.connect(_on_effect_expired)
	EventBus.entity_died.connect(_on_entity_died)

func _process(delta: float) -> void:
	var total := get_total_character_count()
	if visible_characters < total:
		visible_characters += 3
		if visible_characters >= total:
			_hold_left = MESSAGE_HOLD_TIME
		return

	if _hold_left > 0.0:
		_hold_left -= delta
		return

	if not _queue.is_empty():
		text = _queue.pop_front()
		#text = Tooltip.bold_numbers(text)
		text = Tooltip.add_stat_icons(text)
		visible_characters = 0

func _enqueue(line: String) -> void:
	_queue.append(line)

func _append_pending(line: String) -> void:
	_pending_lines.append(line)
	if not _flush_scheduled:
		_flush_scheduled = true
		call_deferred("_flush_pending")

func _flush_pending() -> void:
	_flush_scheduled = false
	if _pending_lines.is_empty():
		return
	_enqueue("\n".join(_pending_lines))
	_pending_lines.clear()

func _on_move_cast(_turn: int, move: Move, source: Entity, target: Entity) -> void:
	_append_pending(LogFormatter.move_cast_screen(move, source, target))

func _on_effect_resolved(_turn: int, eff: Effect, source: Entity, recipient: Entity, before: int) -> void:
	_append_pending(LogFormatter.effect_resolved_screen(eff, source, recipient, before))

func _on_effect_expired(_turn: int, eff: Effect, owner: Entity) -> void:
	_flush_pending()
	_enqueue(LogFormatter.effect_expired_screen(eff, owner))

func _on_entity_died(_turn: int, entity: Entity) -> void:
	_flush_pending()
	_enqueue(LogFormatter.entity_died_screen(entity))
