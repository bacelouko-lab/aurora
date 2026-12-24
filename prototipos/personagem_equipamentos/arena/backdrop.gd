## Cenario em camadas com parallax: ceu, sol, nuvens, montanhas, colinas,
## bosque, arvores proximas e chao. Tudo vetorial, com as mesmas cores
## chapadas e sombra simples do personagem.
class_name Backdrop
extends Node2D

const WORLD := Vector2(0, 2800)
const LINE := Color("3a4a35")

var _layers: Array[Dictionary] = []
var _clouds: RigLayer
var _time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 77
	z_index = -10
	_add(0.0, _sky)
	_clouds = _add(0.06, _paint_clouds)
	_add(0.14, _mountains)
	_add(0.28, _far_hills)
	_add(0.45, _forest)
	_add(0.72, _near_trees)
	_add(1.0, _ground)


## Chamado pela arena com o centro da camera.
func follow(center: Vector2, delta: float) -> void:
	_time += delta
	for entry: Dictionary in _layers:
		var node: Node2D = entry["node"]
		var factor: float = entry["factor"]
		node.position = Vector2(center.x * (1.0 - factor), (center.y + 200.0) * (1.0 - factor) * 0.6)
	_clouds.position.x -= fposmod(_time * 9.0, 900.0)


func _add(factor: float, painter: Callable) -> RigLayer:
	var node := RigLayer.new().setup("Camada%d" % _layers.size(), painter)
	add_child(node)
	_layers.append({"node": node, "factor": factor})
	return node


func _sky(ci: CanvasItem) -> void:
	var colors := PackedColorArray([Color("4fa9e6"), Color("4fa9e6"), Color("d5f1f2"), Color("d5f1f2")])
	ci.draw_polygon(PackedVector2Array([Vector2(-1400, -760), Vector2(1400, -760), Vector2(1400, -60), Vector2(-1400, -60)]), colors)
	ci.draw_rect(Rect2(-1400, -61, 2800, 500), Color("d5f1f2"))
	for i: int in 4:
		ci.draw_circle(Vector2(300, -420), 130.0 - i * 26.0, Color(1.0, 0.97, 0.78, 0.18 + i * 0.13))
	ci.draw_circle(Vector2(300, -420), 40.0, Color("fffbe0"))


func _paint_clouds(ci: CanvasItem) -> void:
	for i: int in 9:
		var at := Vector2(-900 + i * 300.0, -455.0 + (i % 3) * 62.0)
		var s := 0.7 + 0.25 * ((i * 7) % 3)
		var blob := Ink.union(Ink.ellipse(at, Vector2(70, 22) * s), Ink.ellipse(at + Vector2(-20, -16) * s, Vector2(30, 26) * s))
		blob = Ink.union(blob, Ink.ellipse(at + Vector2(20, -12) * s, Vector2(27, 20) * s))
		InkArt.new().shape(blob, Color("ffffff"), Color("cfe8f4"), Vector2(3, -9) * s, 0.0).draw(ci)


func _mountains(ci: CanvasItem) -> void:
	for i: int in 9:
		var x := -700.0 + i * 235.0
		var h := 190.0 + ((i * 53) % 90)
		var w := 210.0 + ((i * 31) % 60)
		var peak := Vector2(x, -110.0 - h)
		var body := PackedVector2Array([Vector2(x - w, 60), Vector2(x - w * 0.45, -100 - h * 0.45), peak, Vector2(x + w * 0.4, -110 - h * 0.5), Vector2(x + w, 60)])
		var art := InkArt.new()
		art.fill(body, Color("8fb6d6"))
		art.inside(body, PackedVector2Array([peak + Vector2(0, -5), peak + Vector2(-26, h * 0.4), peak + Vector2(10, h * 0.75), Vector2(x - 40, 60), Vector2(x - w - 9, 60), Vector2(x - w, -110 - h)]), Color("7aa2c8"))
		art.inside(body, PackedVector2Array([peak + Vector2(-90, -20), peak + Vector2(90, -20), peak + Vector2(60, 52), peak + Vector2(26, 34), peak + Vector2(6, 62), peak + Vector2(-20, 38), peak + Vector2(-60, 60)]), Color("f3fafd"))
		art.draw(ci)


func _hill(ci: CanvasItem, center: Vector2, radius: Vector2, base: Color, shade: Color) -> void:
	InkArt.new().shape(Ink.ellipse(center, radius, 48), base, shade, Vector2(14, -16), 0.0).draw(ci)


func _far_hills(ci: CanvasItem) -> void:
	for i: int in 9:
		_hill(ci, Vector2(-500 + i * 290.0, 40 + (i % 2) * 34), Vector2(270, 190 + (i % 3) * 22), Color("8fcba0"), Color("76b793"))
	for i: int in 26:
		var x := -640.0 + i * 98.0 + _rng.randf_range(-24, 24)
		_pine(ci, Vector2(x, -70.0 + _rng.randf_range(-14, 14)), _rng.randf_range(0.5, 0.8), Color("63aa86"), Color("4f9576"))


func _pine(ci: CanvasItem, at: Vector2, s: float, base: Color, shade: Color) -> void:
	var xf := Transform2D(0.0, Vector2(s, s), 0.0, at)
	var tree := xf * PackedVector2Array([Vector2(0, -92), Vector2(20, -56), Vector2(11, -56), Vector2(29, -24), Vector2(16, -24), Vector2(36, 10),
		Vector2(-36, 10), Vector2(-16, -24), Vector2(-29, -24), Vector2(-11, -56), Vector2(-20, -56)])
	InkArt.new().shape(tree, base, shade, Vector2(9, -5) * s, 0.0).draw(ci)


func _forest(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(-700, -40, 3200, 300), Color("5fae6c"))
	for i: int in 25:
		var x := -640.0 + i * 118.0 + _rng.randf_range(-20, 20)
		_round_tree(ci, Vector2(x, -10), _rng.randf_range(0.62, 0.92), Color("6fbf6e"), Color("53a264"), Color("3f7f57"), 1.8)
	for i: int in 40:
		var x := -680.0 + i * 76.0
		InkArt.new().shape(Ink.ellipse(Vector2(x, 10), Vector2(56, 34 + (i % 3) * 7)), Color("5fae6c"), Color.TRANSPARENT, Vector2.ZERO, 0.0).draw(ci)


func _near_trees(ci: CanvasItem) -> void:
	var x := -420.0
	var i := 0
	while x < 2900.0:
		_round_tree(ci, Vector2(x, 26), _rng.randf_range(1.35, 1.75), Color("7ccb5e"), Color("55a552"), LINE, 2.6)
		_bush(ci, Vector2(x + 165, 26), _rng.randf_range(0.9, 1.2))
		x += _rng.randf_range(330, 470)
		i += 1


func _round_tree(ci: CanvasItem, at: Vector2, s: float, leaf: Color, shade: Color, outline: Color, width: float) -> void:
	var xf := Transform2D(0.0, Vector2(s, s), 0.0, at)
	var art := InkArt.new()
	var trunk := xf * Ink.path("M -11 6 C -7 -20 -8 -50 -9 -78 L 9 -78 C 8 -50 8 -20 15 6 Z")
	art.stroke_around(trunk, width, outline)
	art.shape(trunk, Color("9a6a42"), Color("74492e"), Vector2(6, 0) * s, 0.0)
	var crown := Ink.union(Ink.ellipse(Vector2(0, -124), Vector2(46, 42)), Ink.ellipse(Vector2(-38, -98), Vector2(34, 29)))
	crown = Ink.union(crown, Ink.ellipse(Vector2(38, -96), Vector2(36, 30)))
	crown = xf * Ink.union(crown, Ink.ellipse(Vector2(2, -84), Vector2(42, 24)))
	art.stroke_around(crown, width, outline)
	art.shape(crown, leaf, shade, Vector2(9, -14) * s, 0.0)
	for p: Vector2 in [Vector2(12, -142), Vector2(-28, -110), Vector2(44, -108)]:
		art.fill(xf * Ink.leaf(p + Vector2(-13, 2), p + Vector2(13, 0), 7.0, 4.0), leaf.lightened(0.28))
	art.draw(ci)


func _bush(ci: CanvasItem, at: Vector2, s: float) -> void:
	var xf := Transform2D(0.0, Vector2(s, s), 0.0, at)
	var shape := Ink.union(Ink.ellipse(Vector2(-24, -18), Vector2(28, 24)), Ink.ellipse(Vector2(8, -28), Vector2(30, 30)))
	shape = xf * Ink.union(shape, Ink.ellipse(Vector2(36, -14), Vector2(26, 20)))
	var art := InkArt.new()
	art.stroke_around(shape, 2.6, LINE)
	art.shape(shape, Color("6cbf58"), Color("4a9a4e"), Vector2(7, -10) * s, 0.0)
	for p: Vector2 in [Vector2(-22, -24), Vector2(10, -36), Vector2(30, -18)]:
		art.fill(xf * Ink.ellipse(p, Vector2(3.6, 3.6), 10), Color("ff7b7b"))
	art.draw(ci)


func _ground(ci: CanvasItem) -> void:
	var left := WORLD.x - 800.0
	var width := WORLD.y - WORLD.x + 1600.0
	ci.draw_rect(Rect2(left, 0, width, 420), Color("a8703f"))
	ci.draw_rect(Rect2(left, 62, width, 360), Color("8f5b34"))
	for i: int in 90:
		var at := Vector2(left + _rng.randf() * width, _rng.randf_range(44, 130))
		var r := Vector2(_rng.randf_range(7, 17), _rng.randf_range(5, 9))
		InkArt.new().shape(Ink.ellipse(at, r, 12), Color("c08a55"), Color("9c6a3f"), Vector2(2, -4), 0.0).draw(ci)
	var turf := PackedVector2Array([Vector2(left, -3), Vector2(left + width, -3)])
	var x := left + width
	while x > left:
		turf.append(Vector2(x, 21))
		turf.append(Vector2(x - 11, 30 + _rng.randf_range(-4, 7)))
		x -= 22.0
	turf.append(Vector2(left, 21))
	var art := InkArt.new()
	art.shape(turf, Color("7ed05c"), Color("54a94c"), Vector2(0, -9))
	art.draw(ci)
	ci.draw_rect(Rect2(left, -2, width, 5), Color("b4ec7c"))
	for i: int in 95:
		_tuft(ci, Vector2(left + _rng.randf() * width, 1), i)
	for post: float in [330.0, 1130.0, 1960.0, 2580.0]:
		_fence(ci, Vector2(post, 0))


func _tuft(ci: CanvasItem, at: Vector2, i: int) -> void:
	var art := InkArt.new()
	for k: int in 3:
		var tip := at + Vector2((k - 1) * 7.0 + 2.0, -9.0 - (6.0 if k == 1 else 0.0))
		art.fill(Ink.leaf(at + Vector2((k - 1) * 2.0, 2), tip, 1.5, 3.0), Color("5eb84f"))
	if i % 5 == 0:
		var tone: Color = [Color("ffffff"), Color("ffd95a"), Color("ff9bb0")][i % 3]
		var c := at + Vector2(6, -15)
		for k: int in 5:
			art.fill(Ink.ellipse(c + Vector2.from_angle(TAU * k / 5.0) * 3.4, Vector2(2.6, 2.6), 8), tone)
		art.fill(Ink.ellipse(c, Vector2(2.2, 2.2), 8), Color("f2a93b"))
	art.draw(ci)


func _fence(ci: CanvasItem, at: Vector2) -> void:
	var art := InkArt.new()
	for y: float in [-34.0, -18.0]:
		art.shape(Ink.path("M -8 %f L 128 %f L 128 %f L -8 %f Z" % [y, y + 2, y + 10, y + 8]), Color("c08a55"), Color("94633a"), Vector2(0, -3), 2.4)
	for k: int in 3:
		var x := k * 56.0
		art.shape(Ink.path("M %f 2 L %f -46 L %f -53 L %f -46 L %f 2 Z" % [x, x, x + 7, x + 14, x + 14]), Color("cf9a62"), Color("9c6a3f"), Vector2(4, -2), 2.4)
	art.draw(ci, Transform2D(0.0, at))
