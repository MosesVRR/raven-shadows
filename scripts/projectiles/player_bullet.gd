extends Area2D

@export var speed: float = 420.0
@export var damage: int = 1

func _ready() -> void:
	collision_mask = 4
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	position.y -= speed * delta
	if position.y < -16.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
	queue_free()
