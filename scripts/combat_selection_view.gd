extends Control

const COMBAT_BUTTON := preload("res://scenes/combat_button.tscn")

const CENTER := Vector2(400, 380)
const RADIUS := 240.0
const BUTTON_HALF := Vector2(32, 32)

@onready var buttons: Control = $Buttons
@onready var selection: Panel = $Selection

var selected : int = -1

func _ready() -> void:
	if not GameManager.run_loaded:
		await _bootstrap_run()
	_place_buttons()

func _bootstrap_run() -> void:
	var cfg := await ApiClient.fetch_run()
	if cfg.is_empty():
		push_error("[CombatSelectionView] /run fetch failed")
		return
	DB.populate_from_run_config(cfg)
	GameManager.enemy_sequence.clear()
	for id in cfg.get("encounters", []):
		GameManager.enemy_sequence.append(id)
	GameManager.run_loaded = true

func _place_buttons() -> void:
	for child in buttons.get_children():
		child.queue_free()

	var ids := GameManager.enemy_sequence
	var n := ids.size()
	if n == 0:
		return

	for i in n:
		var cb : CombatButton = COMBAT_BUTTON.instantiate()
		buttons.add_child(cb)
		cb.enemy_id = ids[i]
		cb.position = _arc_position(i, n) - BUTTON_HALF
		cb.mouse_entered.connect(set_selected.bind(i))
		cb.mouse_exited.connect(deselect)

func set_selected(index: int) -> void:
	selection.show()
	selection.global_position = buttons.get_child(index).global_position
	selected = index

func deselect() -> void:
	selection.hide()
	selected = -1

func _arc_position(i: int, n: int) -> Vector2:
	var angle : float
	if n == 1:
		angle = PI / 2.0
	else:
		angle = PI - (PI * i) / (n - 1)
	return CENTER + Vector2(cos(angle), -sin(angle)) * RADIUS
