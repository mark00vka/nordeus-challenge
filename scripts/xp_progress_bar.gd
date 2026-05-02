extends TextureProgressBar


func _ready() -> void:
	var hero_xp = GameManager.hero_xp
	var next_level_xp = 100 * 2 ** (GameManager.hero_level - 1)
	max_value = next_level_xp
	value = hero_xp
	$Label.text = "%d/%d XP" % [hero_xp, next_level_xp]
