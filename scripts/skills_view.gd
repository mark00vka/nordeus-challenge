class_name SkillsView
extends HBoxContainer


func set_skill(index : int, skill : Skill) -> void:
	var button : SkillButton = get_child(index)
	button.skill = skill

func set_interactive(interactive : bool) -> void:
	for child in get_children():
		if child is SkillButton:
			child.disabled = not interactive
