extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy_fighter.tscn")
const PICKUP = preload("res://scripts/systems/sortie_pickup.gd")
const IMPACT = preload("res://scripts/projectiles/impact.gd")
const MISSILE_ART = preload("res://scripts/projectiles/missile_art.gd")
var missile_icon := Node2D.new()
const DART = preload("res://assets/aircraft/dart.png")
const SKATE = preload("res://assets/aircraft/skate.png")
const LEVIATHAN = preload("res://assets/aircraft/leviathan.png")

@onready var player: AircraftController = $Aircraft
@onready var score_label = $HUD/Score
@onready var lives_label: Label = $HUD/Lives
@onready var weapon_label: Label = $HUD/Weapon
const INSTRUMENTS = preload("res://scripts/systems/flight_instruments.gd")
const STATION = preload("res://scripts/systems/coastal_station.gd")
const BAY = preload("res://scripts/systems/recovery_bay.gd")
const BOSS_HP := 215
var instruments := INSTRUMENTS.new()
var boss_target: EnemyFighter
var next_station := 0
var recovering := false
var recovery_time := 0.0
var landing_view: SubViewportContainer
@onready var end_label: Label = $HUD/GameOver
@onready var ocean: Node2D = $World/Ocean
@onready var terrain: Node2D = $World/Terrain
@onready var outer: Node2D = $World/Outer

var score: int = 0
var elapsed: float = 0.0
var spawn_clock: float = 1.2
var defeated: int = 0
var game_over: bool = false
var mission_recorded: bool = false
var boss_active: bool = false
var formation := 0

# Time, center, count, type. Short gaps let the player line up on surface sites.
const BRAVO_FLIGHTS := [
	[2,320,3,0], [6,175,2,5], [10,418,3,0], [14,320,2,5],
	[18,240,3,5], [23,460,2,9], [27,154,3,0], [30,332,3,5],
	[35,390,2,9], [40,255,4,0], [44,140,2,5], [46,496,2,5],
	[51,346,3,9], [57,244,3,0], [60,390,4,0], [64,198,2,5],
	[68,440,2,5], [72,320,3,9], [77,208,3,0], [79,430,3,0],
	[84,345,4,5], [88,159,2,9], [93,355,3,0], [96,443,3,5],
	[101,302,3,9], [107,178,3,0], [111,432,3,5], [115,282,4,0],
	[118,318,2,9], [124,461,3,0], [127,173,3,5], [130,300,3,0],
	[134,440,2,9], [139,327,4,5], [143,142,2,0], [145,511,2,0],
	[149,272,3,9], [155,384,4,0], [159,238,3,5], [164,446,2,5],
	[167,174,2,9], [171,325,4,0], [175,448,3,5], [178,222,3,5],
	[182,326,4,0]
]

# Distance along the chart in seconds, horizontal coordinate and platform type.
const SITES := [
	[12,150,0], [20,452,1], [29,104,2], [32,526,0], [36,174,1], [36,480,2],
	[44,530,1], [49,102,0], [53,203,2], [53,465,1], [62,321,0],
	[71,515,2], [82,132,1], [90,90,2], [95,514,0], [98,178,1],
	[103,132,2], [103,510,2], [112,470,1], [119,217,0], [132,522,1],
	[139,146,2], [147,465,2], [153,110,0], [161,474,1], [161,185,2],
	[170,502,0], [176,194,1]
]

func _ready() -> void:
	SoundEffects.set_track("combat")
	ocean.visible = PilotData.sector == "BRAVO"
	terrain.visible = PilotData.sector == "TANGO"
	outer.visible = PilotData.sector == "OUTER"
	ocean.set_process(false)
	$HUD.add_child(instruments)
	player.shield = 1 if ocean.visible else 0
	player.lives = PilotData.lives
	player.weapon_tier = PilotData.weapon_tier
	player.add_to_group("player")
	player.lives_changed.connect(_on_lives_changed)
	player.bombs_changed.connect(_on_bombs_changed)
	player.destroyed.connect(_on_player_destroyed)
	missile_icon.position = Vector2(548, 11)
	missile_icon.draw.connect(MISSILE_ART.draw_pair.bind(missile_icon))
	$HUD.add_child(missile_icon)
	_update_hud()


func _process(delta: float) -> void:
	if recovering:
		_recover(delta)
		return
	if game_over:
		if Input.is_action_just_pressed("fire"):
			get_tree().change_scene_to_file("res://scenes/launcher.tscn")
		return
	elapsed += delta
	if ocean.visible:
		# Stop at open sea if the boss fight runs long.
		$World/Ocean/OceanSegmentA.position.y = minf(4096, -3736 + roundf(elapsed * 38))
		instruments.progress = minf(1.0, elapsed / 188.0)
		instruments.charging = 1.0 - player.shield_delay / 7.0
		if is_instance_valid(boss_target):
			instruments.boss_fraction = float(boss_target.hull) / BOSS_HP
		_advance_coast()
	else:
		spawn_clock -= delta
		if spawn_clock <= 0.0 and not boss_active:
			_spawn_enemy()
			spawn_clock = maxf(0.48, 1.65 - elapsed * 0.012) * randf_range(0.78, 1.22)


func _advance_coast() -> void:
	while next_station < SITES.size() and elapsed >= SITES[next_station][0] - 1:
		var site: Array = SITES[next_station]
		var station := STATION.new()
		station.kind = site[2]
		station.position = Vector2(site[1], -38)
		station.destroyed.connect(_on_enemy_destroyed.bind(station))
		add_child(station)
		next_station += 1
	if formation < BRAVO_FLIGHTS.size():
		var flight: Array = BRAVO_FLIGHTS[formation]
		if elapsed >= flight[0]:
			for i in flight[2]:
				var lane: float = i - (flight[2] - 1) * 0.5
				_spawn_enemy(flight[3], Vector2(flight[1] + lane * 77, -24 - absf(lane) * 30))
			formation += 1
	elif elapsed >= 188 and not boss_active:
		_spawn_boss()


func _spawn_enemy(kind := -1, entry := Vector2.ZERO) -> void:
	if kind == -1 and defeated >= 15:
		_spawn_boss()
		return
	var enemy := ENEMY_SCENE.instantiate() as EnemyFighter
	var roll := randi_range(0, 9) if kind == -1 else kind
	if roll < 5:
		enemy.hull = 1
		enemy.flight_speed = 105.0
		enemy.fire_interval = 2.8
		enemy.score_value = 150
		enemy.set_airframe(DART)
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
		enemy.set_airframe(SKATE)
		enemy.scale = Vector2(1.2, 1.2)
	enemy.position = Vector2(randf_range(42.0, 598.0), -24.0) if kind == -1 else entry
	enemy.flight_speed = (enemy.flight_speed + minf(elapsed * 0.2, 38.0)) * PilotData.difficulty_factor
	if kind != -1:
		enemy.weave = minf(minf(entry.x - 27, 613 - entry.x), [22, 48, 67, 34][formation % 4])
		enemy.phase = formation * 1.7
	enemy.fire_interval = maxf(1.05, enemy.fire_interval - elapsed * 0.003)
	enemy.destroyed.connect(_on_enemy_destroyed.bind(enemy))
	add_child(enemy)


func _spawn_boss() -> void:
	boss_active = true
	var boss := ENEMY_SCENE.instantiate() as EnemyFighter
	boss.is_boss = true
	boss_target = boss
	SoundEffects.play_effect("alarm")
	boss.hull = BOSS_HP if ocean.visible else 55
	boss.flight_speed = 48.0
	boss.fire_interval = maxf(0.7, 1.25 / PilotData.difficulty_factor)
	boss.score_value = 12000
	boss.set_airframe(LEVIATHAN)
	boss.position = Vector2(320, -32)
	boss.destroyed.connect(_on_enemy_destroyed.bind(boss))
	add_child(boss)


func _on_enemy_destroyed(value: int, enemy: EnemyFighter) -> void:
	if game_over:
		return
	SoundEffects.play_effect("blast", 0.7 if enemy.is_boss else 0.93 + (defeated % 5) * 0.045)
	IMPACT.spawn(self, enemy.position, true, enemy.is_boss)
	score += value
	defeated += 1
	if defeated % 10 == 0:
		score += 1000
	if not enemy.is_boss and defeated % 3 == 0:
		var drop := PICKUP.new()
		drop.position = Vector2(enemy.position.x, maxf(enemy.position.y, 20))
		drop.ordnance = not player.missiles_active and defeated % 6 == 3
		drop.collected.connect(_collect_drop)
		add_child(drop)
	if enemy.is_boss:
		get_tree().call_group("enemy_shots", "queue_free")
		boss_active = false
		game_over = true
		player.set_physics_process(false)
		player.set_deferred("collision_layer", 0)
		player.invulnerable = INF
		player.sprite.visible = true
		player.sprite.modulate = Color.WHITE
		end_label.text = "SECTOR CLEARED"
		recovering = ocean.visible
		end_label.visible = not recovering
		if recovering:
			$HUD.hide()
			for target in get_tree().get_nodes_in_group("enemies"):
				target.set_physics_process(false)
			for i in 7:
				var at := enemy.position + Vector2(sin(i*4.5)*48, cos(i*2.8)*19)
				get_tree().create_timer(i*0.09).timeout.connect(func(): IMPACT.spawn(self, at, true))
		_record_mission()
	_update_hud()


func _collect_drop(ordnance: bool) -> void:
	if game_over:
		return
	if ordnance:
		player.missiles_active = true
	else:
		score += 500
	SoundEffects.play_effect("pickup")
	_update_hud()


func _on_lives_changed(_value: int) -> void:
	if not player.shield:
		instruments.alert = 0.32
	PilotData.lives = player.lives
	_update_hud()


func _on_bombs_changed(_value: int) -> void:
	_update_hud()


func _on_player_destroyed() -> void:
	game_over = true
	missile_icon.hide()
	IMPACT.spawn(self, player.position, true)
	get_tree().call_group("enemy_shots", "queue_free")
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
	missile_icon.visible = player.missiles_active and not game_over
	score_label.text = "$%08d" % (PilotData.credits if mission_recorded else PilotData.credits + score)
	lives_label.text = "HULL  %d/3     SHD" % player.lives
	weapon_label.text = "SPACE: RETURN TO HANGAR" if game_over else "BOMBS  x %d" % PilotData.bombs
	instruments.health = player.lives
	instruments.shield = player.shield > 0


func _recover(delta: float) -> void:
	recovery_time += delta
	if recovery_time < 1.65:
		player.position.y -= 400 * delta * recovery_time
		return
	if landing_view == null:
		SoundEffects.set_track("landing")
		landing_view = SubViewportContainer.new()
		landing_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		landing_view.scale = Vector2(2, 2)
		landing_view.z_index = 30
		var frame := SubViewport.new()
		frame.size = Vector2i(320, 180)
		landing_view.add_child(frame)
		add_child(landing_view)
		frame.add_child(BAY.new())
	if recovery_time > 7.55 or (recovery_time > 2 and Input.is_action_just_pressed("fire")):
		get_tree().change_scene_to_file("res://scenes/launcher.tscn")
