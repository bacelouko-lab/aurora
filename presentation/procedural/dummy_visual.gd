## Boneco de treino desenhado por codigo: estaca de madeira, corpo de saco
## de palha e cabeca costurada. Balanca numa mola quando apanha, achata no
## impacto, treme no hit-stop, pisca branco e deita quando e derrubado.
## So le o Enemy; nao muda regra nenhuma.
class_name DummyVisual
extends Node2D

const FLASH_SHADER := preload("res://presentation/procedural/shaders/flash.gdshader")
const WOOD := Color(0.62, 0.42, 0.24)
const WOOD_SHADE := Color(0.47, 0.3, 0.16)
const SACK := Color(0.9, 0.78, 0.52)
const SACK_SHADE := Color(0.76, 0.62, 0.38)
const ROPE := Color(0.7, 0.5, 0.28)
const STRAW := Color(0.98, 0.86, 0.45)

var enemy: Enemy

var _angle: float = 0.0
var _angle_v: float = 0.0
var _squash: float = 0.0
var _squash_v: float = 0.0
var _lie: float = 0.0
var _last_damage: int = 0
var _body := Node2D.new()
var _material := ShaderMaterial.new()
var _rng := RandomNumberGenerator.new()


func _init(p_enemy: Enemy = null) -> void:
	enemy = p_enemy
	name = "DummyVisual"
	_material.shader = FLASH_SHADER
	material = _material
	_body.use_parent_material = true
	_body.draw.connect(_paint)
	add_child(_body)


func _ready() -> void:
	if enemy:
		enemy.show_placeholder = false
		EventBus.hit_landed.connect(_on_hit)


func _on_hit(attacker: Node, target: Node, attack: AttackData) -> void:
	if target != enemy or attack == null:
		return
	var a := attacker as Node2D
	var dir := signf(enemy.global_position.x - a.global_position.x) if a else 1.0
	var force := 0.6 + attack.push.length() / 500.0
	_angle_v += dir * 9.0 * force
	_squash_v -= 3.0 * force


func _physics_process(delta: float) -> void:
	if enemy == null:
		return
	if enemy.hitstop > 0:
		_body.position = Vector2(_rng.randf_range(-5.0, 5.0), _rng.randf_range(-2.0, 2.0))
		_material.set_shader_parameter(&"flash", 1.0)
		return
	_body.position = Vector2.ZERO
	_angle_v += (-140.0 * _angle - 5.0 * _angle_v) * delta
	_angle += _angle_v * delta
	_angle = clampf(_angle, -0.9, 0.9)
	_squash_v += (-420.0 * _squash - 20.0 * _squash_v) * delta
	_squash = clampf(_squash + _squash_v * delta, -0.3, 0.3)
	var down := enemy.state == Enemy.State.KNOCKDOWN or enemy.state == Enemy.State.DEAD
	_lie = move_toward(_lie, 1.0 if down else 0.0, delta * 6.0)
	_body.rotation = _angle + _lie * PI * 0.5 * signf(_angle if _angle != 0.0 else 1.0)
	_body.scale = Vector2(1.0 - _squash * 0.6, 1.0 + _squash)
	if enemy.state == Enemy.State.LAUNCHED:
		_body.rotation += enemy.velocity.x * 0.0008
	_material.set_shader_parameter(&"flash", 1.0 if enemy.is_flashing() else 0.0)
	_body.queue_redraw()


func _paint() -> void:
	# Estaca e base.
	VectorDraw.draw_shape(_body, VectorDraw.capsule(Vector2(0, -150), Vector2(0, 0), 8.0, 9.0), WOOD, WOOD_SHADE, 3.0)
	VectorDraw.draw_shape(_body, VectorDraw.smooth(PackedVector2Array([Vector2(-34, 0), Vector2(-26, -14), Vector2(26, -14), Vector2(34, 0)]), 1), WOOD, WOOD_SHADE, 3.0)
	# Bracos (travessa) com palha nas pontas.
	VectorDraw.draw_shape(_body, VectorDraw.capsule(Vector2(-56, -118), Vector2(56, -118), 7.0, 7.0), WOOD, WOOD_SHADE, 3.0)
	for side: float in [-1.0, 1.0]:
		_straw(Vector2(side * 60.0, -118), side)
	# Corpo de saco.
	var body := VectorDraw.smooth(PackedVector2Array([
		Vector2(-30, -140), Vector2(30, -140), Vector2(38, -95), Vector2(30, -55), Vector2(-30, -55), Vector2(-38, -95)]), 2)
	VectorDraw.draw_shape(_body, body, SACK, SACK_SHADE, 3.0, Color(1, 0.94, 0.75), 9.0)
	for y: float in [-122.0, -72.0]:
		_body.draw_line(Vector2(-33, y), Vector2(33, y + 3), ROPE, 5.0, true)
	# Alvo pintado no peito.
	_body.draw_circle(Vector2(4, -97), 16.0, Color(0.85, 0.25, 0.2))
	_body.draw_circle(Vector2(4, -97), 10.0, SACK)
	_body.draw_circle(Vector2(4, -97), 5.0, Color(0.85, 0.25, 0.2))
	_paint_head()


func _paint_head() -> void:
	var head := VectorDraw.ellipse(Vector2(0, -172), Vector2(27, 25), 20)
	VectorDraw.draw_shape(_body, head, SACK, SACK_SHADE, 3.0, Color(1, 0.94, 0.75), 7.0)
	var ink := VectorDraw.OUTLINE
	for c: Vector2 in [Vector2(-9, -176), Vector2(11, -176)]:
		_body.draw_line(c + Vector2(-5, -5), c + Vector2(5, 5), ink, 3.0, true)
		_body.draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), ink, 3.0, true)
	_body.draw_polyline(PackedVector2Array([Vector2(-8, -160), Vector2(-3, -163), Vector2(2, -160), Vector2(7, -163)]), ink, 2.5, true)
	# Costura e tufo de palha no topo.
	_body.draw_line(Vector2(-20, -188), Vector2(20, -190), ROPE, 3.0, true)
	_straw(Vector2(0, -196), 0.0)


func _straw(at: Vector2, side: float) -> void:
	for i in 5:
		var ang := (-PI / 2.0 if side == 0.0 else (0.0 if side > 0.0 else PI)) + (i - 2) * 0.35
		var tip := at + Vector2.from_angle(ang) * (16.0 + (i % 2) * 6.0)
		VectorDraw.draw_stroke(_body, PackedVector2Array([at, tip]), STRAW, 3.0, 1.5)
