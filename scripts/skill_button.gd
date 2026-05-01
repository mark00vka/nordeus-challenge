class_name SkillButton
extends TextureButton

@onready var tooltip: Tooltip = $Tooltip

var skill : Skill :
	set(v):
		skill = v
		texture_normal = skill.icon64
		var text = ""
		for e in skill.effects:
			text += get_description_alt(e)
			
		%Label.text = skill.name
		#tooltip_text = text
		tooltip.set_content(text)

func get_description(e : Skill.SkillEffect) -> String:
	var target : String = "self" if e.target == Skill.Target.SELF else "enemy"
	var value = e.effect.base_value
	var stat = e.effect.affected_stat
	var line : String
	var s : String
	
	match stat:
		Effect.Stat.HEALTH:
			if value < 0:
				line = "Deals " + str(-value) + " damage to " + target + "\n"
			else:
				line = "Heals " + target + " for " + str(value) + " HP\n"
		_:
			match stat:
				Effect.Stat.ATTACK: s = "attack"
				Effect.Stat.DEFENSE: s = "defense"
				Effect.Stat.MAGIC: s = "magic"
				
			if value < 0:
				line = "Decreases " + target + " " + s + " by " + str(-value) + " \n"
			else:
				line = "Increases " + target + " " + s + " by " + str(value) + " \n"
			
	if e.effect.turns_left > 0:
		line += "Lasts for %d turns\n" % e.effect.turns_left
		
	var sc := e.effect.scale
	match sc:
		Effect.Stat.ATTACK: s = "attack"
		Effect.Stat.HEALTH: s = "HP"
		Effect.Stat.DEFENSE: s = "defense"
		Effect.Stat.MAGIC: s = "magic"
		_: return line
		
	line += "Scaled by " + s + "\n"
	if sc == Effect.Stat.ATTACK:
		line += "Reduced by enemy's defense\n"
	return line

func get_description_alt(e : Skill.SkillEffect) -> String:
	var target : String = "self" if e.target == Skill.Target.SELF else "enemy"
	var value = e.effect.base_value
	var stat = e.effect.affected_stat
	var line : String
	var scale_stat : String
	
	var sc := e.effect.scale
	match sc:
		Effect.Stat.ATTACK: scale_stat = " x attack"
		Effect.Stat.HEALTH: scale_stat = " x HP"
		Effect.Stat.DEFENSE: scale_stat = " x defense"
		Effect.Stat.MAGIC: scale_stat = " x magic"
		_: scale_stat = ""
	
	if sc == Effect.Stat.ATTACK:
		scale_stat += " - defense\n"
		
	match stat:
		Effect.Stat.HEALTH:
			if value < 0:
				line = "Deals " + str(-value) + scale_stat + " damage to " + target + "\n"
			else:
				line = "Heals " + target + " for  " + str(value) + scale_stat + "\n"
		_:
			var affected_stat : String
			match stat:
				Effect.Stat.ATTACK: affected_stat = "attack"
				Effect.Stat.DEFENSE: affected_stat = "defense"
				Effect.Stat.MAGIC: affected_stat = "magic"
				
			if value < 0:
				line = "Decreases " + target + " " + affected_stat + " by  " + str(-value) + scale_stat + " \n"
			else:
				line = "Increases " + target + " " + affected_stat + " by  " + str(value) + scale_stat + " \n"
	
	if e.effect.turns_left > 0:
		line += "Lasts for %d turns\n" % e.effect.turns_left
		
	
	return line

func disable_button(val: bool) -> void:
	disabled = val
	$DisabledRect.visible = val

func _on_pressed() -> void:
	EventBus.player_skill_pressed.emit(skill)
