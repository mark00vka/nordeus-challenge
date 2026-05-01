class_name Player
extends Entity

var skills : Array[Skill] = []

func _ready() -> void:
	var hero_stats : Dictionary = GameManager.hero_stats
	init_stats(
		int(hero_stats.get("health", 12)),
		int(hero_stats.get("attack", 5)),
		int(hero_stats.get("defense", 5)),
		int(hero_stats.get("magic", 5)))
	skills.clear()
	
	for move_name in GameManager.hero_moves_equiped:
		if DB.skills.has(move_name):
			skills.append(DB.skills[move_name])
