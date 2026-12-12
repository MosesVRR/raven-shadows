extends CharacterBody2D
class_name AircraftController

## Initial fixed-direction side-scrolling aircraft controller.
## The aircraft faces right; the level scenery moves left independently.

@export_range(50.0, 600.0, 10.0) var move_speed: float = 220.0
@export_range(0.0, 100.0, 1.0) var screen_margin: float = 28.0

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * move_speed
	move_and_slide()

	var viewport_size := get_viewport_rect().size
	global_position.x = clampf(global_position.x, screen_margin, viewport_size.x - screen_margin)
	global_position.y = clampf(global_position.y, screen_margin, viewport_size.y - screen_margin)
