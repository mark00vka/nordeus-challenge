class_name Move
extends RefCounted

enum Target {SELF, ENEMY}

var name : String
var effects : Array[MoveEffect]
var icon16 : Texture2D
var icon32 : Texture2D
var icon64 : Texture2D

func _init(_name : String, _effects: Array[MoveEffect], icon_index : int) -> void:
	name = _name
	effects = _effects
	icon16 = load("res://assets/16x16/fa" + str(icon_index) + ".png")
	icon32 = load("res://assets/32x32/fb" + str(icon_index) + ".png")
	icon64 = load("res://assets/64x64/fc" + str(icon_index) + ".png")

class MoveEffect:
	var effect: Effect
	var target: Target

	func _init(e : Effect, t: Target) -> void:
		effect = e
		target = t
