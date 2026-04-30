extends Node

const COMBAT_SCENE := "res://scenes/combat_view.tscn"
const LOSE_SCENE   := "res://scenes/lose_view.tscn"
const MENU_SCENE   := "res://scenes/main_menu.tscn"

const WIN_PAUSE_SECONDS := 4.0

var enemy_sequence : Array[String] = ["Witch", "Giant Spider", "Dragon"]
var current_index : int = 0
var next_enemy_id : String = ""

func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.player_died.connect(_on_player_died)

func start_run() -> void:
	current_index = 0
	next_enemy_id = enemy_sequence[0]
	get_tree().change_scene_to_file.call_deferred(COMBAT_SCENE)

func restart() -> void:
	start_run()

func go_to_main_menu() -> void:
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)

func _on_enemy_died() -> void:
	await get_tree().create_timer(WIN_PAUSE_SECONDS).timeout
	current_index = mini(current_index + 1, enemy_sequence.size() - 1)
	next_enemy_id = enemy_sequence[current_index]
	get_tree().change_scene_to_file.call_deferred(COMBAT_SCENE)

func _on_player_died() -> void:
	get_tree().change_scene_to_file.call_deferred(LOSE_SCENE)
