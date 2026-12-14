extends Control

var progress := 0.0
var boss_fraction := -1.0
var health := 3
var shield := false
var charging := 0.0
var alert := 0.0


func _process(delta: float) -> void:
	alert = maxf(0, alert - delta)
	queue_redraw()


func _draw() -> void:
	for side in 2:
		var x := 2 if side == 0 else 630
		var fraction := health / 3.0 if side == 0 else progress
		var light := Color("ffae43") if side == 0 else Color("70c7c1")
		if side == 0 and health == 1:
			light = Color("ff4935")
		draw_rect(Rect2(x,25,8,332),Color("100f16"))
		for i in 66:
			var y := 352 - i*5
			var tint := light if i < fraction * 66 else Color("3f3835")
			draw_rect(Rect2(x+1,y,6,3), tint.darkened(0.32))
			draw_rect(Rect2(x+1,y,5,1), tint)
	for i in 10:
		var active := shield or i < charging * 10
		draw_rect(Rect2(100+i*5,9,4,6),Color("67e6ec") if active else Color("344859"))
	if boss_fraction >= 0:
		draw_rect(Rect2(234,23,172,7),Color("20191d"))
		for i in 42:
			draw_rect(Rect2(237+i*4,25,3,3),Color("ff6135") if i < boss_fraction*42 else Color("563534"))
	if alert > 0:
		for x in [12, 622]:
			draw_rect(Rect2(x,22,6,338),Color(1,0.17,0.04,alert*1.7))
