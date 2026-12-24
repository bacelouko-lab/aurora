## Boneco de treino: balanca no poste, solta palha e nunca quebra.
class_name TrainingDummy
extends Foe

var _tilt := Spring2.new(130.0, 5.0)


func _init() -> void:
	max_health = 9999
	contact_damage = 0
	body_size = Vector2(52, 118)


func take_hit(hit: HeroHit) -> void:
	super(hit)
	velocity = Vector2.ZERO
	health = max_health
	_tilt.velocity.x += clampf(hit.knockback.x * 0.02, -8.0, 8.0) * direction


func _think(_delta: float) -> void:
	velocity.x = 0.0


func _physics_process(delta: float) -> void:
	super(delta)
	if _stop <= 0.0:
		_tilt.update(Vector2.ZERO, delta)
	_tilt.value = _tilt.value.limit_length(0.7)


func _paint(art: InkArt) -> void:
	var wood := Color("b67d49")
	var straw := Color("f1cf7a")
	var sack := Color("e8cfa0")
	art.shape(Ink.path("M -26 0 L -20 -9 L 20 -9 L 26 0 Z"), wood, wood.darkened(0.28), Vector2(3, -4))
	var xf := Transform2D(_tilt.value.x, Vector2(0, -8))
	art.shape(xf * Ink.path("M -5 0 L -5 -40 L 5 -40 L 5 0 Z"), wood, wood.darkened(0.28), Vector2(4, 0))
	art.shape(xf * Ink.path("M -50 -76 L 50 -80 L 50 -70 L -50 -66 Z"), wood, wood.darkened(0.28), Vector2(0, -4))
	for side: float in [-1.0, 1.0]:
		var hand := Vector2(side * 48.0, -73)
		for k: int in 4:
			art.shape(xf * Ink.leaf(hand, hand + Vector2(side * (13.0 - k), -9.0 + k * 6.0), 0.0, 3.2), straw, Color.TRANSPARENT, Vector2.ZERO, 1.6)
		art.shape(xf * Ink.ellipse(hand + Vector2(-side * 5.0, 0), Vector2(4, 8)), Color("a2452f"), Color.TRANSPARENT, Vector2.ZERO, 2.0)
	var body := xf * Ink.path("M -21 -84 C -27 -62 -26 -40 -19 -26 C -8 -21 10 -21 20 -26 C 27 -42 27 -64 21 -84 Z")
	art.shape(body, sack, Color("c2a26d"), Vector2(6, -5))
	art.shape(xf * Ink.ellipse(Vector2(1, -56), Vector2(15, 15)), Color("fff4df"), Color.TRANSPARENT, Vector2.ZERO, 1.8)
	art.fill(xf * Ink.ellipse(Vector2(1, -56), Vector2(10.5, 10.5)), Color("e2574b"))
	art.fill(xf * Ink.ellipse(Vector2(1, -56), Vector2(5, 5)), Color("fff4df"))
	art.line(xf * Ink.path("M -23 -36 Q 0 -30 23 -36"), Color("8a5a34"), 4.0)
	var head := xf * Transform2D(_tilt.value.x * 0.5, Vector2(0, -84))
	for k: int in 5:
		art.shape(head * Ink.leaf(Vector2(-8 + k * 4, -38), Vector2(-16 + k * 8, -54 - (k % 2) * 5), 0.0, 3.4), straw, Color.TRANSPARENT, Vector2.ZERO, 1.6)
	art.shape(head * Ink.path("M -21 -20 C -23 -40 -10 -45 1 -45 C 14 -45 24 -38 22 -20 C 20 -5 10 0 0 0 C -10 0 -19 -6 -21 -20 Z"), sack, Color("c2a26d"), Vector2(5, -5))
	art.line(head * Ink.path("M -15 -3 Q 0 4 15 -3"), Color("a2452f"), 5.0)
	for x: float in [-5.0, 11.0]:
		art.line(head * PackedVector2Array([Vector2(x - 4, -28), Vector2(x + 4, -20)]), Ink.OUTLINE, 2.6)
		art.line(head * PackedVector2Array([Vector2(x + 4, -28), Vector2(x - 4, -20)]), Ink.OUTLINE, 2.6)
	art.line(head * Ink.path("M -4 -11 L 0 -14 L 4 -11 L 8 -14 L 12 -11"), Ink.OUTLINE, 2.0)
