extends EnemyFighter

enum Type { RELAY, DEPOT, BATTERY }
var kind := Type.RELAY
var wreck := false
var bearing := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	add_to_group("enemies")
	add_to_group("stations")
	hull = [6, 8, 5][kind]
	score_value = [850, 1250, 700][kind]
	var hitbox := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(58, 44) if kind == Type.DEPOT else Vector2(44, 40)
	hitbox.shape = shape
	add_child(hitbox)
	z_index = 1
	fire_clock = 2.7


func _physics_process(delta: float) -> void:
	age += delta
	position.y += 38.0 * delta
	if position.y > 420:
		queue_free()
	if wreck:
		return
	if kind == Type.BATTERY:
		var pilot := get_tree().get_first_node_in_group("player") as Node2D
		if pilot != null:
			bearing = position.angle_to_point(pilot.position)
		fire_clock -= delta
		if fire_clock <= 0:
			fire_at_player()
			fire_clock = 2.35
	else:
		bearing = age * 2.5
	queue_redraw()


func take_damage(amount: int) -> void:
	if wreck:
		return
	hull -= amount
	if hull <= 0:
		wreck = true
		remove_from_group("enemies")
		set_deferred("collision_layer", 0)
		destroyed.emit(score_value)
		queue_redraw()


func _box(x: int, y: int, w: int, h: int, tint: String) -> void:
	draw_rect(Rect2(x, y, w, h), Color(tint))


func _draw() -> void:
	# Two screen pixels per texel, matching the chart below the platform.
	draw_set_transform(Vector2.ZERO, 0, Vector2(2, 2))
	var w := 17 if kind == Type.DEPOT else 13
	_box(-w+2, -9, w*2, 24, "10232eb0")
	_box(-w, -11, w*2, 23, "30282a")
	_box(-w+1, -10, w*2-2, 19, "786f65")
	for x in range(-w+2,w-1,4):
		_box(x,-10,1,19,"574f49")
		_box(x,10,2,1,"cd8e39")
	for y in [-11, 8]:
		_box(-w+1,y,w*2-2,1,"b59d81")
	if wreck:
		for i in 13:
			draw_circle(Vector2(sin(i*3.8)*8, cos(i*1.2)*6), 4, Color("312829"))
		for i in 8:
			_box(int(sin(i*2.1)*9),int(cos(i*3.8)*6),2,1,"a54a1e")
		return
	if kind == Type.DEPOT:
		for x in [-10,0,10]:
			_box(x-4,-8,9,16,"29242b")
			for j in 7:
				_box(x-3+j,-7,1,14,["514743","877a71","b5a796","c2b7a6","a79d92","796860","463b3a"][j])
			for y in [-5,3]:
				_box(x-3,y,7,2,"863b28")
				_box(x-1,y,2,1,"d47d4a")
		return
	for radius in [10, 8, 6]:
		draw_circle(Vector2.ZERO, radius, Color({10:"302c2e",8:"aaa197",6:"554e4d"}[radius]))
	draw_set_transform(Vector2.ZERO, bearing, Vector2(2, 2))
	if kind == Type.BATTERY:
		for y in [-4, 2]:
			_box(2,y,12,3,"211f25")
			_box(2,y,11,1,"c0af96")
		_box(-5,-5,10,11,"423937")
		_box(-5,-5,9,8,"978677")
		_box(-4,-4,2,6,"cdbfa6")
	else:
		_box(-3,-10,5,20,"292632")
		_box(-3,-10,3,20,"d7d3c4")
		_box(-2,-8,1,16,"898484")
		_box(1,-1,5,2,"b8a797")
		_box(5,-1,2,2,"ff5e30")
