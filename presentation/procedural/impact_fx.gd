## Efeitos de combate desenhados por codigo, sem imagem: faiscas, estrela de
## impacto, onda de choque, corte estampado no alvo, poeira de passos e de
## aterrissagem, rachadura no chao, soco de zoom na camera e clarao na tela.
## Escuta EventBus.hit_landed e os sinais do ApprenticeAnimator.
class_name ImpactFx
extends Node2D

enum Kind { SPARK, STAR, RING, CUT, DUST, CRACK }

## Altura do ponto de impacto em relacao aos pes do alvo.
const HIT_HEIGHT := 95.0
const GRAVITY := 1400.0

var camera: Camera2D
var player_visual: ApprenticeAnimator

var _items: Array[Fx] = []
var _rng := RandomNumberGenerator.new()
var _add_layer := Node2D.new()
var _flash_rect := ColorRect.new()
var _zoom_base := Vector2.ONE


class Fx:
	extends RefCounted
	var kind: Kind
	var pos: Vector2
	var vel: Vector2
	var age: float = 0.0
	var life: float = 0.3
	var size: float = 10.0
	var rot: float = 0.0
	var color := Color.WHITE


func _init(p_camera: Camera2D = null, p_visual: ApprenticeAnimator = null) -> void:
	name = "ImpactFx"
	camera = p_camera
	player_visual = p_visual
	z_as_relative = false
	z_index = 30
	_add_layer.z_as_relative = false
	_add_layer.z_index = 45
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add_layer.material = mat
	_add_layer.draw.connect(_draw_additive)
	add_child(_add_layer)


func _ready() -> void:
	EventBus.hit_landed.connect(_on_hit_landed)
	if camera:
		_zoom_base = camera.zoom
	var layer := CanvasLayer.new()
	layer.layer = 20
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_flash_rect)
	add_child(layer)
	if player_visual:
		player_visual.footstep.connect(func(at: Vector2, dir: float) -> void: dust(at, -dir, 0.6))
		player_visual.jumped.connect(func(at: Vector2) -> void: dust_ring(at, 0.8))
		player_visual.landed.connect(func(at: Vector2, s: float) -> void: dust_ring(at, 0.6 + s))
		player_visual.dashed.connect(func(at: Vector2, dir: float) -> void: dust(at, -dir, 1.4))


# --- Golpe -------------------------------------------------------------------

func _on_hit_landed(attacker: Node, target: Node, attack: AttackData) -> void:
	var t := target as Node2D
	var a := attacker as Node2D
	if t == null or attack == null:
		return
	var dir := signf(t.global_position.x - a.global_position.x) if a else 1.0
	if dir == 0.0:
		dir = 1.0
	var at := t.global_position + Vector2(-dir * 18.0, -HIT_HEIGHT + _rng.randf_range(-14.0, 14.0))
	var heavy := attack.hitstop >= 5 or attack.kind != AttackData.Kind.AUTO
	var swing := player_visual.swing_dir if player_visual and a == player_visual.player else Vector2(dir, 0.3).normalized()
	hit_burst(at, dir, swing, heavy, attack.kind == AttackData.Kind.ENEMY)
	if heavy:
		punch_camera(0.07 if attack.hitstop >= 6 else 0.04)
		screen_flash(0.22 if attack.kind == AttackData.Kind.SPECIAL else 0.12)
	if attack.reaction == AttackData.Reaction.KNOCKDOWN or attack.push.y > 400.0:
		crack(Vector2(t.global_position.x, t.global_position.y))


func hit_burst(at: Vector2, dir: float, swing: Vector2, heavy: bool, enemy_hit: bool) -> void:
	var tint := Color(1.0, 0.45, 0.35) if enemy_hit else Color(1.0, 0.85, 0.45)
	var sparks := 14 if heavy else 9
	for i in sparks:
		var ang := swing.angle() + _rng.randf_range(-1.1, 1.1)
		if i % 3 == 0:
			ang = Vector2(dir, 0).angle() + _rng.randf_range(-1.4, 1.4)
		var f := _spawn(Kind.SPARK, at, Vector2.from_angle(ang) * _rng.randf_range(500.0, 1300.0), _rng.randf_range(0.18, 0.34))
		f.size = _rng.randf_range(3.0, 6.0)
		f.color = tint if i % 2 == 0 else Color.WHITE
	var star := _spawn(Kind.STAR, at, Vector2.ZERO, 0.16 if not heavy else 0.22)
	star.size = 70.0 if heavy else 48.0
	star.rot = _rng.randf_range(0.0, TAU)
	star.color = tint
	var ring := _spawn(Kind.RING, at, Vector2.ZERO, 0.24)
	ring.size = 90.0 if heavy else 60.0
	ring.color = tint
	var cut := _spawn(Kind.CUT, at, Vector2.ZERO, 0.2)
	cut.rot = swing.angle()
	cut.size = 150.0 if heavy else 110.0


## Poeira para tras dos pes.
func dust(at: Vector2, dir: float, amount: float) -> void:
	var count := int(3 + amount * 4)
	for i in count:
		var v := Vector2(dir * _rng.randf_range(60.0, 220.0) * amount, -_rng.randf_range(30.0, 140.0) * amount)
		var f := _spawn(Kind.DUST, at + Vector2(_rng.randf_range(-8, 8), -4), v, _rng.randf_range(0.3, 0.55))
		f.size = _rng.randf_range(8.0, 16.0) * (0.6 + amount * 0.4)


## Poeira para os dois lados (pulo, aterrissagem).
func dust_ring(at: Vector2, amount: float) -> void:
	dust(at, 1.0, amount)
	dust(at, -1.0, amount)


func crack(at: Vector2) -> void:
	var f := _spawn(Kind.CRACK, at, Vector2.ZERO, 0.6)
	f.size = 80.0
	f.rot = _rng.randf()
	dust_ring(at, 1.6)


func punch_camera(amount: float) -> void:
	if camera == null:
		return
	var tw := camera.create_tween()
	camera.zoom = _zoom_base * (1.0 + amount)
	tw.tween_property(camera, "zoom", _zoom_base, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func screen_flash(alpha: float) -> void:
	_flash_rect.color = Color(1, 1, 1, alpha)
	var tw := _flash_rect.create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.12)


func _spawn(kind: Kind, at: Vector2, vel: Vector2, life: float) -> Fx:
	var f := Fx.new()
	f.kind = kind
	f.pos = at
	f.vel = vel
	f.life = life
	_items.append(f)
	return f


# --- Simulacao e desenho -----------------------------------------------------

func _process(delta: float) -> void:
	for f in _items:
		f.age += delta
		f.pos += f.vel * delta
		match f.kind:
			Kind.SPARK:
				f.vel.y += GRAVITY * delta
				f.vel *= 0.93
			Kind.DUST:
				f.vel *= 0.9
				f.vel.y -= 60.0 * delta
	_items = _items.filter(func(f: Fx) -> bool: return f.age < f.life)
	queue_redraw()
	_add_layer.queue_redraw()


func _draw() -> void:
	for f in _items:
		var t := f.age / f.life
		match f.kind:
			Kind.DUST:
				var r := f.size * (0.6 + t * 1.2)
				draw_circle(f.pos, r, Color(0.92, 0.86, 0.74, 0.55 * (1.0 - t)))
			Kind.CRACK:
				_draw_crack(f, t)


func _draw_additive() -> void:
	for f in _items:
		var t := f.age / f.life
		match f.kind:
			Kind.SPARK:
				var tail := f.vel * 0.025
				_add_layer.draw_line(f.pos - tail, f.pos, Color(f.color, 1.0 - t), f.size * (1.0 - t * 0.5), true)
			Kind.STAR:
				_draw_star(f, t)
			Kind.RING:
				_add_layer.draw_arc(f.pos, f.size * (0.3 + t), 0.0, TAU, 32, Color(f.color, 0.8 * (1.0 - t)), 10.0 * (1.0 - t) + 1.0, true)
			Kind.CUT:
				_draw_cut(f, t)


func _draw_star(f: Fx, t: float) -> void:
	var pts := PackedVector2Array()
	var rays := 8
	var grow := f.size * (0.5 + ease(t, 0.3) * 0.8)
	for i in rays * 2:
		var r := grow if i % 2 == 0 else grow * 0.22
		if i % 4 == 2:
			r *= 0.6
		pts.append(f.pos + Vector2.from_angle(f.rot + TAU * i / (rays * 2)) * r)
	VectorDraw.fill(_add_layer, pts, Color(f.color, 1.0 - t))
	_add_layer.draw_circle(f.pos, grow * 0.3, Color(1, 1, 1, 1.0 - t))


## Risco do corte estampado no alvo: crescente fino na direcao do golpe.
func _draw_cut(f: Fx, t: float) -> void:
	var dir := Vector2.from_angle(f.rot)
	var side := dir.orthogonal()
	var half := f.size * 0.5 * (0.6 + 0.4 * ease(t, 0.2))
	var thick := 14.0 * (1.0 - t)
	var a := f.pos - dir * half
	var b := f.pos + dir * half
	var mid := f.pos + side * 10.0
	var pts := PackedVector2Array([a, mid + side * thick * 0.5, b, mid - side * thick * 0.5])
	VectorDraw.fill(_add_layer, pts, Color(1, 1, 1, 1.0 - t))


func _draw_crack(f: Fx, t: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(f.rot * 100000.0)
	var col := Color(0.25, 0.17, 0.12, 0.8 * (1.0 - t * t))
	for i in 5:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var p := f.pos
		var line := PackedVector2Array([p])
		for _s in 4:
			p += Vector2(dir * rng.randf_range(10.0, 24.0), rng.randf_range(-3.0, 3.0))
			line.append(p)
		draw_polyline(line, col, 3.0 - i * 0.4, true)
	draw_colored_polygon(VectorDraw.ellipse(f.pos, Vector2(f.size * 0.6, 6.0), 16), Color(0.2, 0.14, 0.1, 0.4 * (1.0 - t)))
