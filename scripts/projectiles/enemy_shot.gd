extends Area2D

var velocity: Vector2 = Vector2.DOWN * 150.0

func _physics_process(delta: float) -> void:
	position += velocity * delta
	if position.y > 380.0 or position.x < -20.0 or position.x > 660.0:
		queue_free()
