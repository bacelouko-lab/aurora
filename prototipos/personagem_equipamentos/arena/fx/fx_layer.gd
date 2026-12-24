## Efeitos de curta duracao: faiscas, aneis, poeira, brasas e numeros de dano.
class_name FxLayer
extends Node2D

enum Kind { SPARK, RING, PUFF, STAR, EMBER, TEXT, SPEED, TWINKLE, WIND }

var _items: Array[Dictionary] = []
var _font: Font


func _ready() -> void:
	z_index = 20
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 1.1
	_font = bold


func hit(at: Vector2, direction: float, info: HeroHit, heavy: bool) -> void:
	var fire := info.element == &"fire"
	var hot := Color("ffc23a") if fire else Color("ffe27a")
	_add(Kind.STAR, at, Vector2.ZERO, 0.13, (62.0 if heavy else 42.0) * (1.3 if info.critical else 1.0), Color("ffd23f") if info.critical else Color.WHITE, randf_range(-0.25, 0.25))
	_add(Kind.RING, at, Vector2.ZERO, 0.24, 70.0 if heavy else 44.0, hot)
	for i: int in 15 if heavy else 9:
		var angle := randf_range(-1.1, 1.1) + (0.0 if direction > 0.0 else PI)
		_add(Kind.SPARK, at, Vector2.from_angle(angle) * randf_range(260, 760), randf_range(0.16, 0.34), randf_range(3, 6), hot if i % 3 else Color.WHITE)
	if fire:
		for i: int in 10:
			_add(Kind.EMBER, at + Vector2(randf_range(-18, 18), randf_range(-18, 18)), Vector2(randf_range(-60, 60) + direction * 60, randf_range(-210, -60)),
					randf_range(0.35, 0.7), randf_range(6, 12), Color("ffae2b"))


func number(at: Vector2, amount: int, critical: bool, hurt: bool = false) -> void:
	var tone := Color("ff6a5e") if hurt else (Color("ffd23f") if critical else Color.WHITE)
	var item := _add(Kind.TEXT, at + Vector2(randf_range(-10, 26), -30), Vector2(randf_range(10, 130), -230), 0.85, 40.0 if critical else 29.0, tone)
	item["text"] = "%d%s" % [amount, "!" if critical else ""]


func message(at: Vector2, text: String, tone: Color) -> void:
	var item := _add(Kind.TEXT, at, Vector2(0, -110), 1.2, 24.0, tone)
	item["text"] = text


func dust(at: Vector2, count: int, spread: float) -> void:
	for i: int in count:
		var side := -1.0 if i % 2 == 0 else 1.0
		_add(Kind.PUFF, at + Vector2(side * randf_range(4, 16), -4), Vector2(side * randf_range(0.3, 1.0) * spread, randf_range(-50, -10)),
				randf_range(0.25, 0.42), randf_range(6, 12), Color("f1e2c4"))


func shockwave(at: Vector2, fire: bool) -> void:
	dust(at, 12, 260.0)
	for i: int in 9:
		var angle := -PI * (i + 0.5) / 9.0
		_add(Kind.SPARK, at, Vector2.from_angle(angle) * randf_range(280, 560), 0.28, 6.0, Color("ffb347") if fire else Color("fff0b0"))
	if fire:
		for i: int in 16:
			_add(Kind.EMBER, at + Vector2(randf_range(-60, 60), -6), Vector2(randf_range(-40, 40), randf_range(-300, -90)), randf_range(0.35, 0.65), randf_range(9, 18), Color("ffae2b"))


## Corte Ascendente: aneis de vento subindo e estrelinhas.
func rising_wind(at: Vector2, direction: float, tone: Color) -> void:
	dust(at, 10, 210.0)
	for i: int in 4:
		_add(Kind.WIND, at + Vector2(direction * 34.0, -14.0 - i * 26.0), Vector2(0, -330.0 - i * 70.0), 0.34 + i * 0.05, 74.0 - i * 9.0, tone if i % 2 else Color.WHITE)
	stars(at + Vector2(direction * 44.0, -90), 5, Vector2(170, 440), tone)


func stars(at: Vector2, count: int, spread: Vector2, tone: Color) -> void:
	for i: int in count:
		_add(Kind.TWINKLE, at + Vector2(randf_range(-26, 26), randf_range(-26, 26)), Vector2(randf_range(-1, 1) * spread.x, -randf_range(0.25, 1.0) * spread.y),
				randf_range(0.32, 0.62), randf_range(9, 17), tone if i % 3 else Color.WHITE, randf_range(-0.4, 0.4))


func speed_lines(at: Vector2, direction: float) -> void:
	for i: int in 7:
		_add(Kind.SPEED, at + Vector2(-direction * randf_range(10, 60), -randf_range(20, 140)), Vector2(-direction * 160, 0), randf_range(0.16, 0.28), randf_range(50, 110) * direction, Color(1, 1, 1, 0.75))


func sparkle(at: Vector2, tone: Color) -> void:
	for i: int in 8:
		_add(Kind.SPARK, at, Vector2.from_angle(TAU * i / 8.0) * 190.0, 0.22, 3.5, tone)


func _add(kind: Kind, at: Vector2, velocity: Vector2, life: float, size: float, tone: Color, turn: float = 0.0) -> Dictionary:
	var item := {"kind": kind, "at": at, "v": velocity, "life": life, "age": 0.0, "size": size, "color": tone, "turn": turn}
	_items.append(item)
	return item


func _process(delta: float) -> void:
	for item: Dictionary in _items:
		item["age"] += delta
		item["at"] += item["v"] * delta
		match item["kind"]:
			Kind.SPARK:
				item["v"] = item["v"] * exp(-5.0 * delta) + Vector2(0, 700) * delta
			Kind.TEXT:
				item["v"] = item["v"] * exp(-5.0 * delta)
			Kind.PUFF:
				item["v"] = item["v"] * exp(-6.0 * delta)
			Kind.TWINKLE:
				item["v"] = item["v"] * exp(-3.0 * delta) + Vector2(0, 380) * delta
			Kind.WIND:
				item["v"] = item["v"] * exp(-3.0 * delta)
	_items = _items.filter(func(item: Dictionary) -> bool: return item["age"] < item["life"])
	queue_redraw()


func _draw() -> void:
	for item: Dictionary in _items:
		_draw_item(item)


func _draw_item(item: Dictionary) -> void:
	var t: float = item["age"] / item["life"]
	var at: Vector2 = item["at"]
	var size: float = item["size"]
	var tone: Color = item["color"]
	var art := InkArt.new()
	match item["kind"]:
		Kind.SPARK:
			var v: Vector2 = item["v"]
			art.fill(Ink.leaf(at - v * 0.055, at + v.normalized() * 6.0, 0.0, size * (1.0 - t)), tone)
		Kind.RING:
			var r := size * (1.0 - pow(1.0 - t, 3.0))
			draw_arc(at, r, 0, TAU, 32, Color(tone, 1.0 - t), 7.0 * (1.0 - t) + 0.5)
		Kind.STAR:
			var nodes: Array[Vector3] = []
			for k: int in 8:
				var radius := size * (1.0 - t * 0.6) * (1.0 if k % 2 == 0 else 0.24) * (1.25 if k % 4 == 0 else 0.85)
				var p := at + Vector2.from_angle(item["turn"] + TAU * k / 8.0) * radius
				nodes.append(Vector3(p.x, p.y, 0))
			art.fill(Ink.spiky(nodes, 1), tone)
		Kind.TWINKLE:
			art.shape(_star(at, size * (1.0 - t * t), item["turn"] + t * 2.0), tone, Color.TRANSPARENT, Vector2.ZERO, 1.6 * (1.0 - t))
		Kind.WIND:
			var width := size * (0.55 + 0.6 * t)
			for half: Array in [[0.15, PI - 0.15, 9.0], [PI + 0.5, TAU - 0.5, 4.0]]:
				art.line(_ellipse_arc(at, Vector2(width, width * 0.24), half[0], half[1]), Color(tone, 0.9 * (1.0 - t)), maxf(half[2] * (1.0 - t), 0.6))
		Kind.PUFF:
			var c := at + Vector2(0, -8 * t)
			art.shape(Ink.ellipse(c, Vector2.ONE * size * (0.7 + t * 0.5) * (1.0 - t * t), 14), tone, Color("cdb78e"), Vector2(2, -3), 1.8)
		Kind.EMBER:
			var r := size * (1.0 - t)
			art.fill(Ink.spiky([Vector3(at.x - r * 0.6, at.y, 0), Vector3(at.x, at.y - r * 1.9, -r * 0.35), Vector3(at.x + r * 0.6, at.y, -r * 0.35)] as Array[Vector3]), tone)
			art.fill(Ink.ellipse(at, Vector2(0.6, 0.62) * r, 12), tone)
			art.fill(Ink.ellipse(at, Vector2(0.32, 0.4) * r, 10), Color("ffe08a"))
		Kind.SPEED:
			art.fill(Ink.leaf(at, at - Vector2(size, 0), 0.0, 3.4 * (1.0 - t)), Color(tone, tone.a * (1.0 - t)))
		Kind.TEXT:
			_draw_text(at, item["text"], size, tone, t)
	art.draw(self)


func _star(at: Vector2, size: float, turn: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k: int in 8:
		pts.append(at + Vector2.from_angle(turn + TAU * k / 8.0) * maxf(size, 0.5) * (1.0 if k % 2 == 0 else 0.38))
	return pts


func _ellipse_arc(at: Vector2, radii: Vector2, from: float, to: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k: int in 17:
		pts.append(at + Vector2.from_angle(lerpf(from, to, k / 16.0)) * radii)
	return pts


func _draw_text(at: Vector2, text: String, size: float, tone: Color, t: float) -> void:
	var pop := 1.0 + 0.7 * maxf(0.0, 1.0 - t * 7.0)
	var alpha := 1.0 - smoothstep(0.65, 1.0, t)
	var font_size := int(size)
	var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_set_transform(at, 0.0, Vector2(pop, pop))
	draw_string_outline(_font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 10, Color(Ink.OUTLINE, alpha))
	draw_string(_font, Vector2(-width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(tone, alpha))
	draw_set_transform(Vector2.ZERO)
