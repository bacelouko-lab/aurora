## Icone de habilidade desenhado por codigo, com recarga em leque por cima.
class_name SkillIcon
extends Control

var skill: HeroSkill
## 0 = pronta, 1 = acabou de ser usada.
var cooldown := 0.0
var seconds := 0.0
var usable := true
var _art: InkArt


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if skill == null:
		return
	if _art == null:
		_art = _build_rising() if skill.hop > 0.0 else _build_charge()
	var s := size.x / 64.0
	draw_style_box(UiStyle.box(Color("3c56b8") if usable else Color("6b7088"), Color.TRANSPARENT, 0, 9), Rect2(Vector2.ZERO, size))
	_art.draw(self, Transform2D(0.0, Vector2(s, s), 0.0, size * 0.5), Color.WHITE if usable else Color(0.75, 0.75, 0.8))
	if cooldown > 0.0:
		_draw_cooldown()


func _draw_cooldown() -> void:
	var pie := PackedVector2Array([Vector2.ZERO])
	for i: int in 33:
		pie.append(Vector2.from_angle(-PI / 2 - TAU * cooldown * i / 32.0) * size.x)
	var frame := PackedVector2Array([-size * 0.5, Vector2(size.x, -size.y) * 0.5, size * 0.5, Vector2(-size.x, size.y) * 0.5])
	draw_set_transform(size * 0.5)
	for poly: PackedVector2Array in Geometry2D.intersect_polygons(pie, frame):
		if not Geometry2D.triangulate_polygon(poly).is_empty():
			draw_colored_polygon(poly, Color(0.08, 0.1, 0.25, 0.72))
	draw_set_transform(Vector2.ZERO)
	var text := "%.1f" % seconds
	var width := UiStyle.bold().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string_outline(UiStyle.bold(), Vector2((size.x - width) * 0.5, size.y * 0.5 + 7), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, UiStyle.INK)
	draw_string(UiStyle.bold(), Vector2((size.x - width) * 0.5, size.y * 0.5 + 7), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)


func _blade(art: InkArt, xf: Transform2D) -> void:
	art.shape(xf * Ink.path("M -8 -4.5 L 17 -5 L 25 0 L 17 5 L -8 4.5 Z"), Color("eef4f8"), Color("a9bccb"), Vector2(1, -3), 2.0)
	art.shape(xf * Ink.capsule(Vector2(-19, 0), Vector2(-9, 0), 2.6, 2.6), Color("6f3a20"), Color.TRANSPARENT, Vector2.ZERO, 2.0)
	art.shape(xf * Ink.capsule(Vector2(-9, -7), Vector2(-9, 7), 2.4, 2.4), Color("ffd95a"), Color.TRANSPARENT, Vector2.ZERO, 2.0)


func _build_rising() -> InkArt:
	var art := InkArt.new()
	art.shape(Ink.path("M -20 22 C 8 24 26 6 20 -25 C 10 -8 2 8 -20 22 Z"), Color("ffe27a"), Color.TRANSPARENT, Vector2.ZERO, 2.0)
	art.fill(Ink.path("M -10 20 C 10 18 21 4 19 -16 C 13 0 6 10 -10 20 Z"), Color.WHITE)
	_blade(art, Transform2D(deg_to_rad(-78), Vector2(-6, 0)))
	art.fill(Ink.path("M -23 -20 L -21 -14 L -15 -12 L -21 -10 L -23 -4 L -25 -10 L -31 -12 L -25 -14 Z"), Color.WHITE)
	return art.bake()


func _build_charge() -> InkArt:
	var art := InkArt.new()
	art.shape(Ink.path("M 28 0 C 20 -14 6 -22 -14 -23 C 2 -14 8 -8 10 0 C 8 8 2 14 -14 23 C 6 22 20 14 28 0 Z"), Color("ffe27a"), Color.TRANSPARENT, Vector2.ZERO, 2.0)
	art.fill(Ink.path("M 25 0 C 18 -9 10 -14 1 -17 C 9 -10 13 -5 14 0 C 13 5 9 10 1 17 C 10 14 18 9 25 0 Z"), Color.WHITE)
	_blade(art, Transform2D(0.0, Vector2(-5, 0)))
	for y: float in [-12.0, 12.0]:
		art.fill(Ink.leaf(Vector2(-8, y), Vector2(-29, y), 0.0, 1.8), Color.WHITE)
	return art.bake()
