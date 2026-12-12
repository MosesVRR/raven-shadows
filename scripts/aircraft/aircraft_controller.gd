extends CharacterBody2D
class_name AircraftController

## Top-down player aircraft. Nose remains pointed toward the top of the screen.

@export_range(80.0, 420.0, 5.0) var move_speed: float = 220.0
@export_range(0.0, 60.0, 1.0) var screen_margin: float = 20.0
@export_range(1.0, 20.0, 0.5) var animation_fps: float = 8.0

@onready var sprite: Sprite2D = $Sprite
var animation_clock: float = 0.0
var shot_cooldown: float = 0.0
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()

	var bounds := get_viewport_rect().size
	global_position.x = clampf(global_position.x, screen_margin, bounds.x - screen_margin)
	global_position.y = clampf(global_position.y, screen_margin + 18.0, bounds.y - screen_margin)

	shot_cooldown = maxf(0.0, shot_cooldown - delta)
	if Input.is_action_pressed("fire") and shot_cooldown <= 0.0:
		fire_weapon()
		shot_cooldown = 0.18


func _process(delta: float) -> void:
	animation_clock += delta
	sprite.frame = int(animation_clock * animation_fps) % sprite.hframes


func fire_weapon() -> void:
	var bullet := PROJECTILE_SCENE.instantiate()
	bullet.global_position = global_position + Vector2(-8, -19)
	get_tree().current_scene.add_child(bullet)
	var second_bullet := PROJECTILE_SCENE.instantiate()
	second_bullet.global_position = global_position + Vector2(8, -19)
	get_tree().current_scene.add_child(second_bullet)
