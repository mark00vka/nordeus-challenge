class_name Hero
extends Entity

var moves : Array[Move] = []

func _ready() -> void:
	var hero_stats : Dictionary = GameManager.hero_stats
	init_stats(
		int(hero_stats.get("health", 12)),
		int(hero_stats.get("attack", 5)),
		int(hero_stats.get("defense", 5)),
		int(hero_stats.get("magic", 5)))
	moves.clear()

	for move_name in GameManager.hero_moves_equipped:
		if DB.moves.has(move_name):
			moves.append(DB.moves[move_name])
