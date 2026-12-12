extends CharacterBody2D
class_name AircraftController

## Fixed-direction side-scrolling flight.
## The aircraft always faces right; the level scenery moves left independently.

@export_range(50.0, 400.0, 5.0) var move_speed: float = 190.0
@export_range(0.0, 100.0, 1.0) var horizontal_margin: float = 58.0
@export_range(0.0, 100.0, 1.0) var vertical_margin: float = 38.0
@export_range(1.0, 20.0, 0.5) var propeller_fps: float = 8.0

@onready var aircraft_sprite: Sprite2D = $Sprite

var animation_clock: float = 0.0


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * move_speed
	move_and_slide()

	var viewport_size := get_viewport_rect().size
	global_position.x = clampf(global_position.x, horizontal_margin, viewport_size.x - horizontal_margin)
	global_position.y = clampf(global_position.y, vertical_margin, viewport_size.y - vertical_margin)


func _process(delta: float) -> void:
	animation_clock += delta
	var frame_duration := 1.0 / propeller_fps
	aircraft_sprite.frame = int(animation_clock / frame_duration) % aircraft_sprite.hframes
