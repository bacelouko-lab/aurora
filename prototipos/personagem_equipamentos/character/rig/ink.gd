## Geometria vetorial basica: le caminhos no formato SVG (M L C Q Z), cria
## capsulas, elipses, folhas e silhuetas espetadas. So calcula pontos.
class_name Ink
extends RefCounted

const OUTLINE := Color("2d1712")
const OUTLINE_WIDTH := 2.7

static var _path_cache: Dictionary[String, PackedVector2Array] = {}


## Caminho SVG com coordenadas absolutas. Ex.: "M 0 0 L 10 0 Q 12 5 10 10 Z".
static func path(d: String, steps: int = 9) -> PackedVector2Array:
	var key := "%d|%s" % [steps, d]
	if _path_cache.has(key):
		return _path_cache[key]
	var tokens := d.replace(",", " ").split(" ", false)
	var pts := PackedVector2Array()
	var cmd := ""
	var i := 0
	while i < tokens.size():
		if tokens[i].to_upper() in ["M", "L", "C", "Q", "Z"]:
			cmd = tokens[i].to_upper()
			i += 1
			continue
		var count: int = {"M": 1, "L": 1, "Q": 2, "C": 3}.get(cmd, 1)
		var args: Array[Vector2] = []
		for k: int in count:
			args.append(Vector2(tokens[i + k * 2].to_float(), tokens[i + k * 2 + 1].to_float()))
		i += count * 2
		_append_segment(pts, args, steps)
	if pts.size() > 2 and pts[0].distance_to(pts[-1]) < 0.05:
		pts.remove_at(pts.size() - 1)
	_path_cache[key] = pts
	return pts


static func _append_segment(pts: PackedVector2Array, args: Array[Vector2], steps: int) -> void:
	if args.size() == 1:
		pts.append(args[0])
		return
	var from := pts[-1]
	for s: int in range(1, steps + 1):
		var t := float(s) / steps
		if args.size() == 2:
			pts.append(from.lerp(args[0], t).lerp(args[0].lerp(args[1], t), t))
		else:
			pts.append(from.bezier_interpolate(args[0], args[1], args[2], t))


static func ellipse(center: Vector2, radius: Vector2, segments: int = 22) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in segments:
		pts.append(center + Vector2.from_angle(TAU * i / segments) * radius)
	return pts


## Capsula afinada entre dois pontos.
static func capsule(a: Vector2, b: Vector2, ra: float, rb: float, segments: int = 9) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var ang := (b - a).angle() if a.distance_squared_to(b) > 0.001 else PI / 2.0
	for i: int in segments + 1:
		pts.append(a + Vector2.from_angle(ang + PI / 2.0 + PI * i / segments) * ra)
	for i: int in segments + 1:
		pts.append(b + Vector2.from_angle(ang - PI / 2.0 + PI * i / segments) * rb)
	return pts


## Membro dobrado (braco/perna) como uma unica silhueta: a junta some.
static func limb(a: Vector2, mid: Vector2, b: Vector2, ra: float, rm: float, rb: float) -> PackedVector2Array:
	return union(capsule(a, mid, ra, rm), capsule(mid, b, rm, rb))


static func union(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var best := a
	var best_area := -1.0
	for poly: PackedVector2Array in Geometry2D.merge_polygons(a, b):
		var size := bounds(poly).get_area()
		if size > best_area:
			best_area = size
			best = poly
	return best


## Folha/mecha: ponta fina nas duas extremidades, com curvatura e largura.
static func leaf(a: Vector2, b: Vector2, bend: float, width: float, steps: int = 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := (b - a).orthogonal().normalized()
	var mid := (a + b) * 0.5
	var c1 := mid + n * (bend + width)
	var c2 := mid + n * (bend - width)
	for i: int in steps + 1:
		var t := float(i) / steps
		pts.append(a.lerp(c1, t).lerp(c1.lerp(b, t), t))
	for i: int in range(1, steps):
		var t := float(i) / steps
		pts.append(b.lerp(c2, t).lerp(c2.lerp(a, t), t))
	return pts


## Silhueta com pontas (cabelo). Cada Vector3 e (x, y, curvatura do trecho
## que CHEGA nesse ponto).
static func spiky(nodes: Array[Vector3], steps: int = 6) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in nodes.size():
		var prev := nodes[i - 1]
		var a := Vector2(prev.x, prev.y)
		var b := Vector2(nodes[i].x, nodes[i].y)
		var control := (a + b) * 0.5 + (b - a).orthogonal().normalized() * nodes[i].z
		for s: int in range(1, steps + 1):
			var t := float(s) / steps
			pts.append(a.lerp(control, t).lerp(control.lerp(b, t), t))
	return pts


static func moved(pts: PackedVector2Array, xf: Transform2D) -> PackedVector2Array:
	return xf * pts


static func bounds(pts: PackedVector2Array) -> Rect2:
	if pts.is_empty():
		return Rect2()
	var r := Rect2(pts[0], Vector2.ZERO)
	for p: Vector2 in pts:
		r = r.expand(p)
	return r


## Ponto do meio (cotovelo/joelho) de um membro de dois ossos.
static func two_bone(a: Vector2, b: Vector2, l1: float, l2: float, side: float) -> Vector2:
	var d := clampf(a.distance_to(b), absf(l1 - l2) + 0.01, l1 + l2 - 0.01)
	var dir := (b - a).normalized() if a != b else Vector2.DOWN
	var cos_a := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	return a + dir.rotated(acos(cos_a) * side) * l1
