extends Control

const MISSION_SCENE := "res://scenes/main.tscn"

var current_screen: String = "title"
var return_screen: String = "title"
var screen_layer: Control
var cutscene_page: int = 0
var focus_target: String = ""

func _ready() -> void:
	screen_layer = $ScreenLayer
	PilotData.load_pilot()
	current_screen = "hangar" if PilotData.return_to_hangar else "title"
	PilotData.return_to_hangar = false
	_show_screen(current_screen)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		match current_screen:
			"title": get_tree().quit()
			"hangar": _show_screen("title")
			"flight_computer", "supply", "pilot_log", "options": _show_screen("hangar" if current_screen != "options" else "title")
			"briefing": _show_screen("flight_computer")
			"pilot_setup": _show_screen("cutscene")
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F2 and current_screen == "hangar":
		PilotData.save_pilot()
		SoundEffects.play_ui()
		get_viewport().set_input_as_handled()


func _show_screen(screen_name: String) -> void:
	if screen_name == "pilot_log":
		return_screen = current_screen
	current_screen = screen_name
	SoundEffects.set_track("combat" if screen_name == "briefing" else "hangar" if screen_name in ["hangar", "supply", "flight_computer", "pilot_log"] else "menu")
	for child in screen_layer.get_children():
		child.queue_free()
	var view_size := get_viewport_rect().size
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 48)
	panel.size = Vector2(minf(270.0, view_size.x * 0.48), view_size.y - 70.0)
	panel.add_theme_stylebox_override("panel", _panel_style())
	screen_layer.add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	margin.add_child(stack)
	_add_title(stack, _screen_title(screen_name))
	_add_rule(stack)
	_add_screen_content(stack, screen_name)
	var footer := Label.new()
	footer.text = "ARROWS SELECT   ENTER CONFIRM   ESC BACK"
	footer.add_theme_font_size_override("font_size", 7)
	footer.add_theme_color_override("font_color", Color(0.58, 0.64, 0.58))
	footer.position = Vector2(20, view_size.y - 12)
	screen_layer.add_child(footer)
	var first_button: Button
	var desired_focus := focus_target
	if desired_focus.is_empty() and screen_name == "pilot_setup":
		desired_focus = PilotData.difficulty
	focus_target = ""
	for item in stack.get_children():
		if item is Button and not item.disabled:
			if first_button == null:
				first_button = item
			if item.text == desired_focus:
				item.grab_focus()
				return
	if first_button != null:
		first_button.grab_focus()


func _add_screen_content(stack: VBoxContainer, screen_name: String) -> void:
	match screen_name:
		"title":
			_add_copy(stack, "PRIVATE AIR COMBAT DIVISION\nMERCENARY AIR WING // 2047")
			_add_button(stack, "NEW SORTIE", func():
				cutscene_page = 0
				_show_screen("cutscene")
			)
			_add_button(stack, "PILOT RECORD", func(): _show_screen("pilot_log"))
			_add_button(stack, "FLIGHT OPTIONS", func(): _show_screen("options"))
			_add_button(stack, "QUIT", func(): get_tree().quit())
		"hangar":
			_add_copy(stack, "FLIGHT DECK / COASTAL COMMAND\nCALLSIGN: RAVEN 01\nCREDITS: $%08d" % PilotData.credits)
			_add_button(stack, "FLY MISSION", func(): _show_screen("flight_computer"))
			_add_button(stack, "SUPPLY DEPOT", func(): _show_screen("supply"))
			_add_button(stack, "SAVE PILOT  [F2]", func(): PilotData.save_pilot())
			_add_button(stack, "PILOT LOG", func(): _show_screen("pilot_log"))
			_add_button(stack, "RETURN TO TITLE", func(): _show_screen("title"))
		"flight_computer":
			_add_copy(stack, "SELECT OPERATION\n\nBRAVO SECTOR / COASTAL DEFENSE\nTANGO SECTOR / ENEMY INDUSTRY\nOUTER REGIONS / DEEP SPACE")
			_add_button(stack, "BRAVO SECTOR", func(): _select_sector("BRAVO"))
			_add_button(stack, "TANGO SECTOR", func(): _select_sector("TANGO"))
			_add_button(stack, "OUTER REGIONS", func(): _select_sector("OUTER"))
		"briefing":
			_add_copy(stack, _sector_briefing())
			_add_button(stack, "LAUNCH SORTIE", func():
				PilotData.lives = 3
				PilotData.return_to_hangar = true
				get_tree().change_scene_to_file(MISSION_SCENE)
			)
		"cutscene":
			var cards := [
				"YEAR 2047. Corporate states now command the outer systems. Their private fleets enforce control of the mineral trade lanes.",
				"A hostile carrier group has entered the Bravo coastal corridor. Local defense forces are cut off and outnumbered.",
				"Your interceptor is armed and standing by. Callsign RAVEN 01. Report to the flight deck for mission orders."
			]
			_add_copy(stack, "INCOMING TRANSMISSION  /  %02d" % (cutscene_page + 1))
			_add_copy(stack, cards[cutscene_page])
			_add_button(stack, "CONTINUE", func():
				if cutscene_page < 2:
					cutscene_page += 1
					_show_screen("cutscene")
				else:
					_show_screen("pilot_setup")
			)
			_add_button(stack, "SKIP TRANSMISSION", func(): _show_screen("hangar"))
		"pilot_setup":
			_add_copy(stack, "ENTER CALLSIGN\nRAVEN 01\n\nSELECT FLIGHT RATING\nCURRENT: %s" % PilotData.difficulty)
			_add_button(stack, "TRAINING", func(): _set_difficulty("TRAINING", 0.78))
			_add_button(stack, "ROOKIE", func(): _set_difficulty("ROOKIE", 0.90))
			_add_button(stack, "VETERAN", func(): _set_difficulty("VETERAN", 1.0))
			_add_button(stack, "ELITE", func(): _set_difficulty("ELITE", 1.18))
			_add_button(stack, "ENTER FLIGHT DECK", func(): _show_screen("hangar"))
		"supply":
			_add_copy(stack, "SUPPLY DEPOT / CREDITS: $%08d\nCURRENT WEAPON: %s" % [PilotData.credits, _weapon_name()])
			_add_purchase(stack, "HEAVY CANNON", "Higher damage per shot", 3500, "weapon")
			_add_purchase(stack, "PLASMA ARRAY", "Maximum cannon output", 6000, "weapon")
			_add_purchase(stack, "BOMB LOAD", "Add three screen-clearing bombs", 2200, "bombs")
			_add_button(stack, "RETURN TO HANGAR", func(): _show_screen("hangar"))
		"pilot_log":
			_add_copy(stack, "PILOT RECORD\nCALLSIGN: RAVEN 01\nAIRCRAFT: INTERCEPTOR CLASS\nWEAPON: %s\nCREDITS: $%08d\nLAST SORTIE: $%08d" % [_weapon_name(), PilotData.credits, PilotData.last_mission_score])
			_add_button(stack, "RETURN", func(): _show_screen(return_screen))
		"options":
			_add_copy(stack, "FLIGHT CONTROLS\nMOVE: ARROWS OR WASD\nFIRE: SPACE\nSPECIAL WEAPON: X\n\nDISPLAY: ADAPTIVE DESKTOP")
			_add_button(stack, "RETURN", func(): _show_screen("title"))


func _add_purchase(stack: VBoxContainer, title: String, detail: String, price: int, kind: String) -> void:
	var button := _make_button("%s   $%d" % [title, price])
	button.tooltip_text = detail
	button.disabled = not PilotData.can_buy(price) or (kind == "weapon" and PilotData.weapon_tier >= (1 if title == "HEAVY CANNON" else 2))
	button.pressed.connect(func():
		SoundEffects.play_ui()
		if not PilotData.buy(price):
			return
		match kind:
			"weapon": PilotData.weapon_tier = 1 if title == "HEAVY CANNON" else 2
			"bombs": PilotData.bombs += 3
		_show_screen("supply")
	)
	stack.add_child(button)


func _screen_title(screen_name: String) -> String:
	match screen_name:
		"title": return "RAVEN SHADOWS"
		"hangar": return "FLIGHT DECK"
		"flight_computer": return "FLIGHT COMPUTER"
		"briefing": return "MISSION BRIEFING"
		"cutscene": return "INCOMING TRANSMISSION"
		"pilot_setup": return "PILOT SETUP"
		"supply": return "SUPPLY DEPOT"
		"pilot_log": return "PILOT RECORD"
		"options": return "GAME OPTIONS"
	return "RAVEN SHADOWS"


func _weapon_name() -> String:
	return ["TWIN CANNON", "HEAVY CANNON", "PLASMA ARRAY"][clampi(PilotData.weapon_tier, 0, 2)]


func _set_difficulty(rating: String, factor: float) -> void:
	PilotData.difficulty = rating
	PilotData.difficulty_factor = factor
	focus_target = "ENTER FLIGHT DECK"
	_show_screen("pilot_setup")


func _select_sector(sector: String) -> void:
	PilotData.sector = sector
	_show_screen("briefing")


func _sector_briefing() -> String:
	match PilotData.sector:
		"TANGO": return "TANGO SECTOR\nOPERATION: IRON CIRCUIT\n\nBreak the hostile industrial convoy crossing the river valley. Watch for heavier attack craft."
		"OUTER": return "OUTER REGIONS\nOPERATION: FAR REACH\n\nDestroy the frontier relay escort before it leaves the outer-system patrol grid."
	return "BRAVO SECTOR\nOPERATION: BREAKWATER\n\nIntercept hostile aircraft and clear the coastal supply route. Return to base to rearm."


func _add_title(stack: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1.0, 0.68, 0.28))
	stack.add_child(label)


func _add_copy(stack: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(0.77, 0.82, 0.77))
	stack.add_child(label)


func _add_rule(stack: VBoxContainer) -> void:
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0, 1)
	rule.color = Color(0.63, 0.39, 0.16)
	stack.add_child(rule)


func _add_button(stack: VBoxContainer, title: String, action: Callable) -> void:
	var button := _make_button(title)
	button.pressed.connect(func():
		SoundEffects.play_ui()
		action.call()
	)
	stack.add_child(button)


func _make_button(title: String) -> Button:
	var button := Button.new()
	button.text = title
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 25)
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 11)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.055, 0.075, 0.08, 0.92)
	normal.border_color = Color(0.30, 0.31, 0.29)
	normal.set_border_width_all(1)
	normal.content_margin_left = 8
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.28, 0.17, 0.075, 0.98)
	hover.border_color = Color(1.0, 0.63, 0.25)
	hover.set_border_width_all(1)
	hover.content_margin_left = 8
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.87, 0.84, 0.73))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.78, 0.46))
	return button


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.055, 0.90)
	style.border_color = Color(0.40, 0.32, 0.22, 0.9)
	style.set_border_width_all(1)
	return style
