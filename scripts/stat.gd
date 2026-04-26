class_name Stat
extends RefCounted

var base_value : int
var effected_value : int

func copy() -> Stat:
	var c = Stat.new()
	c.base_value = base_value
	c.effected_value = effected_value
	return c
