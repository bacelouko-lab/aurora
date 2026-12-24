## Braco inteiro: manga curta, antebraco, luva com punho dobrado e dedos.
## A mao e desenhada no angulo da arma, entao os dedos sempre fecham no cabo.
class_name ArmPart
extends RefCounted

enum Piece { SLEEVE, GLOVE, FIST }

var palette: CharacterPalette
var _cache := LitCache.new()


func _init(p_palette: CharacterPalette) -> void:
	palette = p_palette


## [param back] escurece levemente o braco de tras.
func draw(ci: CanvasItem, shoulder: Vector2, elbow: Vector2, hand: Vector2,
		hand_angle: float, back: bool) -> void:
	var tint := Color(0.86, 0.82, 0.84) if back else Color.WHITE
	var skin := InkArt.new()
	skin.shape(Ink.limb(shoulder, elbow, hand, 6.5, 6.4, 5.8), palette.skin, palette.skin_shade, Vector2(3, -3))
	skin.draw(ci, Transform2D.IDENTITY, tint)
	var upper := (elbow - shoulder).angle()
	var lower := (hand - elbow).angle()
	_cache.fetch(Piece.SLEEVE, upper, _sleeve).draw(ci, Transform2D(upper, shoulder), tint)
	_cache.fetch(Piece.GLOVE, lower, _glove).draw(ci, Transform2D(lower, hand), tint)
	_cache.fetch(Piece.FIST, hand_angle, _fist).draw(ci, Transform2D(hand_angle, hand), tint)


## Eixo x = do ombro para o cotovelo.
func _sleeve(art: InkArt, turn: float) -> void:
	var sleeve := Ink.capsule(Vector2.ZERO, Vector2(12.5, 0), 10.0, 10.8)
	# Corta a ponta reta para virar a boca da manga.
	var cut := PackedVector2Array([Vector2(-20, -20), Vector2(16.5, -20), Vector2(16.5, 20), Vector2(-20, 20)])
	sleeve = Geometry2D.intersect_polygons(sleeve, cut)[0]
	art.shape(sleeve, palette.cloth, palette.cloth_shade, Vector2(4, -4).rotated(turn))
	art.inside(sleeve, PackedVector2Array([Vector2(12.5, -20), Vector2(22, -20), Vector2(22, 20), Vector2(12.5, 20)]), palette.trim)


## Eixo x = do cotovelo para a mao; origem na mao.
func _glove(art: InkArt, turn: float) -> void:
	art.shape(Ink.capsule(Vector2(-11, 0), Vector2.ZERO, 7.6, 8.0), palette.leather, palette.leather_shade, Vector2(3, -3).rotated(turn))
	var cuff := Ink.moved(Ink.path("M -4.5 -9.5 L 3.5 -8.5 Q 5 0 3.5 8.5 L -4.5 9.5 Q -6 0 -4.5 -9.5 Z"), Transform2D(0.0, Vector2(-13, 0)))
	art.shape(cuff, palette.leather_light, palette.leather, Vector2(2, -3).rotated(turn), 2.4)


## Punho fechado visto de lado; o eixo x e o cabo da arma.
func _fist(art: InkArt, turn: float) -> void:
	art.shape(Ink.path("M -9 -7 C -8 -11 8 -11 9.5 -7 C 11 -3 11 4 9.5 8 C 7 11 -7 11 -9 8 C -11 4 -11 -3 -9 -7 Z"),
			palette.leather, palette.leather_shade, Vector2(3, -3).rotated(turn))
	for x: float in [-4.6, 0.2, 5.0]:
		art.line(PackedVector2Array([Vector2(x, 0.5), Vector2(x + 0.4, 8.5)]), Ink.OUTLINE, 1.5)
	art.line(Ink.path("M -6 -1.5 Q 1 -4 8 -0.5"), Ink.OUTLINE, 1.6)
