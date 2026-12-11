## Cenario em camadas desenhado por codigo (sem imagens): ceu em degrade,
## montanhas, nuvens que andam sozinhas, ilhas flutuantes, colinas com arvores,
## arvores proximas, chao com grama e pedras e moitas na frente da camera.
## Cada camada e um Parallax2D com velocidade propria (profundidade).
## Tudo e gerado com semente fixa: o cenario e sempre igual.
class_name ParallaxBackdrop
extends Node2D

const OUTLINE := Color(0.17, 0.12, 0.16)

## Linha do chao (y do topo do piso) e extensao horizontal do chao.
var floor_y: float = 900.0
var floor_from: float = -400.0
var floor_to: float = 3600.0
var seed_value: int = 7
## Centro vertical tipico da camera (mundo). As camadas lentas ficam no lugar
## desenhado quando a camera esta nessa altura.
var view_center_y: float = 700.0


func _init(p_floor_y: float = 900.0, p_from: float = -400.0, p_to: float = 3600.0, p_view_center_y: float = 700.0) -> void:
	name = "ParallaxBackdrop"
	view_center_y = p_view_center_y
	floor_y = p_floor_y
	floor_from = p_from
	floor_to = p_to


func _ready() -> void:
	_add_sky()
	_add_layer("Mountains", Vector2(0.1, 0.35), 2400.0, _paint_mountains, -60)
	_add_layer("Clouds", Vector2(0.18, 0.4), 3000.0, _paint_clouds, -55, Vector2(-14, 0))
	_add_layer("Islands", Vector2(0.28, 0.5), 2600.0, _paint_islands, -50)
	_add_layer("Hills", Vector2(0.5, 0.7), 2000.0, _paint_hills, -40)
	_add_layer("NearTrees", Vector2(0.75, 0.88), 1700.0, _paint_near_trees, -30)
	var ground := Node2D.new()
	ground.name = "Ground"
	ground.z_index = -10
	ground.draw.connect(_paint_ground.bind(ground))
	add_child(ground)
	_add_layer("Foreground", Vector2(1.25, 1.0), 1500.0, _paint_foreground, 60)


func _add_sky() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Sky"
	layer.layer = -100
	var rect := TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(0.33, 0.58, 0.93))
	grad.set_color(1, Color(1.0, 0.9, 0.78))
	grad.add_point(0.6, Color(0.62, 0.8, 0.98))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 8
	tex.height = 256
	rect.texture = tex
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	var sun := Control.new()
	sun.set_anchors_preset(Control.PRESET_FULL_RECT)
	sun.draw.connect(func() -> void:
		var c := Vector2(sun.size.x * 0.78, sun.size.y * 0.2)
		for i in 6:
			sun.draw_circle(c, 70.0 + i * 38.0, Color(1, 0.97, 0.85, 0.09))
		sun.draw_circle(c, 62.0, Color(1, 0.99, 0.92)))
	layer.add_child(sun)
	add_child(layer)


func _add_layer(id: String, scroll: Vector2, repeat: float, painter: Callable, z: int, auto := Vector2.ZERO) -> void:
	var p := Parallax2D.new()
	p.name = id
	p.scroll_scale = scroll
	p.repeat_size = Vector2(repeat, 0)
	p.repeat_times = 4
	p.autoscroll = auto
	p.z_index = z
	# Parallax2D desloca pela camera: posicao = scroll_offset + screen_offset * (1 - scroll).
	# Compensa para a camada aparecer onde foi desenhada na altura tipica da camera.
	var half_view := get_viewport_rect().size.y * 0.5
	p.scroll_offset = Vector2(0, -(view_center_y - half_view) * (1.0 - scroll.y))
	var canvas := Node2D.new()
	canvas.draw.connect(painter.bind(canvas, repeat))
	p.add_child(canvas)
	add_child(p)


func _rng(salt: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value * 1000 + salt
	return r


# --- Camadas -----------------------------------------------------------------

func _paint_mountains(c: Node2D, width: float) -> void:
	var r := _rng(1)
	var base := floor_y - 120.0
	for pass_i in 2:
		var col := Color(0.6, 0.68, 0.9) if pass_i == 0 else Color(0.5, 0.6, 0.85)
		var pts := PackedVector2Array([Vector2(-10, base + 400)])
		var x := -10.0
		while x < width + 10.0:
			var h := r.randf_range(220.0, 420.0) - pass_i * 90.0
			var peak := Vector2(x + r.randf_range(120.0, 220.0), base - h)
			pts.append(peak)
			x = peak.x + r.randf_range(120.0, 240.0)
			pts.append(Vector2(x, base - r.randf_range(40.0, 120.0)))
		pts.append(Vector2(width + 10.0, base + 400))
		c.draw_colored_polygon(pts, col)
		_snow_caps(c, pts, Color(0.93, 0.95, 1.0) if pass_i == 0 else Color(0.85, 0.9, 1.0), base)


func _snow_caps(c: Node2D, ridge: PackedVector2Array, col: Color, base: float) -> void:
	for i in range(1, ridge.size() - 1):
		var p := ridge[i]
		if p.y > base - 260.0:
			continue
		var l := p.lerp(ridge[i - 1], 0.22)
		var rr := p.lerp(ridge[i + 1], 0.22)
		var mid := p.lerp((l + rr) * 0.5, 1.0) + Vector2(0, 10)
		c.draw_colored_polygon(PackedVector2Array([p, rr, mid + Vector2(10, -6), mid, mid + Vector2(-12, -4), l]), col)


func _paint_clouds(c: Node2D, width: float) -> void:
	var r := _rng(2)
	var x := 0.0
	while x < width:
		var center := Vector2(x + r.randf_range(0.0, 200.0), floor_y - r.randf_range(520.0, 760.0))
		var size := r.randf_range(0.7, 1.4)
		_cloud(c, center, size, r)
		x += r.randf_range(380.0, 700.0)


func _cloud(c: Node2D, at: Vector2, s: float, r: RandomNumberGenerator) -> void:
	var puffs: Array[Vector3] = []
	for i in 6:
		puffs.append(Vector3(at.x + (i - 2.5) * 34.0 * s, at.y - absf(sin(i * 1.3)) * 26.0 * s, r.randf_range(30.0, 48.0) * s))
	for p in puffs:
		c.draw_circle(Vector2(p.x, p.y + 8.0 * s), p.z, Color(0.78, 0.84, 0.95))
	for p in puffs:
		c.draw_circle(Vector2(p.x, p.y), p.z * 0.92, Color(1, 1, 1))
	c.draw_rect(Rect2(at.x - 100.0 * s, at.y, 200.0 * s, 26.0 * s), Color(1, 1, 1))


func _paint_islands(c: Node2D, width: float) -> void:
	var r := _rng(3)
	var x := 200.0
	while x < width:
		var at := Vector2(x, floor_y - r.randf_range(330.0, 520.0))
		var w := r.randf_range(140.0, 260.0)
		var rock := PackedVector2Array([at + Vector2(-w * 0.5, 0), at + Vector2(w * 0.5, 0), at + Vector2(w * 0.25, w * 0.35),
			at + Vector2(0, w * 0.7), at + Vector2(-w * 0.2, w * 0.4)])
		c.draw_colored_polygon(rock, Color(0.62, 0.6, 0.78))
		c.draw_colored_polygon(VectorDraw.smooth(PackedVector2Array([at + Vector2(-w * 0.55, 4), at + Vector2(-w * 0.45, -16),
			at + Vector2(w * 0.45, -16), at + Vector2(w * 0.55, 4)]), 2), Color(0.55, 0.78, 0.62))
		if r.randf() < 0.5:
			c.draw_rect(Rect2(at + Vector2(w * 0.15, 0), Vector2(8, 220)), Color(0.85, 0.93, 1.0, 0.55))
		else:
			_tower(c, at + Vector2(-w * 0.1, -14))
		x += r.randf_range(600.0, 1000.0)


func _tower(c: Node2D, base: Vector2) -> void:
	var col := Color(0.7, 0.68, 0.85)
	c.draw_rect(Rect2(base + Vector2(-18, -110), Vector2(36, 110)), col)
	c.draw_colored_polygon(PackedVector2Array([base + Vector2(-26, -110), base + Vector2(26, -110), base + Vector2(0, -160)]), Color(0.62, 0.55, 0.8))
	c.draw_rect(Rect2(base + Vector2(-5, -86), Vector2(10, 16)), Color(1, 0.92, 0.7))


func _paint_hills(c: Node2D, width: float) -> void:
	var r := _rng(4)
	var base := floor_y - 30.0
	var pts := PackedVector2Array([Vector2(-10, floor_y + 300)])
	var steps := 40
	for i in steps + 1:
		var x := width * i / float(steps)
		var y := base - 120.0 - sin(x / width * TAU * 2.0) * 60.0 - sin(x / width * TAU * 5.0 + 1.0) * 25.0
		pts.append(Vector2(x, y))
	pts.append(Vector2(width + 10, floor_y + 300))
	c.draw_colored_polygon(pts, Color(0.48, 0.72, 0.5))
	var x := 30.0
	while x < width:
		var i := int(x / width * steps)
		var top := pts[clampi(i + 1, 1, pts.size() - 2)]
		_round_tree(c, Vector2(x, top.y + 20.0), r.randf_range(0.6, 0.9), Color(0.36, 0.6, 0.42), Color(0.45, 0.36, 0.34), false)
		x += r.randf_range(70.0, 190.0)


func _paint_near_trees(c: Node2D, width: float) -> void:
	var r := _rng(5)
	var x := 80.0
	while x < width:
		_round_tree(c, Vector2(x, floor_y + 10.0), r.randf_range(1.2, 1.7), Color(0.3, 0.62, 0.32), Color(0.5, 0.33, 0.2), true)
		x += r.randf_range(280.0, 520.0)


## Arvore de copa redonda em bolhas (contorno so nas proximas).
func _round_tree(c: Node2D, base: Vector2, s: float, leaf: Color, trunk: Color, outlined: bool) -> void:
	var trunk_pts := PackedVector2Array([base + Vector2(-9, 0) * s, base + Vector2(9, 0) * s, base + Vector2(6, -110) * s, base + Vector2(-6, -110) * s])
	var blobs: Array[Vector3] = [
		Vector3(0, -150, 52), Vector3(-42, -118, 40), Vector3(42, -120, 42), Vector3(-20, -190, 38), Vector3(24, -186, 40)]
	if outlined:
		c.draw_colored_polygon(Geometry2D.offset_polygon(trunk_pts, 3.0)[0], OUTLINE)
		for b in blobs:
			c.draw_circle(base + Vector2(b.x, b.y) * s, b.z * s + 3.0, OUTLINE)
	c.draw_colored_polygon(trunk_pts, trunk)
	for b in blobs:
		c.draw_circle(base + Vector2(b.x, b.y) * s, b.z * s, leaf)
	for b in blobs:
		c.draw_circle(base + Vector2(b.x - 8.0, b.y - 10.0) * s, b.z * s * 0.55, leaf.lightened(0.18))


func _paint_ground(c: Node2D) -> void:
	var r := _rng(6)
	var width := floor_to - floor_from
	c.draw_rect(Rect2(floor_from, floor_y, width, 600), Color(0.55, 0.38, 0.25))
	c.draw_rect(Rect2(floor_from, floor_y + 40.0, width, 560), Color(0.48, 0.32, 0.21))
	for i in int(width / 70.0):
		var p := Vector2(floor_from + r.randf() * width, floor_y + r.randf_range(50.0, 260.0))
		var stone := VectorDraw.ellipse(p, Vector2(r.randf_range(10.0, 22.0), r.randf_range(6.0, 12.0)), 10)
		VectorDraw.draw_shape(c, stone, Color(0.66, 0.6, 0.56), Color(0.52, 0.46, 0.44), 2.0)
	# Faixa de grama com borda ondulada.
	var top := PackedVector2Array()
	var x := floor_from
	while x <= floor_to:
		top.append(Vector2(x, floor_y - 6.0 + sin(x * 0.05) * 3.0))
		x += 16.0
	var grass := top.duplicate()
	x = floor_to
	while x >= floor_from:
		grass.append(Vector2(x, floor_y + 22.0 + sin(x * 0.11) * 6.0 + (8.0 if int(x / 16.0) % 3 == 0 else 0.0)))
		x -= 16.0
	c.draw_colored_polygon(grass, Color(0.42, 0.74, 0.36))
	c.draw_polyline(top, Color(0.62, 0.88, 0.48), 5.0, true)
	for i in int(width / 40.0):
		var gx := floor_from + r.randf() * width
		_grass_tuft(c, Vector2(gx, floor_y - 2.0), r.randf_range(0.7, 1.2), Color(0.36, 0.66, 0.3))
		if r.randf() < 0.12:
			_flower(c, Vector2(gx + 10.0, floor_y - 8.0), r)


func _grass_tuft(c: Node2D, at: Vector2, s: float, col: Color) -> void:
	for i in 3:
		var tip := at + Vector2((i - 1) * 6.0, -14.0 - (i % 2) * 6.0) * s
		c.draw_colored_polygon(PackedVector2Array([at + Vector2((i - 1) * 6.0 - 3.0, 0) * s, tip, at + Vector2((i - 1) * 6.0 + 3.0, 0) * s]), col)


func _flower(c: Node2D, at: Vector2, r: RandomNumberGenerator) -> void:
	var colors: Array[Color] = [Color(1, 0.55, 0.6), Color(1, 0.9, 0.4), Color(0.75, 0.6, 1)]
	var col := colors[r.randi() % colors.size()]
	for i in 5:
		c.draw_circle(at + Vector2.from_angle(TAU * i / 5.0) * 4.0, 3.2, col)
	c.draw_circle(at, 2.2, Color(1, 0.95, 0.7))


func _paint_foreground(c: Node2D, width: float) -> void:
	var r := _rng(7)
	var x := 0.0
	while x < width:
		var at := Vector2(x, floor_y + r.randf_range(250.0, 290.0))
		var col := Color(0.16, 0.32, 0.2)
		for i in 5:
			c.draw_circle(at + Vector2((i - 2) * 34.0, -absf(sin(i * 1.7)) * 30.0), r.randf_range(34.0, 52.0), col)
		for i in 8:
			var bx := at.x + r.randf_range(-90.0, 90.0)
			c.draw_colored_polygon(PackedVector2Array([Vector2(bx - 6, at.y), Vector2(bx + r.randf_range(-20, 20), at.y - r.randf_range(70, 120)), Vector2(bx + 6, at.y)]), col.lightened(0.05))
		x += r.randf_range(500.0, 900.0)
