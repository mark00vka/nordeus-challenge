class_name Player
extends Entity

var starting_skills : Array[Skill] = [
	DB.skills["Slash"], DB.skills["Shield Up"], DB.skills["Battle Cry"], DB.skills["Second Wind"]]

func _ready() -> void:
	init_stats(12, 5, 5, 5)
