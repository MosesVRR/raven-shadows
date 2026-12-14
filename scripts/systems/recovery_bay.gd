extends Node2D

# The entire sequence is rasterized in a 320 x 180 viewport.
var clock := 0.0
var touched := false
var grain: ImageTexture


func _ready() -> void:
	var noise := RandomNumberGenerator.new()
	noise.seed = 701
	var image := Image.create(320, 180, false, Image.FORMAT_RGBA8)
	for y in 180:
		for x in 320:
			image.set_pixel(x,y,Color(0.08,0.04,0.06,noise.randf()*0.22))
	grain = ImageTexture.create_from_image(image)


func _process(delta: float) -> void:
	clock += delta
	if clock >= 3.9 and not touched:
		touched = true
		SoundEffects.play_effect("touchdown")
	queue_redraw()


func box(x: float, y: float, w: float, h: float, color: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(color))


func poly(points: Array, color: String) -> void:
	var vertices := PackedVector2Array()
	for i in range(0,points.size(),2):
		vertices.append(Vector2(points[i],points[i+1]))
	draw_colored_polygon(vertices, Color(color))


func _draw() -> void:
	box(0,0,320,180,"080b11")
	box(0,25,320,111,"786351")
	for x in range(-6,320,27):
		box(x,25,26,109,"a18b72")
		box(x,27,1,106,"b4a38b")
		for y in [32,78,126]:
			box(x+2,y,2,2,"645646")
			box(x+22,y,2,2,"645646")
	# Painted bay number, broken stencil.
	for offset in [0,31]:
		box(48,46+offset,10,29,"904039")
		box(82,46+offset,10,29,"904039")
	box(48,36,44,8,"904039")
	box(48,108,44,8,"904039")
	box(98,36,46,8,"904039")
	poly([134,46,144,46,116,116,104,116],"904039")
	for x in [12,155,285]:
		box(x,22,19,115,"28252a")
		box(x+3,22,13,115,"4c4a48")
		box(x+3,22,2,115,"80796f")
		for y in [42,98]:
			box(x-1,y,21,8,"37343a")
			box(x,y,19,1,"969088")
			box(x+4,y+3,3,2,"d07b32")
	for i in 6:
		box(207,44+i*5,54,4,"443a36")
		box(207,44+i*5,54,1,"c1ad90")
	for x in [0,138,272]:
		poly([x,25,x+78,25,x+20,134,x-53,134],"231f2847")
	for x in [35,191]:
		draw_arc(Vector2(x+46,14),50,0.18,2.96,36,Color("201e21"),2)
		draw_arc(Vector2(x+48,9),44,0.18,2.96,36,Color("30282b"),1)
	box(0,20,320,9,"191b20")
	for x in range(0,320,40):
		box(x,22,35,3,"514c46")
		box(x+6,28,19,2,"ffcd74")
		box(x+8,28,15,1,"fffbe0")
	box(0,126,320,34,"26242a")
	for x in range(-8,320,10):
		poly([x,132,x+5,126,x+10,126,x+5,132],"d8a344")
	box(0,133,320,10,"67605a")
	box(0,133,320,1,"d1bc94")
	box(0,142,320,2,"a39887")
	for x in range(-7,320,32):
		box(x,147,29,8,"0f121a")
		box(x,155,29,1,"524d48")
		box(x+6,138,6,1,"d9a65c")
	var approach := smoothstep(0,2.5,clock)
	var descent := smoothstep(1.8,3.9,clock)
	var x := roundf(428 - 244*approach - 37*smoothstep(1.6,4.65,clock))
	var y := roundf(69 + 41*descent + 2*sin(clock*3)*(1-descent))
	var gear := smoothstep(1.0,2.1,clock)
	draw_set_transform(Vector2(x,138),0,Vector2(1,0.06))
	draw_circle(Vector2.ZERO, 65 + 30*descent, Color(0,0,0,0.25+0.5*descent))
	draw_set_transform(Vector2(x,y),0,Vector2.ONE)
	_jet(gear, descent)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if touched:
		var t := clock - 3.9
		for i in 12:
			draw_circle(Vector2(x+40+t*(14+4*i),137-t*(i%4)*4), 1+t*4,Color(0.8,0.83,0.8,maxf(0,0.36-t*.4)))
	draw_texture(grain,Vector2.ZERO)
	box(0,0,320,20,"06080b")
	box(0,160,320,20,"06080b")
	draw_rect(Rect2(0,0,320,180),Color(0,0,0,1-smoothstep(0,.35,clock)+smoothstep(5.0,5.8,clock)))


func _jet(gear: float, descent: float) -> void:
	var flame := (1-descent)*(20+sin(clock*42)*4)
	if flame > 0:
		poly([91,-4,95+flame,0,91,5],"87aeffc0")
		poly([91,-2,94+flame*.65,0,91,2],"d9faff")
	for mount in [-51,37]:
		var wheel := Vector2(mount+13*(1-gear),8+15*gear)
		draw_line(Vector2(mount,6),wheel,Color("262935"),4)
		draw_line(Vector2(mount-1,6),wheel-Vector2.RIGHT,Color("bfbcb1"),2)
		draw_line(Vector2(mount+11,6),wheel,Color("6a6c71"),2)
		draw_circle(wheel,5,Color("141620"))
		draw_circle(wheel,2,Color("959796"))
	# Twin fins, far wing and tinted canopy.
	poly([38,-7,60,-30,70,-30,69,-5],"484850")
	poly([45,-6,73,-38,84,-38,80,-6],"282a35")
	poly([49,-7,74,-36,82,-36,78,-7],"a43a2f")
	poly([59,-15,75,-31,78,-31,74,-24,78,-25,69,-17,69,-22],"ede4ce")
	poly([-70,-5,-52,-17,-33,-19,-17,-6],"24212c")
	poly([-64,-6,-51,-15,-35,-17,-24,-6],"38536a")
	poly([-61,-7,-50,-14,-36,-16,-47,-12],"b3e6eb")
	box(-44,-16,2,10,"302d30")
	poly([-110,1,-64,-7,-6,-9,68,-8,94,-5,96,6,75,10,16,13,-39,11,-71,7],"1c1f29")
	poly([-108,1,-61,-6,31,-8,85,-6,86,4,-64,5],"888b90")
	poly([-105,1,-61,-6,33,-8,74,-6,22,-5,-70,1],"d7d5ca")
	poly([-100,2,-51,4,87,2,75,9,-21,11],"484951")
	poly([-68,-5,-60,-6,-53,7,-62,6],"95362e")
	box(-41,-5,17,13,"882c29")
	box(-40,-4,15,1,"e17d55")
	box(-36,-2,6,7,"34343c")
	box(-35,-1,4,5,"b8aaa0")
	poly([-24,-4,20,-7,75,-5,83,5,10,9,-24,6],"272733")
	poly([-19,-3,20,-6,74,-4,80,2,-17,3],"a6a4a1")
	poly([-17,-3,16,-6,65,-5,10,-3,-16,0],"e3ded0")
	for i in 7:
		box(-16+i*3,2,2,4,"58575a")
	for i in 5:
		box(82+i*3,-5,2,11,"40404b")
		box(82+i*3,-4,1,5,"989697")
	poly([-9,1,86,-1,73,4,14,7],"3e3e47")
	poly([-13,0,67,-3,89,-1,20,3],"bfbdb6")
	box(-11,0,74,1,"ece0c7")
	box(63,-2,8,2,"b13928")
	if sin(clock*7)>.4:
		box(78,-38,3,2,"ff533a")
