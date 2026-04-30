class_name Tooltip
extends PanelContainer

var opacity_tween: Tween = null

const OFFSET: Vector2 = Vector2(1,1) * 20

@onready var content: RichTextLabel = $Content

func _ready() -> void:
	var parent = get_parent() as Control
	parent.mouse_entered.connect(toggle.bind(true))
	parent.mouse_exited.connect(toggle.bind(false))
	#hide()

func _input(event: InputEvent) -> void:
	if visible and event is InputEventMouseMotion:
		var pos = get_global_mouse_position() + OFFSET
		global_position.x = clamp(pos.x, 0.0, get_viewport_rect().size.x - size.x)
		global_position.y = clamp(pos.y, 0.0, get_viewport_rect().size.y - size.y)

func toggle(on: bool) -> void:
	if on:
		show()
		modulate.a = 0.0
		tween_opacity(1.0)
	else:
		modulate.a = 1.0
		await tween_opacity(0.0).finished
		hide()
		
func tween_opacity(to: float) -> Tween:
	if opacity_tween: opacity_tween.kill()
	opacity_tween = get_tree().create_tween()
	opacity_tween.tween_property(self, "modulate:a", to, 0.3)
	return opacity_tween

func set_content(text: String) -> void:
	for i in 9:
		text = bold(text, str(i))
		text = italic(text, str(i))
	
	for s in ["attack", "defense", "health", "magic"]:
		text = bold(text, s)
		text = italic(text, s)
		#text = text.replace(s, "[img]res://assets/32x32/" + s + ".png[/img]")
		text = text.replace(s, s + " [img]res://assets/32x32/" + s + ".png[/img]")
	content.text = text

static func bold(string: String, what: String) -> String:
	return string.replace(what, "[b]" + what + "[/b]")
	
static func italic(string: String, what: String) -> String:
	return string.replace(what, "[i]" + what + "[/i]")
