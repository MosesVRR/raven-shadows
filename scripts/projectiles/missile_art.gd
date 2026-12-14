extends RefCounted

# Shared by the pickup, the HUD and each airborne missile.
static func draw_round(canvas: CanvasItem, at: Vector2) -> void:
	canvas.draw_rect(Rect2(at + Vector2(-3, -8), Vector2(6, 16)), Color("171724"))
	canvas.draw_rect(Rect2(at + Vector2(-2, -9), Vector2(4, 4)), Color("ae3641"))
	canvas.draw_rect(Rect2(at + Vector2(-1, -9), Vector2(2, 2)), Color("ffb19c"))
	canvas.draw_rect(Rect2(at + Vector2(-2, -4), Vector2(4, 10)), Color("777684"))
	canvas.draw_rect(Rect2(at + Vector2(-2, -4), Vector2(2, 9)), Color("ece1c6"))
	canvas.draw_rect(Rect2(at + Vector2(-4, 5), Vector2(8, 3)), Color("423c43"))
	canvas.draw_rect(Rect2(at + Vector2(-2, 6), Vector2(4, 2)), Color("ff9f35"))


static func draw_pair(canvas: CanvasItem) -> void:
	draw_round(canvas, Vector2(-6, 0))
	draw_round(canvas, Vector2(6, 0))
