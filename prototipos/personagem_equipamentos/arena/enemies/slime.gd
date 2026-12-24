## Slime: gelatina que pula na direcao do heroi quando ele chega perto.
class_name Slime
extends Foe

@export var tone := Color("55d2a0")

var _wait := 0.8


func _think(delta: float) -> void:
	if not is_on_floor():
		return
	velocity.x = 0.0
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = randf_range(0.7, 1.4)
	_patrol(200.0)
	if hero and absf(hero.global_position.x - global_position.x) < 260.0:
		direction = signf(hero.global_position.x - global_position.x + 0.01)
	velocity = Vector2(direction * 130.0, -470.0)
	_squash.velocity = Vector2(-5.0, 0)


func _paint(art: InkArt) -> void:
	var breathe := sin(_time * 4.0) * 2.0
	var air := clampf(-velocity.y * 0.016, -9.0, 9.0) if not is_on_floor() else 0.0
	var top := -46.0 - air + breathe
	var body := Ink.path("M -34 0 C -44 -4 -38 -26 -26 %f C -14 %f 16 %f 27 %f C 38 -26 44 -4 34 0 Z" % [top + 10, top - 7, top - 7, top + 10])
	art.shape(body, tone, tone.darkened(0.25), Vector2(5, -8))
	art.inside(body, Ink.leaf(Vector2(-22, top + 14), Vector2(2, top + 3), 4.0, 5.0), Color(1, 1, 1, 0.75))
	for x: float in [2.0, 22.0]:
		art.fill(Ink.ellipse(Vector2(x, -24), Vector2(4.6, 7.0)), Ink.OUTLINE)
		art.fill(Ink.ellipse(Vector2(x + 1.4, -27), Vector2(1.7, 2.2), 10), Color.WHITE)
		art.fill(Ink.ellipse(Vector2(x - 5, -14), Vector2(3.6, 2.0), 10), Color(1.0, 0.5, 0.5, 0.55))
	if _stun > 0.0:
		art.shape(Ink.ellipse(Vector2(12, -12), Vector2(4.6, 5.0)), Color("a3342a"), Color.TRANSPARENT, Vector2.ZERO, 1.6)
	else:
		art.line(Ink.path("M 7 -14 Q 12 -9 17 -14"), Ink.OUTLINE, 2.2)
