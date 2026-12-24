## Faixa de pano da classe Aprendiz: passa pela testa, por cima da franja, e
## amarra atras com duas pontas que voam.
class_name HeadbandVisual
extends EquipmentVisual

const KNOT := Vector2(-43, -47)

var _sway := Spring2.new(90.0, 8.0)
var _time := 0.0
var _art: InkArt


func layers() -> Array[StringName]:
	return [&"GearHeadBehind", &"GearHead"]


func tick(delta: float, motion: RigMotion, _joints: RigJoints) -> void:
	_time += delta
	var wind := motion.velocity.length() / 400.0
	var flutter := Vector2(0, sin(_time * 14.0) * 5.0 * minf(wind, 1.5) + sin(_time * 2.2) * 1.5)
	_sway.update((motion.velocity * Vector2(-0.07, -0.06)).limit_length(34.0) + flutter, delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	var cloth := color("cloth", Color("f4e3bd"))
	if layer == &"GearHeadBehind":
		var tails := InkArt.new()
		_tail(tails, Vector2(-30, 30), 0.8, cloth.darkened(0.12))
		tails.draw(ci)
		return
	if _art == null:
		_art = _build(cloth)
	var front := InkArt.new()
	_tail(front, Vector2(-40, 16), 1.0, cloth)
	front.draw(ci)
	_art.draw(ci)


func _tail(art: InkArt, rest: Vector2, amount: float, cloth: Color) -> void:
	var s := _sway.value * amount
	var tip := KNOT + (rest + s).limit_length(52.0)
	var mid := KNOT + rest * 0.5 + s * 0.3 + Vector2(-2, -5)
	var upper := PackedVector2Array()
	var lower := PackedVector2Array()
	for i: int in 8:
		var t := i / 7.0
		var p := KNOT.lerp(mid, t).lerp(mid.lerp(tip, t), t)
		var n := (mid.lerp(tip, t) - KNOT.lerp(mid, t)).orthogonal().normalized() * lerpf(3.0, 6.5, t)
		upper.append(p + n)
		lower.insert(0, p - n)
	upper.append(tip + (KNOT - tip).normalized() * 6.0)
	upper.append_array(lower)
	art.shape(upper, cloth, cloth.darkened(0.2), Vector2(2, -3), 2.4)


func _build(cloth: Color) -> InkArt:
	var art := InkArt.new()
	var trim := color("trim", Color("a7632f"))
	var band := Ink.path("M -45 -53 C -24 -46 10 -46 43 -62 L 45 -51 C 14 -34 -22 -35 -44 -41 Z")
	art.shape(band, cloth, cloth.darkened(0.2), Vector2(3, -5))
	art.line(Ink.path("M -43 -44 C -22 -38 12 -38 44 -53.5"), trim, 2.0)
	# Emblema da classe: estrela simples.
	var nodes: Array[Vector3] = []
	for k: int in 10:
		var p := Vector2(20, -49) + Vector2.from_angle(-PI / 2 + TAU * k / 10.0) * (6.4 if k % 2 == 0 else 2.9)
		nodes.append(Vector3(p.x, p.y, 0))
	art.shape(Ink.spiky(nodes, 1), Color("ffd95a"), Color("e0a84a"), Vector2(2, -2), 1.8)
	art.shape(Ink.path("M -49 -53 C -41 -56 -37 -51 -38 -46 C -38 -41 -45 -39 -49 -42 C -52 -45 -52 -50 -49 -53 Z"), cloth.darkened(0.06), cloth.darkened(0.25), Vector2(2, -3), 2.3)
	return art.bake()
