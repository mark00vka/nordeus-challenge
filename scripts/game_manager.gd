extends Node

const COMBAT_SCENE := "res://scenes/combat_view.tscn"
const LOSE_SCENE   := "res://scenes/lose_view.tscn"
const MENU_SCENE   := "res://scenes/main_menu.tscn"
const MOVE_EQUIP_SCENE   := "res://scenes/move_equip_screen.tscn"
const LEVEL_UP_SCENE      := "res://scenes/level_up_screen.tscn"

const END_PAUSE_SECONDS := 4.0

var enemy_sequence : Array[String] = []
var current_index : int = 0
var next_enemy_id : String = ""

var hero_stats : Dictionary = { "health": 12, "attack": 5, "defense": 5, "magic": 5 }
var hero_moves_learnt : Array[String] = ["Slash", "Shield Up", "Battle Cry", "Second Wind"]
var hero_moves_equipped : Array[String] = hero_moves_learnt

var hero_xp : int = 100:
	set(value):
		var prev_lvl = hero_level
		hero_xp = value
		for i in range(prev_lvl, hero_level):
			_on_hero_level_up()
			await EventBus.continue_on_levelup

var hero_level : int :
	get(): return int(log(hero_xp / 100.0) / log(2)) + 1

var run_loaded : bool = false

func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.hero_died.connect(_on_hero_died)

func start_run() -> void:
	current_index = 0
	run_loaded = false
	var cfg := await ApiClient.fetch_run()
	if cfg.is_empty():
		push_error("[GameManager] /run fetch failed; cannot start run")
		go_to_main_menu()
		return

	DB.populate_from_run_config(cfg)
	_apply_hero_defaults(cfg.get("hero", {}))
	_apply_encounters(cfg.get("encounters", []))
	if enemy_sequence.is_empty():
		push_error("[GameManager] /run returned no encounters")
		go_to_main_menu()
		return

	next_enemy_id = enemy_sequence[0]
	run_loaded = true
	get_tree().change_scene_to_file.call_deferred(COMBAT_SCENE)

func restart() -> void:
	start_run()

func go_to_main_menu() -> void:
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)

func go_to_next_combat() -> void:
	get_tree().change_scene_to_file.call_deferred(COMBAT_SCENE)

func _apply_hero_defaults(hero_cfg: Dictionary) -> void:
	if hero_cfg.has("stats"):
		hero_stats = hero_cfg["stats"].duplicate()
	if hero_cfg.has("starting_moves"):
		hero_moves_learnt.clear()
		for m in hero_cfg["starting_moves"]:
			hero_moves_learnt.append(m)
		hero_moves_equipped = hero_moves_learnt.duplicate_deep()

func _apply_encounters(list: Array) -> void:
	enemy_sequence.clear()
	for id in list:
		enemy_sequence.append(id)

func _on_enemy_died() -> void:
	await get_tree().create_timer(END_PAUSE_SECONDS).timeout
	_hero_gain_xp()
	print(hero_xp)
	var enemy := DB.enemies[next_enemy_id]
	hero_moves_learnt.append(enemy.move_ids.pick_random())
	current_index += 1
	if current_index >= enemy_sequence.size():
		# Run cleared. No dedicated win scene yet — return to menu.
		print("[GameManager] Run complete!")
		go_to_main_menu()
		return
	next_enemy_id = enemy_sequence[current_index]
	get_tree().change_scene_to_file.call_deferred(MOVE_EQUIP_SCENE)

func _hero_gain_xp() -> void:
	hero_xp += int(randi_range(80, 110) * 1.8 ** (hero_level-1))

func _on_hero_died() -> void:
	await get_tree().create_timer(END_PAUSE_SECONDS).timeout
	get_tree().change_scene_to_file.call_deferred(LOSE_SCENE)

func _on_hero_level_up() -> void:
	print("LEVELUP")
	get_tree().root.add_child(load(LEVEL_UP_SCENE).instantiate())

	hero_stats["health"] += 2
	hero_stats["attack"] += 1
	hero_stats["defense"] += 1
	hero_stats["magic"] += 1

	EventBus.stats_changed.emit()
