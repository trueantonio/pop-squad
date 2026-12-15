extends CharacterBody2D
class_name Bubble

signal popped

@export var radius: float = 48.0
@export var speed: float = 180.0
@export var direction: Vector2 = Vector2(0.7, -0.6)
@export var color: Color = Color(1, 0.4, 0.4, 0.85)

# Límites de juego (pantalla 1920x1080 con margen de 32px por lado)
const BOUNDS := Rect2(Vector2(32, 32), Vector2(1856, 1016))

func _ready() -> void:
	_update_collision()
	queue_redraw()

func _physics_process(delta: float) -> void:
	# Movimiento manual + rebote con bloques/paredes mediante move_and_slide
	velocity = direction.normalized() * speed
	move_and_slide()

	# Rebote contra colisiones (paredes/bloques StaticBody2D)
	if get_slide_collision_count() > 0:
		var collision := get_slide_collision(0)
		var normal := collision.get_normal()
		direction = direction.bounce(normal)
		# Empuja un poco fuera para evitar quedarse pegada
		global_position += normal * 1.0

	_clamp_to_bounds()
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(1, 1, 1, 0.9), 2.0)

func _update_collision() -> void:
	var shape_node := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null:
		return
	var circle := shape_node.shape as CircleShape2D
	if circle == null:
		circle = CircleShape2D.new()
		shape_node.shape = circle
	circle.radius = radius

func _clamp_to_bounds() -> void:
	# Seguridad: mantener dentro del área jugable (margen 32px)
	var min_x := BOUNDS.position.x + radius
	var max_x := BOUNDS.end.x - radius
	var min_y := BOUNDS.position.y + radius
	var max_y := BOUNDS.end.y - radius

	if global_position.x < min_x:
		global_position.x = min_x
		direction.x = abs(direction.x)
	elif global_position.x > max_x:
		global_position.x = max_x
		direction.x = -abs(direction.x)

	if global_position.y < min_y:
		global_position.y = min_y
		direction.y = abs(direction.y)
	elif global_position.y > max_y:
		global_position.y = max_y
		direction.y = -abs(direction.y)

func pop() -> void:
	popped.emit()
	queue_free()
