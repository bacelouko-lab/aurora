## Besouro: patrulha devagar, prepara e investe quando ve o heroi na frente.
class_name Beetle
extends Foe

var _charge := 0.0
var _rest := 1.0


func _think(delta: float) -> void:
	_rest -= delta
	if _charge > 0.0:
		_charge -= delta
		var ready_up := _charge > 1.0
		velocity.x = -direction * 24.0 if ready_up else direction * 300.0
		if absf(global_position.x - home.x) > 330.0 and signf(global_position.x - home.x) == direction:
			_charge = 0.0
		return
	_patrol(150.0)
	velocity.x = direction * 48.0
	if hero and _rest <= 0.0:
		var gap := hero.global_position - global_position
		if absf(gap.x) < 270.0 and absf(gap.y) < 60.0:
			direction = signf(gap.x + 0.01)
			_charge = 1.55
			_rest = 3.0


func _knockback_scale() -> float:
	return 0.6


func _paint(art: InkArt) -> void:
	var speed := 26.0 if _charge > 0.0 else 11.0
	for i: int in 3:
		var swing := sin(_time * speed + i * 2.1) * 5.0
		var root := Vector2(-18 + i * 17, -13)
		var knee := root + Vector2(-3 + swing * 0.5, 4)
		art.line(PackedVector2Array([root, knee, Vector2(root.x + swing, 0)]), Ink.OUTLINE, 6.0)
	art.shape(Ink.path("M 22 -30 C 34 -36 46 -28 45 -17 C 44 -8 32 -6 22 -9 Z"), Color("5b4a86"), Color("41335f"), Vector2(3, -4))
	art.shape(Ink.path("M 38 -30 C 46 -34 53 -42 51 -55 C 60 -46 60 -31 46 -23 Z"), Color("ffd98a"), Color("d9a24e"), Vector2(3, -3), 2.5)
	var shell := Ink.path("M -38 -9 C -42 -34 -22 -52 -2 -52 C 18 -52 31 -36 30 -9 C 12 -4 -20 -4 -38 -9 Z")
	art.shape(shell, Color("4b8fe0"), Color("2f62ac"), Vector2(6, -9))
	art.line(Ink.path("M -4 -52 C 4 -38 5 -22 1 -6"), Ink.OUTLINE, 2.3)
	art.inside(shell, Ink.leaf(Vector2(-28, -32), Vector2(-9, -45), 3.0, 5.0), Color(1, 1, 1, 0.7))
	for p: Vector2 in [Vector2(-22, -20), Vector2(17, -28)]:
		art.fill(Ink.ellipse(p, Vector2(5, 5.6)), Color("2f62ac"))
	art.fill(Ink.ellipse(Vector2(36, -21), Vector2(5.0, 5.8)), Color.WHITE)
	art.fill(Ink.ellipse(Vector2(37.5, -20.5), Vector2(2.8, 3.8)), Ink.OUTLINE)
	art.line(PackedVector2Array([Vector2(29, -29), Vector2(41, -25)]), Ink.OUTLINE, 2.8)
