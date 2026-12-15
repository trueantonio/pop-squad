extends Node

## Estado global mínimo. Mantener simple y estable.
## Nota: este script es un autoload (singleton). NO usar class_name aquí.

signal score_changed(new_score: int)

var score: int = 0
var current_level: int = 1

func _ready() -> void:
	# Punto único para inicialización global.
	pass

func reset_run() -> void:
	score = 0
	current_level = 1
	score_changed.emit(score)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")

func go_to_test_level() -> void:
	get_tree().change_scene_to_file("res://scenes/gameplay/test_level.tscn")
