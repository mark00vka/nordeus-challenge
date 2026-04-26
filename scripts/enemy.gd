class_name Enemy
extends Entity

var skills : Array[Skill]
var _cursor : int = 0

func _ready() -> void:
	init_stats(10, 4, 3, 4)
	skills = [DB.skills["Shadow Bolt"], DB.skills["Curse"], DB.skills["Drain Life"], DB.skills["Dark Pact"], ]

func next_move() -> Skill:
	if skills.is_empty():
		return null
	var s := skills[_cursor]
	_cursor = (_cursor + 1) % skills.size()
	return s
