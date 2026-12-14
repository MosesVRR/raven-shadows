extends Node2D

var age := 0.0
var destroyed := false

static func spawn(world: Node, at: Vector2, lethal: bool, large := false) -> void:
	var burst := new()
	burst.position = at.round()
	burst.destroyed = lethal
	burst.z_index = 4
	if large:
		burst.scale = Vector2(2, 2)
	world.add_child(burst)


func _process(delta: float) -> void:
	age += delta
	if age >= (0.38 if destroyed else 0.14):
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := clampf(age / (0.38 if destroyed else 0.14), 0, 1)
	var radius := (24.0 if destroyed else 8.0) * (1.0 - pow(1.0 - t, 3))
	for i in (18 if destroyed else 6):
		var ray := Vector2.RIGHT.rotated(i * 2.4)
		var point := (ray * radius * (1.0 + (i % 4) * 0.24)).round()
		draw_line(point, point + ray * 4, Color(1, 0.84 if i%2 else 0.38, 0.12, 1 - t), 2)
	if destroyed:
		for i in 7:
			var center := (Vector2.RIGHT.rotated(i * 2.4) * radius * 0.55).round()
			var size := roundf((1 - t) * (9 + i))
			draw_circle(center, size, Color("a53a16", 1 - t))
			draw_circle(center, size * 0.72, Color("ff931b", 1 - t))
	if t < 0.55:
		var flash := (18 if destroyed else 6) * (1 - t)
		draw_circle(Vector2.ZERO, flash * 0.55, Color("fffac9"))
		for axis in [Vector2.RIGHT, Vector2.DOWN]:
			draw_line(-axis * flash, axis * flash, Color("fff4a5"), 2)
