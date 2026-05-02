class_name MovesView
extends Control

@onready var h_box_container: HBoxContainer = $HBoxContainer
@onready var selection: Panel = $Selection

var selected : int = -1

func _ready() -> void:
	for i in h_box_container.get_child_count():
		var child : MoveButton = h_box_container.get_child(i)
		child.mouse_entered.connect(set_selected.bind(i))
		#child.mouse_exited.connect(deselect)


func _input(event: InputEvent) -> void:
	for i in 4:
		if event.is_action_pressed("slot" + str(i+1)):
			var mb : MoveButton = h_box_container.get_child(i)
			mb.pressed.emit()
			set_selected(i)


func set_move(index : int, move : Move) -> void:
	if index < 0 or index > h_box_container.get_child_count(): return

	var button : MoveButton = h_box_container.get_child(index)
	button.move = move
	if selected < 0: return
	set_selected((index + 1) % 4)

func set_interactive(interactive : bool) -> void:
	for child in h_box_container.get_children():
		if child is MoveButton:
			child.disable_button(not interactive)

func deselect() -> void:
	selection.hide()
	selected = -1

func set_selected(index: int) -> void:
	selection.show()
	selection.global_position = h_box_container.get_child(index).global_position
	selected = index
