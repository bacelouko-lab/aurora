## Cabelo em camadas: nuca (atras da cabeca), silhueta principal e mechas de
## luz. As pontas balancam; a raiz fica presa no cranio. Itens de cabeca podem
## pedir um corte "baixo" para o cabelo nao atravessar o chapeu.
class_name HairPart
extends RefCounted

enum Style { FULL, UNDER_HAT, UNDER_HELMET }

const ROOT := Vector2(2, -42)

const BACK: Array[Vector3] = [
	Vector3(-6, -58, 0), Vector3(-40, -58, 0), Vector3(-58, -34, -4), Vector3(-41, -31, 2),
	Vector3(-50, -10, -3), Vector3(-31, -14, 2), Vector3(-29, 3, -2), Vector3(-15, -7, 2), Vector3(-2, -14, 0),
]
## Franja e costeleta, da direita (testa) para a esquerda (nuca).
const FRINGE: Array[Vector3] = [
	Vector3(41, -56, 0), Vector3(43, -40, 2), Vector3(33, -53, 3), Vector3(25, -37, 3),
	Vector3(19, -53, 3), Vector3(7, -33, 4), Vector3(1, -51, 3), Vector3(-6, -39, 2),
	Vector3(-8, -28, 1), Vector3(-10, -15, 1), Vector3(-18, -30, 2),
]
const CROWN_FULL: Array[Vector3] = [
	Vector3(-25, -21, 0), Vector3(-41, -10, 3), Vector3(-41, -28, -4), Vector3(-63, -24, 6), Vector3(-49, -42, -4),
	Vector3(-79, -50, 7), Vector3(-52, -61, -4), Vector3(-66, -74, 3), Vector3(-46, -76, -2),
	Vector3(-65, -105, 8), Vector3(-29, -92, -5), Vector3(-31, -107, 3), Vector3(-17, -98, -2),
	Vector3(-14, -128, 9), Vector3(11, -101, -7), Vector3(21, -111, 3), Vector3(25, -95, -3),
	Vector3(49, -105, 7), Vector3(42, -80, -6), Vector3(58, -77, 3), Vector3(46, -66, -3), Vector3(53, -52, 3),
]
const CROWN_HAT: Array[Vector3] = [
	Vector3(-25, -21, 0), Vector3(-43, -13, 3), Vector3(-40, -30, -3), Vector3(-63, -30, 5), Vector3(-45, -46, -4),
	Vector3(-62, -54, 4), Vector3(-38, -66, 0), Vector3(0, -74, 0), Vector3(38, -66, 0), Vector3(50, -54, 2),
]
const CROWN_HELMET: Array[Vector3] = [
	Vector3(-22, -24, 0), Vector3(-34, -40, 0), Vector3(-30, -66, 0), Vector3(0, -74, 0), Vector3(36, -66, 0),
]
## Mechas claras e riscos: inicio, fim, curvatura, largura.
const LIGHTS: Array[Array] = [
	[Vector2(-26, -70), Vector2(-52, -92), -4.0, 5.0], [Vector2(-8, -86), Vector2(-13, -115), -5.0, 5.0],
	[Vector2(22, -84), Vector2(40, -97), 4.0, 4.0], [Vector2(-34, -50), Vector2(-64, -51), -3.0, 4.0],
	[Vector2(-8, -72), Vector2(-20, -84), -2.0, 2.6], [Vector2(6, -84), Vector2(8, -96), 2.0, 2.4],
]
const LOW_LIGHTS: Array[Array] = [
	[Vector2(30, -66), Vector2(28, -46), 2.0, 2.6], [Vector2(13, -66), Vector2(10, -43), 3.0, 3.4],
	[Vector2(-26, -40), Vector2(-52, -33), -2.0, 3.0],
]
const CREASES: Array[Array] = [
	[Vector2(26, -82), Vector2(20, -54), 5.0, 1.9], [Vector2(8, -90), Vector2(1, -52), 7.0, 2.1],
	[Vector2(-20, -74), Vector2(-17, -34), 7.0, 2.1], [Vector2(-26, -50), Vector2(-42, -31), 3.0, 1.8],
	[Vector2(-20, -74), Vector2(-46, -76), 4.0, 1.9], [Vector2(-10, -84), Vector2(-28, -92), 3.0, 1.7],
	[Vector2(-26, -58), Vector2(-52, -61), 3.0, 1.7], [Vector2(14, -86), Vector2(13, -101), -2.0, 1.7],
	[Vector2(34, -70), Vector2(42, -79), 2.0, 1.6],
]

var palette: CharacterPalette
var sway := Vector2.ZERO
var _ear: InkArt


func _init(p_palette: CharacterPalette) -> void:
	palette = p_palette


func draw_back(ci: CanvasItem, joints: RigJoints, style: Style) -> void:
	var pts := Ink.spiky(_swayed(BACK, 0.8))
	if style == Style.UNDER_HELMET:
		pts = Ink.spiky(_swayed(BACK, 0.4))
	InkArt.new().shape(pts, palette.hair_shade).draw(ci, joints.head)


func draw_front(ci: CanvasItem, joints: RigJoints, style: Style) -> void:
	var nodes: Array[Vector3] = []
	nodes.append_array(_swayed(FRINGE, 0.5))
	nodes.append_array(_swayed(_crown(style), 1.0))
	var pts := Ink.spiky(nodes)
	var art := InkArt.new()
	art.shape(pts, palette.hair, palette.hair_shade, Vector2(5, -6))
	if style == Style.FULL:
		_strands(art, LIGHTS, palette.hair_light)
	if style != Style.UNDER_HELMET:
		_strands(art, LOW_LIGHTS, palette.hair_light)
		var creases := CREASES
		if style == Style.UNDER_HAT:
			# So os vincos que ficam abaixo da aba.
			creases = CREASES.filter(func(crease: Array) -> bool: return crease[1].y > -56.0)
		_strands(art, creases, palette.hair_shade.darkened(0.25))
	art.draw(ci, joints.head)
	_draw_ear(ci, joints, style)


func _draw_ear(ci: CanvasItem, joints: RigJoints, style: Style) -> void:
	if style == Style.UNDER_HELMET:
		return
	if _ear == null:
		_ear = _build_ear()
	_ear.draw(ci, joints.head)


func _build_ear() -> InkArt:
	var art := InkArt.new()
	art.shape(Ink.path("M -17 -39 C -25 -42 -29 -35 -26 -28 C -24 -22 -18 -21 -16 -25 Z"), palette.skin, palette.skin_shade, Vector2(2, -2), 2.2)
	art.line(Ink.path("M -19 -35 Q -24 -34 -21 -28"), palette.skin_shade.darkened(0.2), 1.6)
	return art.bake()


func _strands(art: InkArt, strands: Array[Array], color: Color) -> void:
	for s: Array in strands:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		art.fill(Ink.leaf(_sway_point(a, 1.0), _sway_point(b, 1.0), s[2], s[3], 5), color)


func _crown(style: Style) -> Array[Vector3]:
	match style:
		Style.UNDER_HAT:
			return CROWN_HAT
		Style.UNDER_HELMET:
			return CROWN_HELMET
		_:
			return CROWN_FULL


func _swayed(nodes: Array[Vector3], amount: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for n: Vector3 in nodes:
		var p := _sway_point(Vector2(n.x, n.y), amount)
		out.append(Vector3(p.x, p.y, n.z))
	return out


## Quanto mais longe do cranio, mais a ponta balanca.
func _sway_point(p: Vector2, amount: float) -> Vector2:
	var weight := clampf((p.distance_to(ROOT) - 34.0) / 45.0, 0.0, 1.2)
	return p + sway * weight * amount
