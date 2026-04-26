class_name SkillButton
extends TextureButton


var skill : Skill :
	set(v):
		skill = v
		texture_normal = skill.icon64
		
		tooltip_text = ""
		for e in skill.effects:
			tooltip_text += get_description(e)
			
		%Label.text = skill.name

func get_description(e : Skill.SkillEffect) -> String:
	var target : String = "self" if e.target == Skill.Target.SELF else "enemy"
	var value = e.effect.value
	var stat = e.effect.stat_affected
	var line : String
	var s : String
	
	match stat:
		Effect.Stat.HEALTH:
			if value < 0:
				line = "Deals " + str(-e.effect.value) + " damage to " + target
			else:
				line = "Heals " + target + " for " + str(e.effect.value) + " health"
		_:
			match stat:
				Effect.Stat.ATTACK: s = "attack"
				Effect.Stat.DEFENSE: s = "defense"
				Effect.Stat.MAGIC: s = "magic"
				
			if value < 0:
				line = "Decreases " + target + " " + s + " by " + str(-e.effect.value)
			else:
				line = "Increases " + target + " " + s + " by " + str(e.effect.value)
			
	var sc := e.effect.scale
	match sc:
		Effect.Stat.ATTACK: s = "attack"
		Effect.Stat.HEALTH: s = "health"
		Effect.Stat.DEFENSE: s = "defense"
		Effect.Stat.MAGIC: s = "magic"
		_: return line
		
	line += "\nScaled by " + s
	return line

func _on_pressed() -> void:
	EventBus.player_skill_pressed.emit(skill)
