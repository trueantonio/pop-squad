extends CharacterBody2D
class_name Player

@export var speed: float = 320.0
@export var jump_velocity: float = -560.0
@export var gravity: float = 1500.0

@onready var muzzle: Marker2D = $Muzzle

func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_jump()
	_handle_horizontal_move()
	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		_shoot_up()

func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

func _handle_horizontal_move() -> void:
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = dir * speed

func _shoot_up() -> void:
	# Placeholder: por ahora solo imprime. El disparo real se añade en el siguiente paso.
	# Mantener la dirección hacia arriba como define el GDD.
	var spawn_pos := muzzle.global_position if muzzle else global_position
	print("Attack up from ", spawn_pos)
