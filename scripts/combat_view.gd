extends Node2D

@export var hero : Hero
@export var enemy : Enemy
@export var hero_moves_view : MovesView
@export var enemy_moves_view : MovesView

func _ready() -> void:
	for i in hero.moves.size():
		hero_moves_view.set_move(i, hero.moves[i])

	for i in enemy.moves.size():
		enemy_moves_view.set_move(i, enemy.moves[i])
	enemy_moves_view.set_interactive(false)

	var sequence := CombatSequence.new(hero, enemy)
	add_child(sequence)
