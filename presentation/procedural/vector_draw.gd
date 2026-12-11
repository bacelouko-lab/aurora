## Ajudantes de desenho vetorial: gera contornos (capsulas, elipses, formas
## arredondadas) e desenha com contorno escuro e sombra em degrau (cel shading),
## no estilo de desenho animado. Tudo e calculado, nao ha imagem.
class_name VectorDraw
extends RefCounted

const OUTLINE := Color(0.17, 0.09, 0.09)
## Direcao de onde vem a luz (cima, um pouco a frente).
const LIGHT := Vector2(0.35, -1.0)


## Elipse com [param segments] pontos.
static func ellipse(center: Vector2, radius: Vector2, segments: int = 24) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segments:
		var a := TAU * float(i) / float(segments)
		pts.append(center + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	return pts


## Capsula afinada de [param a] ate [param b], com raios diferentes nas pontas
## (bom para bracos, pernas e laminas).
static func capsule(a: Vector2, b: Vector2, ra: float, rb: float, segments: int = 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var dir := (b - a).normalized() if a != b else Vector2.DOWN
	var ang := dir.angle()
	for i in segments + 1:
		var t := ang + PI / 2.0 + PI * float(i) / float(segments)
		pts.append(a + Vector2.from_angle(t) * ra)
	for i in segments + 1:
		var t := ang - PI / 2.0 + PI * float(i) / float(segments)
		pts.append(b + Vector2.from_angle(t) * rb)
	return pts


## Suaviza um poligono por Chaikin (cantos arredondados de desenho).
static func smooth(points: PackedVector2Array, passes: int = 2) -> PackedVector2Array:
	var pts := points
	for _p in passes:
		var out := PackedVector2Array()
		var n := pts.size()
		for i in n:
			var p0 := pts[i]
			var p1 := pts[(i + 1) % n]
			out.append(p0.lerp(p1, 0.25))
			out.append(p0.lerp(p1, 0.75))
		pts = out
	return pts


## Poligono que o servidor de desenho consegue triangular (evita erro com
## formas degeneradas, como rastros com pontos repetidos).
static func is_drawable(pts: PackedVector2Array) -> bool:
	return pts.size() >= 3 and not Geometry2D.triangulate_polygon(pts).is_empty()


static func fill(ci: CanvasItem, pts: PackedVector2Array, color: Color) -> void:
	if is_drawable(pts):
		ci.draw_colored_polygon(pts, color)


## Desenha a forma com contorno externo, cor base, sombra e brilho.
## [param shade] e [param light] podem ser transparentes para pular.
static func draw_shape(ci: CanvasItem, pts: PackedVector2Array, fill: Color,
		shade: Color = Color.TRANSPARENT, outline_width: float = 3.0,
		light: Color = Color.TRANSPARENT, shade_offset: float = 7.0) -> void:
	if not is_drawable(pts):
		return
	if outline_width > 0.0:
		var grown := Geometry2D.offset_polygon(pts, outline_width, Geometry2D.JOIN_ROUND)
		for poly in grown:
			fill(ci, poly, OUTLINE)
	ci.draw_colored_polygon(pts, fill)
	if shade.a > 0.0:
		var shift := _local_light(ci) * shade_offset
		for poly in Geometry2D.clip_polygons(pts, _translated(pts, shift)):
			if not Geometry2D.is_polygon_clockwise(poly):
				fill(ci, poly, shade)
	if light.a > 0.0:
		var inner := Geometry2D.offset_polygon(pts, -shade_offset * 0.6)
		var shift2 := -_local_light(ci) * shade_offset * 0.7
		for poly in inner:
			for hl in Geometry2D.clip_polygons(poly, _translated(poly, shift2)):
				if not Geometry2D.is_polygon_clockwise(hl):
					fill(ci, hl, light)


## Linha com contorno (cabelos, faixas, detalhes).
static func draw_stroke(ci: CanvasItem, pts: PackedVector2Array, color: Color, width: float, outline: float = 2.0) -> void:
	if pts.size() < 2:
		return
	if outline > 0.0:
		ci.draw_polyline(pts, OUTLINE, width + outline * 2.0, true)
	ci.draw_polyline(pts, color, width, true)


static func _translated(pts: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(pts.size())
	for i in pts.size():
		out[i] = pts[i] + offset
	return out


## Luz no espaco local do no (a sombra fica do lado certo mesmo girando).
static func _local_light(ci: CanvasItem) -> Vector2:
	var xf := ci.get_global_transform()
	var local := xf.affine_inverse().basis_xform(LIGHT.normalized())
	return local.normalized() if local != Vector2.ZERO else LIGHT.normalized()
