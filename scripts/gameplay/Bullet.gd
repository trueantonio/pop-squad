extends Area2D
class_name Bullet

@export var speed: float = 900.0
@export var direction: Vector2 = Vector2.UP

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	global_position += direction.normalized() * speed * delta
	# Limpieza fuera de pantalla (con margen)
	if global_position.y < -120 or global_position.y > 1200 or global_position.x < -120 or global_position.x > 2040:
		queue_free()

func _on_body_entered(body: Node) -> void:
	_try_pop(body)

func _on_area_entered(area: Area2D) -> void:
	_try_pop(area)

func _try_pop(target: Node) -> void:
	if target.has_method("pop"):
		target.pop()
		queue_free()
