extends CanvasLayer

@onready var xp_progress_bar: TextureProgressBar = $VBoxContainer/XPProgressBar
@onready var label: Label = $VBoxContainer/XPProgressBar/Label
@onready var hero_level: Label = $VBoxContainer/HeroLevel
@onready var points_label: Label = $VBoxContainer/PointsLabel
@onready var health_button: Button = $VBoxContainer/StatButtons/HealthButton
@onready var attack_button: Button = $VBoxContainer/StatButtons/AttackButton
@onready var defense_button: Button = $VBoxContainer/StatButtons/DefenseButton
@onready var magic_button: Button = $VBoxContainer/StatButtons/MagicButton
@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var continue_hint: Label = $VBoxContainer/ContinueButton/ContinueHint

var points_remaining : int = 3

func _ready() -> void:
	hero_level.text = "Level: %d" % GameManager.hero_level
	health_button.pressed.connect(_spend.bind("health"))
	attack_button.pressed.connect(_spend.bind("attack"))
	defense_button.pressed.connect(_spend.bind("defense"))
	magic_button.pressed.connect(_spend.bind("magic"))
	_refresh_points()

func _spend(stat: String) -> void:
	if points_remaining == 0: return
	GameManager.hero_stats[stat] += 1
	points_remaining -= 1
	EventBus.stats_changed.emit()
	_refresh_points()

func _refresh_points() -> void:
	points_label.text = "Points remaining: %d" % points_remaining
	var spent := points_remaining == 0
	health_button.disabled = spent
	attack_button.disabled = spent
	defense_button.disabled = spent
	magic_button.disabled = spent
	continue_button.disabled = not spent
	continue_hint.modulate.a = 0.5 if spent else 0.15

func _on_continue_button_pressed() -> void:
	EventBus.continue_on_levelup.emit()
	queue_free()

func _input(event: InputEvent) -> void:
	if points_remaining > 0: return
	if event.is_action_pressed("ui_accept"):
		continue_button.pressed.emit()
