class_name MoveButton
extends TextureButton

@onready var tooltip: Tooltip = $Tooltip

var move : Move :
	set(v):
		move = v
		texture_normal = move.icon64
		var text = ""
		for e in move.effects:
			text += get_description(e)

		%Label.text = move.name
		#tooltip_text = text
		tooltip.set_content(text)


func get_description(e : Move.MoveEffect) -> String:
	var target : String = "self" if e.target == Move.Target.SELF else "enemy"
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

	if e.effect.special != Effect.Special.NONE:
		var special_name : String = "bleed" if e.effect.special == Effect.Special.BLEED else "burn"
		return "Inflicts %s on %s\n" % [special_name, target]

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

func set_slot_hint(num: int) -> void:
	%SlotLabel.text = "[%d]" % num

func _on_pressed() -> void:
	EventBus.hero_move_pressed.emit(move)
