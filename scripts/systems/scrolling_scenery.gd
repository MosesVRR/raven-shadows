extends Node2D
class_name ScrollingScenery

## Loops two adjacent landscape sprites to create continuous side-scrolling flight.

@export_range(0.0, 160.0, 1.0) var scroll_speed: float = 24.0
@export var segment_width: float = 640.0


func _process(delta: float) -> void:
	for element in get_children():
		if element is Sprite2D:
			element.position.x -= scroll_speed * delta
			if element.position.x <= -segment_width / 2.0:
				element.position.x += segment_width * 2.0
