extends Node2D

## Nivel de prueba mínimo y estable.
## Objetivo: validar movimiento, salto, disparo (placeholder) y burbujas rebotando.
## Controles: WASD mover, Space saltar, LMB disparar (log), F1 spawn burbuja, Esc menú.

@export var bubble_scene: PackedScene

@onready var bubbles_container: Node2D = $Bubbles
@onready var info_label: Label = $UI/InfoLabel

func _ready() -> void:
	_update_info()
	# Una burbuja inicial para ver algo en pantalla.
	_spawn_bubble(Vector2(960, 260), 48.0, Vector2(0.7, -0.6), Color(1, 0.35, 0.35, 0.85))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		GameManager.go_to_main_menu()
	elif event.is_action_pressed("spawn_bubble"):
		_spawn_random_bubble()

func _spawn_random_bubble() -> void:
	var radius := randf_range(20.0, 56.0)
	var pos := Vector2(randf_range(120.0, 1800.0), randf_range(120.0, 420.0))
	var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, -0.2))
	if dir.length() < 0.1:
		dir = Vector2(0.7, -0.6)
	var col := Color.from_hsv(randf(), 0.7, 1.0, 0.85)
	_spawn_bubble(pos, radius, dir, col)

func _spawn_bubble(pos: Vector2, radius: float, dir: Vector2, col: Color) -> void:
	if bubble_scene == null:
		push_error("TestLevel: bubble_scene no asignada.")
		return
	var bubble := bubble_scene.instantiate()
	bubble.position = pos
	bubble.set("radius", radius)
	bubble.set("direction", dir)
	bubble.set("color", col)
	bubbles_container.add_child(bubble)
	_update_info()

func _update_info() -> void:
	var count := bubbles_container.get_child_count() if bubbles_container else 0
	if info_label:
		info_label.text = "POP SQUAD - Test Level | Burbujas: %d | F1: nueva burbuja | Esc: menú" % count
