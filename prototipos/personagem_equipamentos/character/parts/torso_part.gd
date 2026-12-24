## Tronco: pescoco, tunica com gola, cinto, fivela e bolsinha.
## Origem: quadril. A barra da tunica balanca com [member sway].
class_name TorsoPart
extends RefCounted

var palette: CharacterPalette
var sway := Vector2.ZERO
var _neck: InkArt
var _front: InkArt


func _init(p_palette: CharacterPalette) -> void:
	palette = p_palette


func draw(ci: CanvasItem, joints: RigJoints) -> void:
	if _neck == null:
		_neck = InkArt.new()
		_neck.shape(Ink.path("M -7 -40 L -6 -56 L 11 -56 L 11 -40 Z"), palette.skin_shade).bake()
		_front = InkArt.new()
		_shirt(_front)
		_belt(_front)
		_front.bake()
	_neck.draw(ci, joints.torso)
	var art := InkArt.new()
	var s := sway.limit_length(9.0)
	var skirt := PackedVector2Array([
		Vector2(-15, -14), Vector2(-20, 2) + s * 0.6, Vector2(-23, 13) + s, Vector2(-12, 16) + s,
		Vector2(1, 16) + s * 0.9, Vector2(5, 6) + s * 0.4, Vector2(10, 16) + s * 0.8,
		Vector2(20, 12) + s * 0.7, Vector2(18, 0) + s * 0.4, Vector2(15, -14)])
	art.shape(skirt, palette.cloth, palette.cloth_shade, Vector2(4, -5))
	art.inside(skirt, PackedVector2Array([
		Vector2(-30, 9) + s, Vector2(-12, 12) + s, Vector2(1, 12) + s, Vector2(5, 2) + s * 0.4,
		Vector2(10, 12) + s, Vector2(24, 8) + s, Vector2(26, 22) + s, Vector2(-30, 24) + s]), palette.trim)
	art.line(PackedVector2Array([Vector2(-8, -4), Vector2(-10, 8) + s * 0.8]), palette.cloth_shade.darkened(0.15), 1.6)
	art.stroke_around(Ink.path("M 4 -8 L 6 -8 L 5.4 6 L 4.6 6 Z"), 0.6)
	art.draw(ci, joints.torso)
	_front.draw(ci, joints.torso)


func _shirt(art: InkArt) -> void:
	var shirt := Ink.path("M -12 -46 C -19 -43 -20 -30 -17 -20 L -15 -8 L 16 -8 L 18 -20 C 21 -31 18 -42 12 -46 C 4 -49 -5 -49 -12 -46 Z")
	art.shape(shirt, palette.cloth, palette.cloth_shade, Vector2(5, -4))
	art.inside(shirt, Ink.path("M 3 -52 L 18 -50 L 16 -36 L 11 -28 L 5 -38 Z"), palette.skin)
	art.inside(shirt, Ink.path("M 0 -52 L 18 -50 L 16 -45 L 1 -45 Z"), palette.skin_shade)
	art.line(Ink.path("M -9 -47 C -2 -44 3 -42 5 -38 L 11 -28 L 17 -42"), Ink.OUTLINE, 6.6)
	art.line(Ink.path("M -9 -47 C -2 -44 3 -42 5 -38 L 11 -28 L 17 -42"), palette.trim, 3.6)
	art.line(Ink.path("M 11 -26 L 11.5 -17"), palette.cloth_shade.darkened(0.2), 1.6)
	art.line(Ink.path("M -8 -19 Q -3 -20 0 -24"), palette.cloth_shade.darkened(0.15), 1.6)


func _belt(art: InkArt) -> void:
	art.shape(Ink.path("M -17 -15 Q 0 -10 18 -15 L 18 -6 Q 0 -1 -17 -6 Z"), palette.belt, palette.belt.darkened(0.3), Vector2(0, -3), 2.2)
	art.shape(Ink.path("M 4 -15 L 15 -16 L 15 -4 L 4 -3 Z"), palette.gold, palette.gold_shade, Vector2(2, -2), 2.0)
	art.fill(Ink.path("M 7 -12 L 12 -12.5 L 12 -7 L 7 -6.5 Z"), palette.belt.darkened(0.2))
	art.shape(Ink.path("M -16 -11 L -5 -9 C -4 -2 -5 2 -7 3 L -14 2 C -17 0 -17 -5 -16 -11 Z"), palette.leather, palette.leather_shade, Vector2(3, -3), 2.0)
	art.line(Ink.path("M -16 -6 Q -10 -2 -5 -5"), Ink.OUTLINE, 1.6)
	art.fill(Ink.ellipse(Vector2(-10.5, -3.6), Vector2(1.8, 1.8), 10), palette.gold)
