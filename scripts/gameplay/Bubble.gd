extends Area2D
class_name Bubble

signal popped

@export var radius: float = 48.0
@export var speed: float = 180.0
@export var direction: Vector2 = Vector2(0.7, -0.6)
@export var color: Color = Color(1, 0.4, 0.4, 0.85)

const BOUNDS := Rect2(Vector2(0, 0), Vector2(1920, 1080))

func _ready() -> void:
	_update_collision()
	queue_redraw()

func _process(delta: float) -> void:
	position += direction.normalized() * speed * delta
	_bounce_on_bounds()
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

func _bounce_on_bounds() -> void:
	# Rebote simple contra los bordes fijos de pantalla (1920x1080)
	if position.x - radius <= BOUNDS.position.x:
		position.x = BOUNDS.position.x + radius
		direction.x = abs(direction.x)
	elif position.x + radius >= BOUNDS.end.x:
		position.x = BOUNDS.end.x - radius
		direction.x = -abs(direction.x)

	if position.y - radius <= BOUNDS.position.y:
		position.y = BOUNDS.position.y + radius
		direction.y = abs(direction.y)
	elif position.y + radius >= BOUNDS.end.y:
		position.y = BOUNDS.end.y - radius
		direction.y = -abs(direction.y)

func pop() -> void:
	popped.emit()
	queue_free()
