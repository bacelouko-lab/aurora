## Um desenho vetorial pronto: lista de formas ja trianguladas, com contorno
## grosso, cor chapada e uma sombra por peca. Pode ser guardado e redesenhado
## em qualquer transformacao, sem recalcular nada.
class_name InkArt
extends RefCounted

const LIGHT_SHIFT := Vector2(3.0, -4.5)

var _points: Array[PackedVector2Array] = []
var _indices: Array[PackedInt32Array] = []
var _colors: PackedColorArray = PackedColorArray()
var _baked := false
var _mesh_points := PackedVector2Array()
var _mesh_indices := PackedInt32Array()
## Cores por vertice ja multiplicadas, uma lista por tom pedido.
var _mesh_colors: Dictionary[Color, PackedColorArray] = {}


## Forma completa: contorno por fora, cor base e sombra do lado oposto a luz.
func shape(pts: PackedVector2Array, color: Color, shade: Color = Color.TRANSPARENT,
		shift: Vector2 = LIGHT_SHIFT, outline: float = Ink.OUTLINE_WIDTH) -> InkArt:
	pts = wound(pts)
	stroke_around(pts, outline)
	fill(pts, color)
	if shade.a > 0.0:
		shade_side(pts, shade, shift)
	return self


func stroke_around(pts: PackedVector2Array, width: float, color: Color = Ink.OUTLINE) -> InkArt:
	if width > 0.0 and pts.size() >= 3:
		for poly: PackedVector2Array in Geometry2D.offset_polygon(wound(pts), width, Geometry2D.JOIN_ROUND):
			if not Geometry2D.is_polygon_clockwise(poly):
				fill(poly, color)
	return self


## Faixa de sombra: a parte da forma que a copia deslocada nao cobre.
func shade_side(pts: PackedVector2Array, color: Color, shift: Vector2) -> InkArt:
	var shifted := Transform2D(0.0, shift) * pts
	for poly: PackedVector2Array in Geometry2D.clip_polygons(pts, shifted):
		if not Geometry2D.is_polygon_clockwise(poly):
			fill(poly, color)
	return self


## Pinta [param pts] somente dentro de [param mask].
func inside(mask: PackedVector2Array, pts: PackedVector2Array, color: Color) -> InkArt:
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(mask, pts):
		fill(poly, color)
	return self


func fill(pts: PackedVector2Array, color: Color) -> InkArt:
	if pts.size() < 3:
		return self
	var idx := Geometry2D.triangulate_polygon(pts)
	if idx.is_empty():
		return self
	_points.append(pts)
	_indices.append(idx)
	_colors.append(color)
	return self


## Traco com pontas redondas.
func line(pts: PackedVector2Array, color: Color = Ink.OUTLINE, width: float = 2.0) -> InkArt:
	for poly: PackedVector2Array in Geometry2D.offset_polyline(
			pts, width * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
		if not Geometry2D.is_polygon_clockwise(poly):
			fill(poly, color)
	return self


## Garante o sentido dos pontos (o recorte do Godot separa buracos por ele).
static func wound(pts: PackedVector2Array) -> PackedVector2Array:
	if Geometry2D.is_polygon_clockwise(pts):
		pts = pts.duplicate()
		pts.reverse()
	return pts


func draw(ci: CanvasItem, xf: Transform2D = Transform2D.IDENTITY, tint: Color = Color.WHITE) -> void:
	ci.draw_set_transform_matrix(xf)
	var rid := ci.get_canvas_item()
	if _baked:
		if not _mesh_points.is_empty():
			RenderingServer.canvas_item_add_triangle_array(rid, _mesh_indices, _mesh_points, _tinted(tint))
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	for i: int in _points.size():
		RenderingServer.canvas_item_add_triangle_array(
				rid, _indices[i], _points[i], PackedColorArray([_colors[i] * tint]))
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


## Junta tudo em uma unica malha. Use em desenhos que serao guardados e
## repetidos: desenhar passa a custar uma chamada so.
func bake() -> InkArt:
	for i: int in _points.size():
		var base := _mesh_points.size()
		_mesh_points.append_array(_points[i])
		for index: int in _indices[i]:
			_mesh_indices.append(base + index)
	_baked = true
	return self


func _tinted(tint: Color) -> PackedColorArray:
	if not _mesh_colors.has(tint):
		var colors := PackedColorArray()
		for i: int in _points.size():
			var part := PackedColorArray()
			part.resize(_points[i].size())
			part.fill(_colors[i] * tint)
			colors.append_array(part)
		_mesh_colors[tint] = colors
	return _mesh_colors[tint]
