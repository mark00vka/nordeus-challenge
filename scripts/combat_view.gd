extends Node2D

@export var player : Player
@export var enemy : Enemy
@export var player_skills_view : SkillsView
@export var enemy_skills_view : SkillsView

func _ready() -> void:
	for i in player.starting_skills.size():
		player_skills_view.set_skill(i, player.starting_skills[i])

	for i in enemy.skills.size():
		enemy_skills_view.set_skill(i, enemy.skills[i])
	enemy_skills_view.set_interactive(false)

	var sequence := CombatSequence.new(player, enemy)
	add_child(sequence)
