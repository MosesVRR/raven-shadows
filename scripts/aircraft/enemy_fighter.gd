extends Area2D
class_name EnemyFighter

signal destroyed(points: int)

@export var flight_speed: float = 66.0
@export var hull: int = 2
@export var score_value: int = 250
@export var fire_interval: float = 1.8
@export var is_boss: bool = false

var age: float = 0.0
var fire_clock: float = 0.8
var entry_x: float

func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	entry_x = position.x
	body_entered.connect(_on_body_entered)
	add_to_group("enemies")
	fire_clock = randf_range(0.6, fire_interval)


func _physics_process(delta: float) -> void:
	age += delta
	position.y += flight_speed * delta
	position.x = entry_x + sin(age * 1.7) * 22.0
	if is_boss:
		position.y = minf(position.y, 70.0)
	fire_clock -= delta
	if fire_clock <= 0.0:
		fire_clock = fire_interval * randf_range(0.8, 1.3)
		fire_at_player()
	if not is_boss and position.y > 390.0:
		queue_free()


func take_damage(amount: int) -> void:
	hull -= amount
	if hull <= 0:
		destroyed.emit(score_value)
		queue_free()


func fire_at_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	var shot := Area2D.new()
	shot.name = "EnemyShot"
	shot.collision_layer = 8
	shot.collision_mask = 2
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 4.0
	shape.shape = circle
	shot.add_child(shape)
	var glow := Polygon2D.new()
	glow.color = Color(1.0, 0.28, 0.12)
	glow.polygon = PackedVector2Array([-3, -3, 3, -3, 3, 3, -3, 3])
	shot.add_child(glow)
	shot.set_script(ENEMY_SHOT_SCRIPT)
	shot.set("velocity", (player.global_position - global_position).normalized() * 150.0)
	shot.body_entered.connect(func(body: Node2D) -> void:
		if body.has_method("take_damage"):
			body.take_damage()
		shot.queue_free()
	)
	shot.global_position = global_position + Vector2(0, 12)
	get_tree().current_scene.add_child(shot)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage()


const ENEMY_SHOT_SCRIPT: Script = preload("res://scripts/projectiles/enemy_shot.gd")
