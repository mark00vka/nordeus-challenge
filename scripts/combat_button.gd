class_name CombatButton
extends TextureButton

const MONSTERS_TEX := preload("res://assets/32rogues/monsters.png")

var enemy_id : String :
	set(v):
		enemy_id = v
		var d : EnemyDef = DB.enemies[v]
		var atlas := AtlasTexture.new()
		atlas.atlas = MONSTERS_TEX
		atlas.region = d.texture_region
		texture_normal = atlas
		%Label.text = d.display_name
		%LevelLabel.text = "Lvl %d" % GameManager.enemy_level(enemy_id)

func disable_button(val: bool) -> void:
	disabled = val
	$DisabledRect.visible = val

func _on_pressed() -> void:
	EventBus.enemy_selected.emit(enemy_id)
