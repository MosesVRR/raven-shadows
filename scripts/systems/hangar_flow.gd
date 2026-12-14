extends Control

const FLIGHT_DECK = preload("res://scripts/systems/flight_deck.gd")
const MISSION_SCENE := "res://scenes/main.tscn"
const TITLE_BACKGROUND: Texture2D = preload("res://assets/menus/title_background.png")
const HANGAR_BACKGROUND: Texture2D = preload("res://assets/menus/hangar_background.png")
const PILOT_BACKGROUND: Texture2D = preload("res://assets/menus/pilot_dossier_background.png")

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
			"flight_computer", "supply", "pilot_log": _show_screen("hangar")
			"options", "help", "credits": _show_screen("title")
			"briefing": _show_screen("flight_computer")
			"pilot_setup": _show_screen("cutscene")
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F1 and current_screen == "title":
		_show_screen("help")
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F2 and current_screen == "hangar":
		_deck_action("save")
		get_viewport().set_input_as_handled()


func _show_screen(screen_name: String) -> void:
	$Background.texture = TITLE_BACKGROUND if screen_name == "title" else PILOT_BACKGROUND if screen_name == "pilot_setup" else HANGAR_BACKGROUND
	if screen_name == "pilot_log":
		return_screen = current_screen
	current_screen = screen_name
	SoundEffects.set_track("combat" if screen_name == "briefing" else "hangar" if screen_name in ["hangar", "supply", "flight_computer", "pilot_log"] else "menu")
	for child in screen_layer.get_children():
		child.queue_free()
	if screen_name == "hangar":
		var deck := FLIGHT_DECK.new()
		deck.name = "FlightDeck"
		deck.selected.connect(_deck_action)
		screen_layer.add_child(deck)
		return
	var view_size := get_viewport_rect().size
	var panel := PanelContainer.new()
	var is_title := screen_name == "title"
	var panel_width := view_size.x * (0.36 if is_title else 0.78)
	panel.size = Vector2(panel_width, view_size.y * 0.82)
	panel.position = Vector2(view_size.x * (0.32 if is_title else 0.11), view_size.y * 0.09)
	panel.add_theme_stylebox_override("panel", _panel_style(screen_name))
	screen_layer.add_child(panel)
	var margin := MarginContainer.new()
	var inset := 18 if screen_name in ["flight_computer", "briefing", "supply", "pilot_log", "options"] else 10
	margin.add_theme_constant_override("margin_left", inset)
	margin.add_theme_constant_override("margin_right", inset)
	margin.add_theme_constant_override("margin_top", inset)
	margin.add_theme_constant_override("margin_bottom", inset)
	panel.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	margin.add_child(stack)
	_add_title(stack, _screen_title(screen_name))
	if not is_title:
		_add_rule(stack)
	_add_screen_content(stack, screen_name)
	var footer := Label.new()
	footer.text = "F1 = HELP    ESC = QUIT" if is_title else "ARROWS SELECT   ENTER CONFIRM   ESC BACK"
	footer.add_theme_font_size_override("font_size", 8)
	footer.add_theme_color_override("font_color", Color(0.34, 0.38, 0.53) if is_title else Color(0.71, 0.48, 0.25))
	footer.position = Vector2(view_size.x - 119 if is_title else 18, view_size.y - 13)
	screen_layer.add_child(footer)
	var first_button: Button
	var desired_focus := focus_target
	if desired_focus.is_empty() and screen_name == "pilot_setup":
		desired_focus = PilotData.difficulty
	focus_target = ""
	for item in stack.get_children():
		if item is Button and not item.disabled:
			var button_item := item as Button
			if first_button == null:
				first_button = button_item
			if str(button_item.get_meta("base_text", "")) == desired_focus:
				button_item.grab_focus()
				return
	if first_button != null:
		first_button.grab_focus()


func _deck_action(destination: String) -> void:
	SoundEffects.play_ui()
	if destination == "save":
		var result := PilotData.save_pilot()
		screen_layer.get_node("FlightDeck").caption.text = "PILOT SAVED" if result == OK else "SAVE FAILED"
	else:
		_show_screen(destination)


func _add_screen_content(stack: VBoxContainer, screen_name: String) -> void:
	match screen_name:
		"title":
			_add_copy(stack, "PRIVATE AIR COMBAT DIVISION\nMERCENARY AIR WING // 2047")
			_add_button(stack, "NEW MISSION", func():
				cutscene_page = 0
				_show_screen("cutscene")
			)
			_add_button(stack, "LOAD MISSION", func(): _show_screen("hangar"))
			_add_button(stack, "GAME OPTIONS", func(): _show_screen("options"))
			_add_button(stack, "HELP", func(): _show_screen("help"))
			_add_button(stack, "CREDITS", func(): _show_screen("credits"))
			_add_button(stack, "QUIT", func(): get_tree().quit())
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
			_add_button(stack, "SKIP TRANSMISSION", func(): _show_screen("pilot_setup"))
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
		"help":
			_add_copy(stack, "FLIGHT CONTROLS\nMOVE: ARROWS OR WASD\nFIRE CANNONS: SPACE\nDROP SPECIAL WEAPON: X\n\nDestroy hostile waves, collect credits, and return to the flight deck to rearm.")
			_add_button(stack, "RETURN TO TITLE", func(): _show_screen("title"))
		"credits":
			_add_copy(stack, "RAVEN SHADOWS\nA RETRO ARCADE FLIGHT PROJECT\n\nDESIGNED AND BUILT FOR THE PILOT\n\nINSPIRED BY CLASSIC 1990s DOS SHOOTERS")
			_add_button(stack, "RETURN TO TITLE", func(): _show_screen("title"))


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
		"help": return "FLIGHT MANUAL"
		"credits": return "CREDITS"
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
	label.add_theme_font_size_override("font_size", 24 if current_screen == "title" else 18)
	label.add_theme_color_override("font_color", Color(0.94, 0.34, 0.12) if current_screen == "title" else Color(1.0, 0.62, 0.20))
	if current_screen == "title":
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(label)


func _add_copy(stack: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(0.77, 0.82, 0.77))
	if current_screen == "title":
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER if current_screen == "title" else HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(0, 27 if current_screen == "title" else 25)
	button.focus_mode = Control.FOCUS_ALL
	button.set_meta("base_text", title)
	button.focus_entered.connect(func(): _set_focus_marker(button, true))
	button.focus_exited.connect(func(): _set_focus_marker(button, false))
	button.add_theme_font_size_override("font_size", 15 if current_screen == "title" else 11)
	var normal := StyleBoxFlat.new()
	var classic_menu := current_screen == "title"
	normal.bg_color = Color(0, 0, 0, 0) if classic_menu else Color(0.025, 0.035, 0.045, 0.90)
	normal.border_color = Color(0, 0, 0, 0) if classic_menu else Color(0.37, 0.39, 0.41)
	normal.set_border_width_all(0 if classic_menu else 1)
	normal.set_corner_radius_all(0 if classic_menu else 4)
	normal.content_margin_left = 8 if not classic_menu else 2
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.31, 0.12, 0.045, 0.64) if classic_menu else Color(0.28, 0.16, 0.065, 0.96)
	hover.border_color = Color(0, 0, 0, 0) if classic_menu else Color(0.92, 0.51, 0.20)
	hover.set_border_width_all(0 if classic_menu else 1)
	hover.set_corner_radius_all(0 if classic_menu else 4)
	hover.content_margin_left = 8 if not classic_menu else 2
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_color_override("font_color", Color(0.88, 0.32, 0.12) if classic_menu else Color(0.87, 0.84, 0.73))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.69, 0.26))
	button.add_theme_color_override("font_shadow_color", Color(0.015, 0.01, 0.012, 0.95))
	button.add_theme_constant_override("shadow_offset_x", 1)
	button.add_theme_constant_override("shadow_offset_y", 1)
	return button


func _set_focus_marker(button: Button, focused: bool) -> void:
	var title := str(button.get_meta("base_text", button.text))
	if current_screen == "title" and focused:
		button.text = "» " + title + " «"
	else:
		button.text = title


func _panel_style(screen_name: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	if screen_name == "title":
		style.bg_color = Color(0, 0, 0, 0)
		style.set_border_width_all(0)
	elif screen_name == "pilot_setup":
		style.bg_color = Color(0.07, 0.06, 0.055, 0.76)
		style.border_color = Color(0.66, 0.55, 0.41, 0.92)
		style.set_border_width_all(2)
		style.set_corner_radius_all(7)
	else:
		style.bg_color = Color(0.018, 0.022, 0.028, 0.94)
		style.border_color = Color(0.53, 0.55, 0.57, 0.95)
		style.set_border_width_all(3)
		style.set_corner_radius_all(12)
		style.shadow_color = Color(0, 0, 0, 0.8)
		style.shadow_size = 7
	return style
