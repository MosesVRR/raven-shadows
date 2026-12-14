extends Control

# Each row is five bits wide. Draw at a two-pixel pitch like the scenery.
const GLYPHS := {
	"$": [4, 15, 20, 14, 5, 30, 4],
	"0": [14, 17, 19, 21, 25, 17, 14],
	"1": [4, 12, 4, 4, 4, 4, 14],
	"2": [14, 17, 1, 6, 8, 16, 31],
	"3": [30, 1, 1, 14, 1, 1, 30],
	"4": [2, 6, 10, 18, 31, 2, 2],
	"5": [31, 16, 30, 1, 1, 17, 14],
	"6": [6, 8, 16, 30, 17, 17, 14],
	"7": [31, 1, 2, 4, 8, 8, 8],
	"8": [14, 17, 17, 14, 17, 17, 14],
	"9": [14, 17, 17, 15, 1, 2, 12]
}

var text := "":
	set(value):
		text = value
		queue_redraw()


func _draw() -> void:
	var start := roundf((size.x - text.length() * 13) * 0.5)
	for shadow in [true, false]:
		for i in text.length():
			var glyph: Array = GLYPHS[text[i]]
			for y in 7:
				var color := Color("ffb444").lerp(Color("ed5013"), y / 6.0)
				for x in 5:
					if glyph[y] & (16 >> x):
						var pos := Vector2(start + i * 13 + x * 2, 2 + y * 2)
						if shadow:
							draw_rect(Rect2(pos + Vector2(0, 1), Vector2(4, 4)), Color("240f0d"))
						else:
							draw_rect(Rect2(pos, Vector2(3, 2)), color)
