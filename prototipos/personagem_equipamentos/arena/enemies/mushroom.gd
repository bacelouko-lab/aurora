## Cogumelo: anda gingando de um lado para o outro.
class_name Mushroom
extends Foe


func _think(_delta: float) -> void:
	_patrol(170.0)
	velocity.x = direction * 62.0


func _paint(art: InkArt) -> void:
	var step := sin(_time * 9.0) if _stun <= 0.0 else 0.0
	var tilt := Transform2D(step * 0.07, Vector2(0, absf(step) * -3.0))
	for side: float in [-1.0, 1.0]:
		var lift := maxf(step * side, 0.0) * 5.0
		art.shape(Transform2D(0.0, Vector2(side * 10.0, -lift)) * Ink.path("M -9 0 C -11 -9 7 -10 11 -4 C 13 -1 12 0 11 0 Z"), Color("9a6a42"), Color("74492e"), Vector2(2, -3), 2.3)
	art.shape(tilt * Ink.path("M -19 -36 C -22 -18 -23 -8 -18 -5 C -8 -2 10 -2 19 -5 C 24 -9 21 -20 19 -36 Z"), Color("ffeccb"), Color("e2bd8e"), Vector2(5, -3))
	var cap := tilt * Ink.path("M -43 -33 C -46 -62 -20 -78 2 -78 C 26 -78 48 -60 43 -33 C 26 -25 -24 -25 -43 -33 Z")
	art.shape(cap, Color("ef5a4c"), Color("b93a3c"), Vector2(6, -9))
	for spot: Array in [[Vector2(8, -63), 9.0], [Vector2(-22, -53), 7.0], [Vector2(32, -46), 6.0], [Vector2(-1, -40), 5.0]]:
		var center: Vector2 = spot[0]
		var radius: float = spot[1]
		art.inside(cap, tilt * Ink.ellipse(center, Vector2(radius, radius * 0.82)), Color("fff4df"))
	for x: float in [1.0, 14.0]:
		if _stun > 0.0:
			art.line(tilt * PackedVector2Array([Vector2(x - 4, -21), Vector2(x + 4, -16)]), Ink.OUTLINE, 2.6)
		else:
			art.fill(tilt * Ink.ellipse(Vector2(x, -19), Vector2(3.2, 5.2)), Ink.OUTLINE)
			art.fill(tilt * Ink.ellipse(Vector2(x + 1, -21), Vector2(1.2, 1.6), 8), Color.WHITE)
	art.line(tilt * PackedVector2Array([Vector2(-4, -27), Vector2(4, -25)]), Ink.OUTLINE, 2.2)
	art.line(tilt * PackedVector2Array([Vector2(12, -25), Vector2(19, -27)]), Ink.OUTLINE, 2.2)
	art.line(tilt * Ink.path("M 5 -10 Q 8 -12 11 -10"), Ink.OUTLINE, 2.0)
