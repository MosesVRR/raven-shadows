extends Area2D

@export var speed: float = 420.0


func _process(delta: float) -> void:
	position.y -= speed * delta
	if position.y < -16.0:
		queue_free()
