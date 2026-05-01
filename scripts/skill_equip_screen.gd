extends Control

const SKILL_BUTTON = preload("uid://cdwjpk7avfaen")

@onready var skills_view: SkillsView = $VBoxContainer/SkillsView
@onready var item_list: GridContainer = $VBoxContainer/ItemList
@onready var selection: Panel = $Selection

var selected : int = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	skills_view.set_interactive(false)
	_place_skills()
	_update_buttons.call_deferred()
	

func _place_skills() -> void:
	for child in item_list.get_children():
		child.queue_free()
	
	var ind := 0
	for move in GameManager.hero_moves_learnt:
		var sb : SkillButton = SKILL_BUTTON.instantiate()
		item_list.add_child(sb)
		
		sb.skill = DB.skills[move]
		sb.mouse_entered.connect(set_selected.bind(ind))
		sb.mouse_exited.connect(deselect)
		sb.pressed.connect(_on_skill_selected.bind(ind))
		ind += 1
		
	for i in GameManager.hero_moves_equiped.size():
		var move : String = GameManager.hero_moves_equiped[i]
		var skill : Skill = DB.skills[move]
		skills_view.set_skill(i, skill)
		

func _on_next_combat_button_pressed() -> void:
	GameManager.go_to_next_combat()

func _on_skill_selected(index: int) -> void:
	var skill : Skill = item_list.get_child(index).skill
	GameManager.hero_moves_equiped[skills_view.selected] = skill.name
	skills_view.set_skill(skills_view.selected, skill)
	_update_buttons()

func deselect() -> void:
	selection.hide()
	selected = -1

func set_selected(index: int) -> void:
	selection.show()
	selection.global_position = item_list.get_child(index).global_position
	selected = index
	
func _update_buttons() -> void:
	for child : SkillButton in item_list.get_children():
		var equiped = GameManager.hero_moves_equiped.has(child.skill.name)
		child.disable_button(equiped)
