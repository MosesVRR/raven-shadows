extends SceneTree

# Run with --headless --fixed-fps 60 --script tests/bravo_wave.gd
func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	seed(804)
	var game = load("res://scenes/main.tscn").instantiate()
	var projectile = load("res://scripts/projectiles/player_bullet.gd")
	root.add_child(game)
	current_scene = game
	Input.action_press("fire")
	var saw_boss := false
	var saw_pair := false
	var frames := 0
	while not game.game_over and frames < 15000:
		await physics_frame
		frames += 1
		if game.game_over:
			break
		saw_boss = saw_boss or game.boss_active
		var target_x := 320.0
		var closest := -100.0
		var missiles := 0
		for item in game.get_children():
			if item.is_in_group("enemies") and item.position.y < 260 and item.position.y > closest:
				closest = item.position.y
				target_x = item.position.x
			elif item.get_script() == game.PICKUP and item.ordnance:
				closest = INF
				target_x = item.position.x
			elif item.get_script() == projectile and item.missile:
				missiles += 1
		saw_pair = saw_pair or missiles >= 2
		var dx: float = target_x - game.player.position.x
		Input.action_release("move_left")
		Input.action_release("move_right")
		if absf(dx) > 3:
			Input.action_press("move_left" if dx < 0 else "move_right")
	for action in ["fire", "move_left", "move_right"]:
		Input.action_release(action)
	print("Frames ", frames, " flights ", game.formation, " kills ", game.defeated, " missiles ", saw_pair, " boss ", saw_boss, " result ", game.end_label.text)
	var passed: bool = saw_pair and saw_boss and game.recovering and game.end_label.text == "SECTOR CLEARED"
	if passed:
		await create_timer(6.0).timeout
		passed = game.landing_view.get_child(0).get_child(0).touched
		await create_timer(2.0).timeout
		passed = passed and current_scene != game and current_scene.current_screen == "hangar"
		print("Touchdown and hangar return ", passed)
	root.get_node("SoundEffects").stop_all()
	# The audio mixer runs on wall time even during accelerated physics tests.
	var drained_at := Time.get_ticks_msec() + 350
	while Time.get_ticks_msec() < drained_at:
		await process_frame
	quit(0 if passed else 1)
