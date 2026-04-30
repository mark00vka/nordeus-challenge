class_name Enemy
extends Entity

var skills : Array[Skill]
var _cursor : int = 0

func _ready() -> void:
	var id := GameManager.next_enemy_id
	assert(not id.is_empty() and DB.enemies.has(id))
	
	var d := DB.enemies[id]
	init_stats(d.health, d.attack, d.defense, d.magic)
	name = d.display_name
	
	skills.clear()
	for sid in d.skill_ids:
		skills.append(DB.skills[sid])
		
	var atlas := (self as Sprite2D).texture as AtlasTexture
	atlas.region = d.texture_region

func next_move() -> Skill:
	if skills.is_empty():
		return null
	var s := skills[_cursor]
	_cursor = (_cursor + 1) % skills.size()
	return s
