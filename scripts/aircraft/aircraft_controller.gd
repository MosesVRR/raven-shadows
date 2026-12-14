extends CharacterBody2D
class_name AircraftController

signal lives_changed(value: int)
signal bombs_changed(value: int)
signal destroyed

## Top-down player aircraft. Nose remains pointed toward the top of the screen.

@export_range(80.0, 420.0, 5.0) var move_speed: float = 220.0
@export_range(0.0, 60.0, 1.0) var screen_margin: float = 20.0
@export_range(1.0, 20.0, 0.5) var animation_fps: float = 8.0

@onready var sprite: Sprite2D = $Sprite
var animation_clock: float = 0.0
var shot_cooldown: float = 0.0
var missiles_active := false
var missile_cooldown := 0.0
var lives: int = 3
var shield := 0
var shield_delay := 0.0
var invulnerable: float = 0.0
var weapon_tier: int = 0
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/player_bullet.tscn")


func _physics_process(delta: float) -> void:
	if shield_delay > 0:
		shield_delay -= delta
		if shield_delay <= 0:
			shield = 1
			lives_changed.emit(lives)
	if invulnerable > 0.0:
		invulnerable = maxf(0.0, invulnerable - delta)
		sprite.modulate = Color(1.8, 2.2, 2.5, 0.65) if int(invulnerable * 12.0) % 2 == 0 else Color.WHITE
	else:
		sprite.modulate = Color.WHITE

	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * move_speed
	move_and_slide()

	var bounds := get_viewport_rect().size
	global_position.x = clampf(global_position.x, screen_margin, bounds.x - screen_margin)
	global_position.y = clampf(global_position.y, screen_margin + 18.0, bounds.y - screen_margin)

	shot_cooldown = maxf(0.0, shot_cooldown - delta)
	missile_cooldown = maxf(0.0, missile_cooldown - delta)
	if Input.is_action_pressed("fire") and shot_cooldown <= 0.0:
		fire_weapon()
		shot_cooldown = [0.14, 0.13, 0.11][clampi(weapon_tier, 0, 2)]
	if missiles_active and Input.is_action_pressed("fire") and missile_cooldown <= 0.0:
		SoundEffects.play_effect("launch")
		_spawn_bullet(Vector2(-6, -14), 3, true)
		_spawn_bullet(Vector2(6, -14), 3, true)
		missile_cooldown = 0.44
	if Input.is_action_just_pressed("special"):
		use_bomb()


func _process(delta: float) -> void:
	animation_clock += delta
	sprite.frame = int(animation_clock * animation_fps) % sprite.hframes
	queue_redraw()


func _draw() -> void:
	if not sprite.visible:
		return
	var length := 8 + int(animation_clock * 24) % 3 * 2
	for x in [-5, 5]:
		draw_rect(Rect2(x - 3, 16, 6, length + 3), Color("78cfff44"))
		draw_rect(Rect2(x - 1, 16, 2, length), Color("affaffaa"))


func fire_weapon() -> void:
	SoundEffects.play_shot()
	var damage: int = [1, 2, 3][clampi(weapon_tier, 0, 2)]
	if weapon_tier == 0:
		_spawn_bullet(Vector2(-8, -19), damage)
		_spawn_bullet(Vector2(8, -19), damage)
	else:
		_spawn_bullet(Vector2(0, -23), damage)


func _spawn_bullet(offset: Vector2, damage: int, missile := false) -> void:
	var bullet := PROJECTILE_SCENE.instantiate() as Area2D
	bullet.global_position = global_position + offset
	bullet.set("damage", damage)
	bullet.set("missile", missile)
	get_tree().current_scene.add_child(bullet)


func use_bomb() -> void:
	if PilotData.bombs <= 0:
		return
	PilotData.bombs -= 1
	SoundEffects.play_bomb()
	bombs_changed.emit(PilotData.bombs)
	get_tree().call_group("enemy_shots", "queue_free")
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("take_damage"):
			enemy.take_damage(36 if enemy.is_boss else 99)
	var flash := get_tree().current_scene.get_node_or_null("HUD/BombFlash") as ColorRect
	if flash != null:
		flash.visible = true
		flash.modulate.a = 0.55
		var tween := create_tween()
		tween.tween_property(flash, "modulate:a", 0.0, 0.42)
		tween.tween_callback(func(): flash.visible = false)


func take_damage() -> void:
	if invulnerable > 0.0 or lives <= 0:
		return
	if shield > 0:
		shield -= 1
	else:
		lives -= 1
	shield_delay = 7.0
	SoundEffects.play_hit()
	lives_changed.emit(lives)
	if lives <= 0:
		destroyed.emit()
		queue_free()
	else:
		invulnerable = 1.8
