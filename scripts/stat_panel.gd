class_name StatPanel
extends TextureRect

const ATTACK_UP = preload("uid://cok61nq7e8d7a")
const MAGIC_UP = preload("uid://mfhtcytcknmq")
const HEALTH_UP = preload("uid://it533c10pqqk")
const DEFENSE_UP = preload("uid://cvbj5ogrs5jr3")
const ATTACK_DOWN = preload("uid://b40nf32fm2im7")
const MAGIC_DOWN = preload("uid://qkoj8k8l8yja")
const HEALTH_DOWN = preload("uid://dkofa0208w65g")
const DEFENSE_DOWN = preload("uid://bmxxuudo5n87i")

@export var stat_type : Effect.Stat

@onready var blink_rect: ColorRect = $BlinkRect
@onready var label: Label = $Label

var amount: int = 0
var blink_tween : Tween

func change_amount(new_amount: int) -> void:
	if new_amount > amount:
		pass
	elif new_amount < amount:
		pass
	else: return
		
	label.text = str(new_amount)
	#blink()

func blink() -> void:
	blink_rect.show()
	blink_tween = get_tree().create_tween()
	blink_tween.tween_property(blink_rect, "modulate:a", 1.0, 0.1)
	blink_tween.tween_property(blink_rect, "modulate:a", 0.0, 0.1)
	await blink_tween.finished
	blink_rect.hide()
