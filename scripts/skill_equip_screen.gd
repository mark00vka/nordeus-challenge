extends Control

const SKILL_BUTTON = preload("uid://cdwjpk7avfaen")

@onready var skills_view: SkillsView = $VBoxContainer/SkillsView
@onready var item_list: GridContainer = $VBoxContainer/ItemList

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	skills_view.set_interactive(false)
	_place_skills()


func _place_skills() -> void:
	for child in item_list.get_children():
		child.queue_free()
		
	for move in GameManager.hero_moves_learnt:
		var sb : SkillButton = SKILL_BUTTON.instantiate()
		item_list.add_child(sb)
		sb.skill = DB.skills[move]
		
	for i in GameManager.hero_moves_equiped.size():
		var move : String = GameManager.hero_moves_equiped[i]
		var skill : Skill = DB.skills[move]
		skills_view.set_skill(i, skill)
		

func _on_next_combat_button_pressed() -> void:
	GameManager.go_to_next_combat()
