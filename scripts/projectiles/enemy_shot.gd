extends Area2D

var velocity: Vector2 = Vector2.DOWN * 150.0


func _ready() -> void:
	add_to_group("enemy_shots")
	z_index = 8
	collision_layer = 8
	collision_mask = 2
	var hitbox := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.0
	hitbox.shape = circle
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	var tail := -velocity.normalized()
	draw_line(tail * 3, tail * 13, Color("aaff4916"), 3)
	draw_circle(Vector2.ZERO, 8, Color("55ff6200"))
	draw_circle(Vector2.ZERO, 6, Color("47101b"))
	draw_circle(Vector2.ZERO, 5, Color("ff5917"))
	draw_circle(Vector2.ZERO, 3.5, Color("ffcf26"))
	draw_rect(Rect2(-2, -2, 4, 4), Color("ffffd1"))


func _physics_process(delta: float) -> void:
	position += velocity * delta
	if not get_viewport_rect().grow(16).has_point(position):
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not is_queued_for_deletion() and body is AircraftController:
		body.take_damage()
		queue_free()
