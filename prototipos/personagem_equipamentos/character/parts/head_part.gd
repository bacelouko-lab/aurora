## Cabeca e rosto em 3/4, olhando para a direita. Origem: base do pescoco.
class_name HeadPart
extends RefCounted

enum Mood { NORMAL, BLINK, FIERCE, HURT }

const FACE := "M -22 -15 C -33 -25 -37 -44 -31 -60 C -22 -80 24 -84 37 -59 C 40 -52 41 -44 40 -35 C 40 -28 37 -20 31 -13 C 26 -7 19 -3 13 -3 C 2 -4 -13 -8 -22 -15 Z"

var palette: CharacterPalette
var _cache: Dictionary[int, InkArt] = {}


func _init(p_palette: CharacterPalette) -> void:
	palette = p_palette


func draw(ci: CanvasItem, joints: RigJoints, expression: Mood) -> void:
	if not _cache.has(expression):
		_cache[expression] = _build(expression)
	_cache[expression].draw(ci, joints.head)


func _build(expression: Mood) -> InkArt:
	var art := InkArt.new()
	var face := Ink.path(FACE)
	art.shape(face, palette.skin, palette.skin_shade, Vector2(4, -4))
	# Sombra do cabelo caindo na testa.
	art.inside(face, Ink.path("M -40 -90 L 50 -90 L 50 -45 C 38 -40 34 -46 26 -41 C 18 -37 12 -44 4 -39 C -4 -34 -8 -36 -10 -22 L -40 -10 Z"), palette.skin_shade)
	art.fill(Ink.ellipse(Vector2(5, -17), Vector2(5.5, 2.8)), Color(0.95, 0.45, 0.35, 0.38))
	art.fill(Ink.ellipse(Vector2(35, -18), Vector2(3.0, 2.6)), Color(0.95, 0.45, 0.35, 0.38))
	art.line(Ink.path("M 26 -22 Q 28 -20 26 -19"), palette.skin_shade.darkened(0.25), 1.6)
	match expression:
		Mood.BLINK:
			_closed_eyes(art)
		Mood.HURT:
			_hurt_eyes(art)
		_:
			_open_eyes(art, expression == Mood.FIERCE)
	_mouth(art, expression)
	return art.bake()


func _open_eyes(art: InkArt, fierce: bool) -> void:
	var near := Ink.path("M 3 -35 C 4 -44 18 -45 20 -36 C 21 -28 18 -21 12 -21 C 6 -21 3 -27 3 -35 Z")
	var far := Ink.path("M 26 -36 C 27 -44 35 -44 37 -36 C 38 -29 36 -22 32 -21 C 28 -22 26 -28 26 -36 Z")
	_iris(art, near, Vector2(13, -31), Vector2(6.2, 9.4))
	_iris(art, far, Vector2(32.5, -31), Vector2(4.4, 9.0))
	if fierce:
		var lid := palette.skin_shade
		art.inside(near, Ink.path("M 0 -48 L 24 -48 L 24 -34 L 0 -40 Z"), lid)
		art.inside(far, Ink.path("M 24 -48 L 40 -48 L 40 -39 L 24 -34 Z"), lid)
		art.fill(Ink.path("M 0 -40 C 6 -42 16 -39 23 -33 C 15 -35 7 -37 1 -35 Z"), Ink.OUTLINE)
		art.fill(Ink.path("M 24 -33 C 29 -39 35 -42 40 -40 C 36 -37 30 -35 25 -32 Z"), Ink.OUTLINE)
		art.fill(Ink.path("M 0 -51 C 8 -52 17 -48 23 -41 C 15 -45 7 -47 0 -46 Z"), palette.hair_shade)
		art.fill(Ink.path("M 26 -41 C 30 -47 36 -50 40 -49 C 37 -45 31 -43 26 -40 Z"), palette.hair_shade)
	else:
		art.fill(Ink.path("M 0 -32 C 1 -47 18 -50 23 -37 C 17 -42 7 -42 3.5 -34 Z"), Ink.OUTLINE)
		art.fill(Ink.path("M 24 -36 C 26 -47 37 -47 40 -35 C 35 -41 30 -41 26.5 -35 Z"), Ink.OUTLINE)
		art.fill(Ink.path("M 2 -51 C 9 -54 17 -52 22 -47 C 15 -49 8 -49 3 -47 Z"), palette.hair_shade)
		art.fill(Ink.path("M 27 -47 C 31 -52 36 -53 39 -51 C 36 -49 31 -48 27 -46 Z"), palette.hair_shade)
	art.line(Ink.path("M 8 -21.5 Q 12 -20 16 -22"), Ink.OUTLINE, 1.3)


func _iris(art: InkArt, eye: PackedVector2Array, center: Vector2, radius: Vector2) -> void:
	art.fill(eye, Color("fffaf2"))
	art.inside(eye, Ink.ellipse(center, radius), palette.iris)
	art.inside(eye, Ink.ellipse(center + Vector2(0, radius.y * 0.45), radius * Vector2(0.72, 0.5)), palette.iris_light)
	art.inside(eye, Ink.ellipse(center + Vector2(0.3, -1), radius * Vector2(0.45, 0.52)), Color("2a120c"))
	art.fill(Ink.ellipse(center + Vector2(-radius.x * 0.32, -radius.y * 0.48), Vector2(2.3, 2.8), 12), Color.WHITE)
	art.fill(Ink.ellipse(center + Vector2(radius.x * 0.42, radius.y * 0.36), Vector2(1.1, 1.3), 10), Color(1, 1, 1, 0.9))


func _closed_eyes(art: InkArt) -> void:
	art.line(Ink.path("M 2 -31 Q 12 -24 21 -31"), Ink.OUTLINE, 3.0)
	art.line(Ink.path("M 26 -31 Q 32 -25 38 -31"), Ink.OUTLINE, 2.8)


func _hurt_eyes(art: InkArt) -> void:
	art.line(Ink.path("M 4 -39 L 18 -31 L 5 -25"), Ink.OUTLINE, 3.2)
	art.line(Ink.path("M 38 -39 L 27 -31 L 37 -25"), Ink.OUTLINE, 3.0)


func _mouth(art: InkArt, expression: Mood) -> void:
	match expression:
		Mood.FIERCE, Mood.HURT:
			var mouth := Ink.path("M 16 -13 C 20 -16 27 -16 30 -14 C 30 -8 26 -6 22 -6 C 18 -6 16 -9 16 -13 Z")
			art.shape(mouth, Color("a3342a"), Color.TRANSPARENT, Vector2.ZERO, 1.6)
			art.inside(mouth, Ink.path("M 14 -18 L 32 -18 L 32 -12.0 L 14 -11.2 Z"), Color("fff8ee"))
		_:
			art.line(Ink.path("M 18 -12 Q 24 -8.5 29 -13.5"), Ink.OUTLINE, 2.0)
