extends Node2D

const MISSILE_ART = preload("res://scripts/projectiles/missile_art.gd")

signal collected(ordnance: bool)

var ordnance := false
var age := 0.0

func _process(delta: float) -> void:
	age += delta
	position.y += 54.0 * delta
	var pilot := get_tree().get_first_node_in_group("player") as Node2D
	if pilot != null and global_position.distance_squared_to(pilot.global_position) < 24.0 * 24.0:
		collected.emit(ordnance)
		queue_free()
	elif position.y > 380:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var pulse := sin(age * 6.0)
	draw_circle(Vector2.ZERO, 15, Color("0e233355"))
	draw_arc(Vector2.ZERO, 17 + pulse, 0, TAU, 16, Color("99e5fa", 0.38 + pulse * 0.15), 3)
	if ordnance:
		MISSILE_ART.draw_pair(self)
	else:
		for i in range(-4, 5):
			var width := 2 + roundi(8 * pow(1 - absf(i) / 4.0, 2))
			draw_rect(Rect2(-width, i * 2 - 1, width * 2, 2), Color("ffae14"))
		draw_circle(Vector2.ZERO, 3, Color("fff7bb"))
