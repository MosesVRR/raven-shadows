extends Node2D
class_name ScrollingScenery

## Moves decorative scenery from right to left to create the side-scrolling effect.

@export_range(0.0, 300.0, 5.0) var scroll_speed: float = 55.0
@export var wrap_distance: float = 900.0
@export var left_wrap_limit: float = -140.0

func _process(delta: float) -> void:
	for element in get_children():
		if element is Node2D:
			element.position.x -= scroll_speed * delta
			if element.position.x < left_wrap_limit:
				element.position.x += wrap_distance
