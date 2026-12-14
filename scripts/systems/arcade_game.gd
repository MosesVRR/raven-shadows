extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy_fighter.tscn")

@onready var player: AircraftController = $Aircraft
@onready var score_label: Label = $HUD/Score
@onready var lives_label: Label = $HUD/Lives
@onready var weapon_label: Label = $HUD/Weapon
@onready var hull_fill: ColorRect = $HUD/HullFill
@onready var end_label: Label = $HUD/GameOver
@onready var ocean: Node2D = $World/Ocean
@onready var terrain: Node2D = $World/Terrain
@onready var outer: Node2D = $World/Outer

var score: int = 10000
var elapsed: float = 0.0
var spawn_clock: float = 1.2
var defeated: int = 0
var game_over: bool = false
var mission_recorded: bool = false
var boss_active: bool = false

func _ready() -> void:
	SoundEffects.set_track("combat")
	ocean.visible = PilotData.sector == "BRAVO"
	terrain.visible = PilotData.sector == "TANGO"
	outer.visible = PilotData.sector == "OUTER"
	player.lives = PilotData.lives
	player.weapon_tier = PilotData.weapon_tier
	player.add_to_group("player")
	player.lives_changed.connect(_on_lives_changed)
	player.bombs_changed.connect(_on_bombs_changed)
	player.destroyed.connect(_on_player_destroyed)
	_update_hud()


func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("fire"):
			get_tree().change_scene_to_file("res://scenes/launcher.tscn")
		return
	elapsed += delta
	spawn_clock -= delta
	if spawn_clock <= 0.0 and not boss_active:
		_spawn_enemy()
		spawn_clock = maxf(0.48, 1.65 - elapsed * 0.012) * randf_range(0.78, 1.22)


func _spawn_enemy() -> void:
	if defeated > 0 and defeated % 15 == 0:
		_spawn_boss()
		return
	var enemy := ENEMY_SCENE.instantiate() as EnemyFighter
	var roll := randi_range(0, 9)
	if roll < 5:
		enemy.hull = 1
		enemy.flight_speed = 105.0
		enemy.fire_interval = 2.8
		enemy.score_value = 150
		enemy.scale = Vector2(0.78, 0.78)
	elif roll < 9:
		enemy.hull = 2
		enemy.flight_speed = 66.0
		enemy.fire_interval = 1.8
		enemy.score_value = 250
	else:
		enemy.hull = 5
		enemy.flight_speed = 42.0
		enemy.fire_interval = 1.2
		enemy.score_value = 600
		enemy.scale = Vector2(1.3, 1.3)
	enemy.position = Vector2(randf_range(42.0, 598.0), -24.0)
	enemy.flight_speed = (enemy.flight_speed + minf(elapsed * 0.2, 38.0)) * PilotData.difficulty_factor
	enemy.fire_interval = maxf(0.8, enemy.fire_interval - elapsed * 0.005)
	enemy.destroyed.connect(func(value: int): _on_enemy_destroyed(value, enemy.is_boss))
	add_child(enemy)


func _spawn_boss() -> void:
	boss_active = true
	var boss := ENEMY_SCENE.instantiate() as EnemyFighter
	boss.is_boss = true
	boss.hull = 55
	boss.flight_speed = 24.0
	boss.fire_interval = maxf(0.7, 1.25 / PilotData.difficulty_factor)
	boss.score_value = 12000
	boss.scale = Vector2(2.25, 2.25)
	boss.position = Vector2(320, -32)
	boss.destroyed.connect(func(value: int): _on_enemy_destroyed(value, true))
	add_child(boss)


func _on_enemy_destroyed(value: int, is_boss: bool) -> void:
	SoundEffects.play_hit()
	score += value
	defeated += 1
	if defeated % 10 == 0:
		score += 1000
	if is_boss:
		boss_active = false
		game_over = true
		player.set_physics_process(false)
		player.collision_layer = 0
		end_label.text = "SECTOR CLEARED"
		end_label.visible = true
		_record_mission()
	_update_hud()


func _on_lives_changed(_value: int) -> void:
	PilotData.lives = player.lives
	_update_hud()


func _on_bombs_changed(_value: int) -> void:
	_update_hud()


func _on_player_destroyed() -> void:
	game_over = true
	end_label.text = "MISSION FAILED"
	_record_mission()
	end_label.visible = true
	weapon_label.text = "SPACE: RETURN TO HANGAR"
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()


func _record_mission() -> void:
	if not mission_recorded:
		PilotData.last_mission_score = score
		PilotData.credits += score
		PilotData.return_to_hangar = true
		mission_recorded = true


func _update_hud() -> void:
	score_label.text = "$%08d" % score
	lives_label.text = "AIRCRAFT  x %d" % player.lives
	weapon_label.text = "SPACE: RETURN TO HANGAR" if game_over else "BOMBS  x %d" % PilotData.bombs
	hull_fill.size.y = 72.0 * float(player.lives) / 3.0
	hull_fill.position.y = 36.0 + (72.0 - hull_fill.size.y)
	if player.lives <= 1:
		hull_fill.color = Color(0.82, 0.22, 0.14, 0.95)
