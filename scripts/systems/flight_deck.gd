extends Control

signal selected(destination: String)

# Coordinates match the 640 x 360 cropped hangar artwork.
const STATIONS := [
	["SUPPLY ROOM", "supply", Rect2(0, 136, 149, 144), Vector2(77, 211)],
	["FLY MISSION", "flight_computer", Rect2(149, 112, 391, 166), Vector2(354, 163)],
	["PILOT LOG", "pilot_log", Rect2(540, 99, 100, 170), Vector2(584, 174)],
	["SAVE PILOT", "save", Rect2(502, 320, 138, 40), Vector2(582, 340)],
	["RETURN TO TITLE", "title", Rect2(0, 320, 138, 40), Vector2(63, 340)]
]
var active := -1
var aim := Vector2.ZERO
var caption := Label.new()
var previous_mode := Input.MOUSE_MODE_VISIBLE

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	previous_mode = Input.mouse_mode
	mouse_entered.connect(func(): Input.mouse_mode = Input.MOUSE_MODE_HIDDEN)
	mouse_exited.connect(_restore_cursor)
	tree_exiting.connect(_restore_cursor)
	_label(caption, 0, 319, 640, 19)
	_hint("ESC   EXIT", 8)
	_hint("F2   SAVE", 510)
	_point(get_local_mouse_position())


func _restore_cursor() -> void:
	Input.mouse_mode = previous_mode


func _label(label: Label, x: int, y: int, width: int, font_size: int) -> void:
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector2(x, y)
	label.size = Vector2(width, 40)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("ff7826"))
	label.add_theme_color_override("font_outline_color", Color("1a0c08"))
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	add_child(label)


func _hint(text: String, x: int) -> void:
	var label := Label.new()
	label.text = text
	_label(label, x, 320, 122, 10)
	label.modulate = Color("d6c9b9")


func _point(at: Vector2) -> void:
	aim = at.round()
	active = -1
	for i in STATIONS.size():
		if STATIONS[i][2].has_point(at):
			active = i
			break
	caption.text = STATIONS[active][0] if active >= 0 else ""
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_point(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_point(event.position)
		accept_event()
		_activate()


func _unhandled_input(event: InputEvent) -> void:
	if is_queued_for_deletion():
		return
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_activate()
		return
	var forward := event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_focus_next")
	var back := event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_focus_prev")
	if forward or back:
		var index := 1 if active < 0 else wrapi(active + (1 if forward else -1), 0, STATIONS.size())
		_point(STATIONS[index][3])
		get_viewport().set_input_as_handled()


func _activate() -> void:
	if active >= 0:
		selected.emit(STATIONS[active][1])


func _draw() -> void:
	for y in range(318, 360, 2):
		draw_rect(Rect2(0, y, 640, 2), Color(0.02, 0.01, 0.02, (y - 318) / 60.0))
	var ink := Color("ffbd42") if active >= 0 else Color("d3ac71")
	for direction in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		draw_line(aim + direction * 2, aim + direction * 12, Color.BLACK, 4)
		draw_line(aim + direction * 3, aim + direction * 11, ink, 2)
	draw_rect(Rect2(aim - Vector2.ONE, Vector2(2, 2)), Color.WHITE)
