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
var weave := 22.0
var phase := 0.0
var volley := 0

func set_airframe(texture: Texture2D) -> void:
	var sprite := $Sprite as Sprite2D
	sprite.texture = texture
	sprite.scale = Vector2(2, 2)
	$Shadow.visible = false
	var shadow := sprite.duplicate() as Sprite2D
	shadow.modulate = Color(0.01, 0.04, 0.09, 0.5)
	shadow.position = Vector2(-21, 17)
	add_child(shadow)
	move_child(shadow, 0)
	var hitbox := RectangleShape2D.new()
	hitbox.size = texture.get_size() * Vector2(1.7, 1.5)
	$CollisionShape2D.shape = hitbox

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
	position.x = entry_x + sin(age * 1.7 + phase) * weave
	if is_boss:
		position.x = entry_x + sin(age * 0.86) * 156
		position.y = minf(position.y, 82 + 22 * sin(age * 1.5))
	fire_clock -= delta
	if fire_clock <= 0.0:
		fire_clock = fire_interval * randf_range(0.8, 1.3)
		fire_at_player()
	if not is_boss and position.y > 390.0:
		queue_free()


func take_damage(amount: int) -> void:
	if hull <= 0 or position.y < 14:
		return
	hull -= amount
	modulate = Color(2.3, 1.6, 1.2)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.09)
	if hull <= 0:
		destroyed.emit(score_value)
		queue_free()


func fire_at_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	# Keep shots clear of the HUD and give the pilot time to react.
	if player == null or position.y < 35 or position.y > 330:
		return
	var origin := global_position + Vector2(0, 12)
	if origin.distance_to(player.global_position) < 90.0:
		return
	volley += 1
	var count := 1
	if is_boss:
		count = 5 if hull < 90 else 3
	for i in count:
		var shot := ENEMY_SHOT_SCRIPT.new()
		var lane := i - (count - 1) * 0.5
		shot.position = origin + Vector2(lane * 16, 0)
		var aim := origin.direction_to(player.global_position)
		if is_boss and volley % 2 == 0:
			aim = Vector2.DOWN
		shot.velocity = aim.rotated(lane * 0.23) * (128.0 if is_boss else 150.0)
		get_tree().current_scene.add_child(shot)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage()


const ENEMY_SHOT_SCRIPT = preload("res://scripts/projectiles/enemy_shot.gd")
