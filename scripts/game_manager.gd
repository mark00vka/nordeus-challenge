extends Node

const COMBAT_SCENE := "res://scenes/combat_view.tscn"
const LOSE_SCENE   := "res://scenes/lose_view.tscn"
const MENU_SCENE   := "res://scenes/main_menu.tscn"
const MOVE_EQUIP_SCENE    := "res://scenes/move_equip_screen.tscn"
const LEVEL_UP_SCENE      := "res://scenes/level_up_screen.tscn"
const NEW_MOVE_SCENE      := "res://scenes/new_move_view.tscn"
const COMBAT_SELECTION_SCENE      := "res://scenes/combat_selection_view.tscn"

const END_PAUSE_SECONDS := 4.0

var enemy_sequence : Array[String] = []
var current_index : int = 0
var current_enemy_id : String = ""
var enemy_levels : Dictionary[String, int] = {}

var hero_stats : Dictionary = { "health": 12, "attack": 5, "defense": 5, "magic": 5 }
var hero_moves_learned : Array[String] = ["Slash", "Shield Up", "Battle Cry", "Second Wind"]
var hero_moves_equipped : Array[String] = hero_moves_learned

var hero_xp : int = 0:
	set(value):
		var prev_lvl = hero_level
		hero_xp = value
		for i in range(prev_lvl, hero_level):
			_on_hero_level_up()
			await EventBus.continue_on_levelup

var hero_level : int :
	get(): return int(log((hero_xp + 100) / 100.0) / log(2)) + 1

var run_loaded : bool = false

func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.hero_died.connect(_on_hero_died)
	EventBus.enemy_selected.connect(_on_enemy_selected)

func start_run() -> void:
	enemy_levels.clear()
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

	run_loaded = true
	get_tree().change_scene_to_file.call_deferred(COMBAT_SELECTION_SCENE)

func restart() -> void:
	start_run()

func go_to_main_menu() -> void:
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)

func enemy_level(id: String) -> int:
	return enemy_levels.get(id, 1)

func _on_enemy_selected(enemy_id: String) -> void:
	if not DB.enemies.has(enemy_id):
		push_error("[GameManager] enemy_selected: unknown id '%s'" % enemy_id)
		return
	current_enemy_id = enemy_id
	if hero_moves_equipped < hero_moves_learned:
		get_tree().change_scene_to_file.call_deferred(MOVE_EQUIP_SCENE)
	else: go_to_next_combat()

func go_to_next_combat() -> void:
	get_tree().change_scene_to_file.call_deferred(COMBAT_SCENE)

func go_to_combat_selection() -> void:
	get_tree().change_scene_to_file.call_deferred(COMBAT_SELECTION_SCENE)

func _apply_hero_defaults(hero_cfg: Dictionary) -> void:
	if hero_cfg.has("stats"):
		hero_stats = hero_cfg["stats"].duplicate()
	if hero_cfg.has("starting_moves"):
		hero_moves_learned.clear()
		for m in hero_cfg["starting_moves"]:
			hero_moves_learned.append(m)
		hero_moves_equipped = hero_moves_learned.duplicate_deep()

func _apply_encounters(list: Array) -> void:
	enemy_sequence.clear()
	for id in list:
		enemy_sequence.append(id)

func _on_enemy_died() -> void:
	await get_tree().create_timer(END_PAUSE_SECONDS).timeout
	_hero_gain_xp()
	enemy_levels[current_enemy_id] = enemy_level(current_enemy_id) + 1
	_on_hero_move_learned()

	get_tree().change_scene_to_file.call_deferred(COMBAT_SELECTION_SCENE)

func _hero_gain_xp() -> void:
	var enemy_lvl := enemy_level(current_enemy_id)
	hero_xp += int(randi_range(80, 110) * 1.8 ** (enemy_lvl - 1))

func _on_hero_died() -> void:
	await get_tree().create_timer(END_PAUSE_SECONDS).timeout
	get_tree().change_scene_to_file.call_deferred(COMBAT_SELECTION_SCENE)

func _on_hero_level_up() -> void:
	get_tree().root.add_child(load(LEVEL_UP_SCENE).instantiate())

	hero_stats["health"] += 2
	hero_stats["attack"] += 1
	hero_stats["defense"] += 1
	hero_stats["magic"] += 1

	EventBus.stats_changed.emit()

func _on_hero_move_learned() -> void:
	var enemy := DB.enemies[current_enemy_id]
	var moves_to_learn : Array
	
	for move in enemy.move_ids:
		if not hero_moves_learned.has(move):
			moves_to_learn.append(move)
	if moves_to_learn.size() == 0: return
	
	var move_learned = moves_to_learn.pick_random()
	hero_moves_learned.append(move_learned)
	
	var new_move_view = load(NEW_MOVE_SCENE).instantiate()
	get_tree().root.add_child(new_move_view)
	new_move_view.set_move(DB.moves[move_learned])
	
	await EventBus.continue_on_new_move
