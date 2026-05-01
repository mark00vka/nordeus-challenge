class_name SkillsView
extends Control

@onready var h_box_container: HBoxContainer = $HBoxContainer
@onready var selection: Panel = $Selection

var selected : int = -1

func _ready() -> void:
	for i in h_box_container.get_child_count():
		var child : SkillButton = h_box_container.get_child(i)
		child.mouse_entered.connect(set_selected.bind(i))
		#child.mouse_exited.connect(deselect)
	
	
func _input(event: InputEvent) -> void:
	for i in 4:
		if event.is_action_pressed("slot" + str(i+1)):
			var sb : SkillButton = h_box_container.get_child(i)
			sb.pressed.emit()
			set_selected(i)
			

func set_skill(index : int, skill : Skill) -> void:
	if index < 0 or index > h_box_container.get_child_count(): return
	
	var button : SkillButton = h_box_container.get_child(index)
	button.skill = skill
	if selected < 0: return
	set_selected((index + 1) % 4)

func set_interactive(interactive : bool) -> void:
	for child in h_box_container.get_children():
		if child is SkillButton:
			child.disabled = not interactive

func deselect() -> void:
	selection.hide()
	selected = -1

func set_selected(index: int) -> void:
	selection.show()
	selection.global_position = h_box_container.get_child(index).global_position
	selected = index
	
