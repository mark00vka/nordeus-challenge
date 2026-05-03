extends Control

const MOVE_BUTTON = preload("uid://cdwjpk7avfaen")

@onready var moves_view: MovesView = $VBoxContainer/MovesView
@onready var item_list: GridContainer = $VBoxContainer/ItemList
@onready var selection: Panel = $Selection
@onready var start_combat_button: Button = $StartCombatButton

var selected : int = -1

func _ready() -> void:
	_place_moves()
	_update_buttons.call_deferred()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		start_combat_button.pressed.emit()

func _place_moves() -> void:
	for child in item_list.get_children():
		child.queue_free()

	var ind := 0
	for move_name in GameManager.hero_moves_learned:
		var mb : MoveButton = MOVE_BUTTON.instantiate()
		item_list.add_child(mb)

		mb.move = DB.moves[move_name]
		mb.mouse_entered.connect(set_selected.bind(ind))
		mb.mouse_exited.connect(deselect)
		mb.pressed.connect(_on_move_selected.bind(ind))
		ind += 1

	for i in GameManager.hero_moves_equipped.size():
		var move_name : String = GameManager.hero_moves_equipped[i]
		var move : Move = DB.moves[move_name]
		moves_view.set_move(i, move)


func _on_next_combat_button_pressed() -> void:
	GameManager.go_to_next_combat()

func _on_back_button_pressed() -> void:
	GameManager.go_to_combat_selection()

func _on_move_selected(index: int) -> void:
	var move : Move = item_list.get_child(index).move
	GameManager.hero_moves_equipped[moves_view.selected] = move.name
	moves_view.set_move(moves_view.selected, move)
	_update_buttons()

func deselect() -> void:
	selection.hide()
	selected = -1

func set_selected(index: int) -> void:
	selection.show()
	selection.global_position = item_list.get_child(index).global_position
	selected = index

func _update_buttons() -> void:
	for child : MoveButton in item_list.get_children():
		var equipped = GameManager.hero_moves_equipped.has(child.move.name)
		child.disable_button(equipped)
