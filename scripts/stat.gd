class_name Stat
extends RefCounted

var base_value : int
var effective_value : int :
	set(value):
		effective_value = max(0, value)

func copy() -> Stat:
	var c = Stat.new()
	c.base_value = base_value
	c.effective_value = effective_value
	return c
