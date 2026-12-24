## Elmo aberto de cavaleiro, com faixa dourada, protetor de bochecha e penacho.
class_name KnightHelmVisual
extends EquipmentVisual

var _sway := Spring2.new(120.0, 9.0)
var _art: InkArt
var _neck: InkArt


func layers() -> Array[StringName]:
	return [&"GearHeadBehind", &"GearHead"]


func tick(delta: float, motion: RigMotion, _joints: RigJoints) -> void:
	_sway.update((motion.velocity * Vector2(-0.03, -0.03)).limit_length(20.0), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	if layer == &"GearHeadBehind":
		if _neck == null:
			var steel := color("steel", Color("c9d6e4"))
			_neck = InkArt.new().shape(Ink.path("M -34 -60 L -46 -20 C -46 -8 -36 -2 -24 -4 L -10 -20 L 0 -60 Z"), steel.darkened(0.42)).bake()
		_neck.draw(ci)
		return
	if _art == null:
		_art = _build()
	_plume(ci)
	_art.draw(ci)


func _plume(ci: CanvasItem) -> void:
	var s := _sway.value
	var red := color("plume", Color("e0403a"))
	var art := InkArt.new()
	var nodes: Array[Vector3] = [
		Vector3(6, -92, 0), Vector3(16, -112, -4), Vector3(4, -126, -5),
		Vector3(-24 + s.x * 0.4, -130 + s.y * 0.4, -5), Vector3(-54 + s.x * 0.8, -116 + s.y * 0.8, -7),
		Vector3(-78 + s.x, -84 + s.y, -7), Vector3(-58 + s.x * 0.7, -92 + s.y * 0.7, 3),
		Vector3(-64 + s.x * 0.8, -70 + s.y * 0.8, -3), Vector3(-44 + s.x * 0.4, -86 + s.y * 0.4, 4), Vector3(-26, -90, 3),
	]
	var pts := Ink.spiky(nodes)
	art.shape(pts, red, red.darkened(0.3), Vector2(5, -7))
	art.inside(pts, Ink.leaf(Vector2(2, -114), Vector2(-46, -110) + s * 0.7, 7.0, 4.0), red.lightened(0.28))
	art.draw(ci)


func _build() -> InkArt:
	var art := InkArt.new()
	var steel := color("steel", Color("c9d6e4"))
	var shade := color("steel_shade", Color("8598ae"))
	var gold := color("gold", Color("ffcf56"))
	var dome := Ink.path("M -44 -20 C -48 -30 -48 -46 -46 -58 C -42 -86 -20 -98 4 -98 C 32 -98 48 -80 49 -56 L 46 -47 C 36 -57 20 -58 8 -54 C -4 -50 -9 -42 -9 -30 C -9 -20 -5 -13 1 -8 C -8 -2 -18 -3 -26 -7 C -34 -8 -41 -12 -44 -20 Z")
	art.shape(dome, steel, shade, Vector2(9, -5))
	art.inside(dome, Ink.path("M 4 -92 C 20 -92 34 -84 38 -72 C 26 -82 14 -84 0 -84 Z"), Color(1, 1, 1, 0.75))
	art.line(Ink.path("M -20 -92 C -32 -78 -34 -60 -32 -44"), shade.darkened(0.2), 2.0)
	# Faixa dourada acompanhando a abertura do rosto.
	var rim := Ink.path("M 44 -55.5 C 34 -64 20 -65 6 -60 C -10 -55 -16 -44 -15 -30 C -15 -19 -10 -10 -2 -5", 12)
	art.line(rim, Ink.OUTLINE, 11.0)
	art.line(rim, gold, 6.2)
	art.shape(Ink.path("M 24 -68 L 36 -68 L 35 -54 L 29.5 -44 L 25 -55 Z"), gold, color("gold_shade", Color("d08e27")), Vector2(3, -2), 2.4)
	art.shape(Ink.ellipse(Vector2(30, -60), Vector2(2.6, 3.4), 12), color("gem", Color("3fb6f0")), Color.TRANSPARENT, Vector2.ZERO, 1.5)
	art.shape(Ink.path("M -8 -96 C 2 -104 14 -103 20 -95 C 12 -91 0 -91 -8 -96 Z"), gold, color("gold_shade", Color("d08e27")), Vector2(2, -3), 2.4)
	for p: Vector2 in [Vector2(-38, -52), Vector2(-38, -34), Vector2(-33, -18)]:
		art.fill(Ink.ellipse(p, Vector2(2.6, 2.6), 10), shade.darkened(0.35))
	return art.bake()
