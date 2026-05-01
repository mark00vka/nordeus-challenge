extends Node

const DEFAULT_BASE_URL := "https://nordeus.artguessr.org"
const OVERRIDE_PATH := "user://api_override.cfg"

var base_url : String = DEFAULT_BASE_URL

func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(OVERRIDE_PATH) == OK:
		base_url = cfg.get_value("api", "base_url", DEFAULT_BASE_URL)
		print("[ApiConfig] Override loaded: ", base_url)
	else:
		print("[ApiConfig] Using default: ", base_url)
