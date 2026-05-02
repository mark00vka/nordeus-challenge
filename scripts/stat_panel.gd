class_name StatPanel
extends TextureRect

@onready var blink_rect: ColorRect = $BlinkRect
@onready var label: Label = $Label

var blink_tween : Tween

func blink() -> void:
	blink_rect.show()
	blink_tween = get_tree().create_tween()
	blink_tween.tween_property(blink_rect, "modulate:a", 1.0, 0.1)
	blink_tween.tween_property(blink_rect, "modulate:a", 0.0, 0.1)
	await blink_tween.finished
	blink_rect.hide()
