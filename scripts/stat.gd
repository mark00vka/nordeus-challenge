class_name Stat
extends RefCounted

var base_value : int
var effective_value : int

func copy() -> Stat:
	var c = Stat.new()
	c.base_value = base_value
	c.effective_value = effective_value
	return c
