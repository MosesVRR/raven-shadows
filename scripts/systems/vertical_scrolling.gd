extends Node2D
class_name VerticalScrolling

## Moves two adjoining terrain segments down the screen to simulate forward flight.

@export_range(0.0, 180.0, 1.0) var scroll_speed: float = 54.0
@export var segment_height: float = 360.0


func _process(delta: float) -> void:
	for child in get_children():
		if child is Sprite2D:
			child.position.y += scroll_speed * delta
			if child.position.y >= segment_height * 1.5:
				child.position.y -= segment_height * 2.0
