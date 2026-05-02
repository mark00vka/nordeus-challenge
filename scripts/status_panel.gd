class_name StatusPanel
extends TextureRect

const ATTACK_UP = preload("uid://cok61nq7e8d7a")
const MAGIC_UP = preload("uid://mfhtcytcknmq")
const HEALTH_UP = preload("uid://it533c10pqqk")
const DEFENSE_UP = preload("uid://cvbj5ogrs5jr3")
const ATTACK_DOWN = preload("uid://b40nf32fm2im7")
const MAGIC_DOWN = preload("uid://qkoj8k8l8yja")
const HEALTH_DOWN = preload("uid://dkofa0208w65g")
const DEFENSE_DOWN = preload("uid://bmxxuudo5n87i")
const BLEED = preload("uid://d3qpjw5a4o70v")
const BURN = preload("uid://c4pflua65iuf5")
const TOOLTIP = preload("uid://od1hessk8i2l")

func set_effect(effect: Effect) -> void:
	if effect.effective_value == 0: queue_free()

	if effect.special != Effect.Special.NONE:
		var name : String
		match effect.special:
			Effect.Special.BLEED:
				texture = BLEED
				name = "Bleed"
			Effect.Special.BURN:
				texture = BURN
				name = "Burn"

		var description := "[b][i]%s[/i][/b]\nDeals %d damage each turn" % [name, abs(effect.effective_value)]
		if effect.turns_left > 0:
			description += "\nLasts for %d turns" % effect.turns_left

		var tooltip : Tooltip = TOOLTIP.instantiate()
		add_child(tooltip)
		tooltip.set_content(description)

		$Label.text = "%d" % abs(effect.effective_value)
		return

	var up = effect.effective_value > 0

	match effect.affected_stat:
		Effect.Stat.HEALTH:
			queue_free()
			#texture = HEALTH_UP if up else HEALTH_DOWN
		Effect.Stat.ATTACK: texture = ATTACK_UP if up else ATTACK_DOWN
		Effect.Stat.DEFENSE: texture = DEFENSE_UP if up else DEFENSE_DOWN
		Effect.Stat.MAGIC: texture = MAGIC_UP if up else MAGIC_DOWN

	$Label.text = "%s%d" % ["+" if up else "", effect.effective_value]
