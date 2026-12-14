extends Area2D

const MISSILE_ART = preload("res://scripts/projectiles/missile_art.gd")
const IMPACT = preload("res://scripts/projectiles/impact.gd")
@export var speed: float = 490.0
@export var damage: int = 1
var missile := false
var distance := 0.0

func _ready() -> void:
	z_index = 3
	if missile:
		speed = 295.0
		var shape := CapsuleShape2D.new()
		shape.radius = 3
		shape.height = 17
		$CollisionShape2D.shape = shape
	collision_mask = 4
	area_entered.connect(_on_area_entered)


func _draw() -> void:
	if not missile:
		draw_rect(Rect2(-2, -3, 4, 6), Color("17233699"))
		draw_rect(Rect2(-1, -2, 2, 5), Color("acbfda"))
		draw_rect(Rect2(-1, -2, 2, 3), Color("fffde6"))
		return
	# Anchor the puffs in world space as the missile advances.
	var offset := fmod(distance, 14.0)
	for i in 6:
		var y := 12 + i * 14 + offset
		if y > distance + 12:
			break
		var fade := clampf((y - 12) / 84, 0, 1)
		var center := Vector2(0, roundf(y))
		draw_circle(center, 5 + fade * 3, Color(0.7, 0.89, 1, 0.25 * (1 - fade)))
		draw_arc(center, 5 + fade * 3, 0.4 + i, 5.4 + i, 10, Color(0.8, 0.94, 1, 0.28 * (1 - fade)), 2)
	draw_rect(Rect2(-3, 8, 6, 8), Color("4686f2aa"))
	draw_rect(Rect2(-1, 8, 2, 5), Color("c2faff"))
	MISSILE_ART.draw_round(self, Vector2.ZERO)


func _physics_process(delta: float) -> void:
	position.y -= speed * delta
	if missile:
		distance += speed * delta
		queue_redraw()
	if position.y < (-110.0 if missile else -16.0):
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion() or area.is_queued_for_deletion():
		return
	if area is EnemyFighter:
		if area.hull > damage:
			IMPACT.spawn(get_tree().current_scene, position, false)
		area.take_damage(damage)
	queue_free()
