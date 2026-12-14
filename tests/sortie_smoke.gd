extends SceneTree

# Run with godot --headless --script tests/sortie_smoke.gd
func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var launcher = load("res://scenes/launcher.tscn").instantiate()
	root.add_child(launcher)
	for screen in ["title", "pilot_setup"]:
		launcher._show_screen(screen)
		await process_frame
	for station in [[Vector2(75, 205), "SUPPLY ROOM", "supply"], [Vector2(585, 150), "PILOT LOG", "pilot_log"], [Vector2(350, 160), "FLY MISSION", "flight_computer"]]:
		launcher._show_screen("hangar")
		await process_frame
		var motion := InputEventMouseMotion.new()
		motion.position = station[0]
		root.push_input(motion, true)
		var deck = launcher.get_node("ScreenLayer/FlightDeck")
		if deck.caption.text != station[1]:
			push_error("Incorrect deck caption for " + station[1])
			quit(1)
			return
		var click := InputEventMouseButton.new()
		click.position = motion.position
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		root.push_input(click, true)
		click.pressed = false
		root.push_input(click, true)
		await process_frame
		if launcher.current_screen != station[2]:
			push_error("Incorrect deck destination for " + station[1])
			quit(1)
			return
	launcher._show_screen("briefing")
	await process_frame
	launcher.queue_free()
	await process_frame

	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	main.set_process(false)
	main._spawn_enemy()
	var shooter = get_first_node_in_group("enemies")
	shooter.set_physics_process(false)
	shooter.position = main.player.position - Vector2(0, 150)
	shooter.fire_at_player()
	var shot = get_first_node_in_group("enemy_shots")
	if shot == null or shot.z_index <= main.player.z_index:
		push_error("Missing or obscured enemy shot")
		quit(1)
		return
	var lives: int = main.player.lives
	await create_timer(1.1, true, true).timeout
	if main.player.lives != lives or main.player.shield != 0 or is_instance_valid(shot):
		push_error("Shot should deplete the shield and disappear")
		quit(1)
		return
	shooter.queue_free()
	await process_frame
	var pilot = root.get_node("PilotData")
	var initial_bombs: int = pilot.bombs
	var expected: int = main.score + 1000 + 4 * 500
	# Finish the last two together to cross the boss threshold in one frame.
	for wave in range(15):
		main._spawn_enemy()
		if wave == 14:
			main._spawn_enemy()
		for enemy in get_nodes_in_group("enemies"):
			expected += enemy.score_value
			enemy.position = main.player.position
			enemy.take_damage(99)
			enemy.take_damage(99)
		await process_frame
		await process_frame

	if main.defeated != 16 or pilot.bombs != initial_bombs or main.score != expected or not main.player.missiles_active:
		push_error("Incorrect kill count, cash or missile drops")
		quit(1)
		return
	main._spawn_enemy()
	var boss = get_first_node_in_group("enemies")
	if not is_instance_valid(boss) or not boss.is_boss:
		push_error("Boss failed to spawn after crossing 15 kills")
		quit(1)
		return
	boss.position.y = 80
	boss.take_damage(999)
	if not main.game_over or not main.mission_recorded:
		push_error("Mission did not finish after boss defeat")
		quit(1)
		return
	root.get_node("SoundEffects").stop_all()
	await create_timer(0.4).timeout
	print("PASS deck hover and clicks, enemy hit, drops, boss, mission")
	quit()
