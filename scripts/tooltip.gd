class_name Tooltip
extends PanelContainer

const BLEED = preload("uid://6r6ij53o8h24") # 677
const BURN = preload("uid://bbgov3vwut4qg") # 693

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
		if not is_inside_tree(): return
		await tween_opacity(0.0).finished
		hide()
		
func tween_opacity(to: float) -> Tween:
	if opacity_tween: opacity_tween.kill()
	opacity_tween = get_tree().create_tween()
	opacity_tween.tween_property(self, "modulate:a", to, 0.3)
	return opacity_tween

func set_content(text: String) -> void:
	text = bold_numbers(text)
	text = add_stat_icons(text)
	text = add_special_icons(text)
	content.text = text

static func bold_numbers(string: String) -> String:
	for i in 10:
		string = bold(string, str(i))
		string = italic(string, str(i))
	return string
	
static func add_stat_icons(string: String) -> String:
	for s in ["attack", "defense", "HP", "magic"]:
		string = bold(string, s)
		string = italic(string, s)
		string = string.replace(s,  "[img]res://assets/32x32/" + s + ".png[/img]" + s + " ")
		
	for s in ["ATK", "DEF", "MAG"]:
		string = bold(string, s)
		string = italic(string, s)
		
	string = string.replace("ATK",  "[img]res://assets/32x32/attack.png[/img]ATK ")
	string = string.replace("DEF",  "[img]res://assets/32x32/defense.png[/img]DEF ")
	string = string.replace("MAG",  "[img]res://assets/32x32/magic.png[/img]MAG ")
	return string
	
static func add_special_icons(string: String) -> String:
	for s in ["burn", "bleed"]:
		string = bold(string, s)
		string = italic(string, s)
		
	string = string.replace("burn",  "[img]res://assets/32x32/fb693.png[/img]burn ")
	string = string.replace("bleed",  "[img]res://assets/32x32/fb677.png[/img]bleed ")
	return string

static func bold(string: String, what: String) -> String:
	return string.replace(what, "[b]" + what + "[/b]")
	
static func italic(string: String, what: String) -> String:
	return string.replace(what, "[i]" + what + "[/i]")
