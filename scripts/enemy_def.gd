class_name EnemyDef
extends RefCounted

var display_name : String
var health : int
var attack : int
var defense : int
var magic : int
var skill_ids : Array[String]
var texture_region : Rect2

func _init(_display_name: String, h: int, a: int, d: int, m: int,
		ids: Array[String], region: Rect2) -> void:
	display_name = _display_name
	health = h
	attack = a
	defense = d
	magic = m
	skill_ids = ids
	texture_region = region
