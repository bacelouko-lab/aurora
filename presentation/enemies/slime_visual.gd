## Visual da Gotinha (primeiro monstro do Mapa 1): corpo, folha, olhos e boca
## em pecas, animados esticando e apertando conforme o estado do Enemy.
## So mostra; nunca altera regras.
class_name SlimeVisual
extends Node2D

const ART_SCALE := 0.5
const DIR := "res://art/enemy/slime_drop/"
## Posicoes na arte 2x (base do corpo em 0,0).
const BODY_CENTER := Vector2(0, -75)
const LEAF_POS := Vector2(-14, -150)
const EYES_POS := Vector2(-10, -82)
const MOUTH_POS := Vector2(-10, -48)
const BLINK_EVERY := 3.2

var enemy: Node2D
var _root := Node2D.new()
var _body := Sprite2D.new()
var _leaf := Sprite2D.new()
var _eyes := Sprite2D.new()
var _mouth := Sprite2D.new()
var _tex := {}
var _time := randf() * 10.0
var _squash := Vector2.ONE


func _init(p_enemy: Node2D = null) -> void:
	enemy = p_enemy


func _ready() -> void:
	for n: String in ["corpo", "folha", "olhos_abertos", "olhos_fechados", "olhos_tontos", "boca_aberta", "boca_sorriso"]:
		_tex[n] = load(DIR + n + ".png") as Texture2D
	add_child(ContactShadow.new(Vector2(40, 8)))
	_root.scale = Vector2(ART_SCALE, ART_SCALE)
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_root)
	_add(_body, "corpo", BODY_CENTER)
	_add(_leaf, "folha", LEAF_POS)
	_leaf.offset = Vector2(-20, -40)   # gira pela base do cabo
	_add(_eyes, "olhos_abertos", EYES_POS)
	_add(_mouth, "boca_sorriso", MOUTH_POS)


func _add(s: Sprite2D, tex: String, pos: Vector2) -> void:
	s.texture = _tex[tex]
	s.position = pos
	_root.add_child(s)


func _process(delta: float) -> void:
	if enemy == null:
		return
	_time += delta
	var state: int = enemy.get(&"state")
	var facing: float = enemy.get(&"facing")
	# A arte da Gotinha olha para a esquerda.
	scale.x = -1.0 if facing > 0.0 else 1.0
	var target := _target_squash(state)
	_squash = _squash.lerp(target, clampf(14.0 * delta, 0.0, 1.0))
	_root.scale = Vector2(ART_SCALE * _squash.x, ART_SCALE * _squash.y)
	_leaf.rotation = sin(_time * 3.0) * 0.12 + (0.0 if _squash.y <= 1.0 else -0.25)
	_update_face(state)
	_update_color(state)


func _target_squash(state: int) -> Vector2:
	var vel: Vector2 = enemy.get(&"velocity")
	match state:
		Enemy.State.ATTACK:
			if enemy.call(&"is_telegraphing"):
				return Vector2(0.88, 1.12)
			return Vector2(1.15, 0.88)
		Enemy.State.HITSTUN:
			return Vector2(1.12, 0.86)
		Enemy.State.LAUNCHED:
			return Vector2(0.9, 1.1)
		Enemy.State.KNOCKDOWN:
			return Vector2(1.25, 0.7)
		Enemy.State.DEAD:
			return Vector2(1.4, 0.4)
	var b := sin(_time * (9.0 if absf(vel.x) > 10.0 else 3.0))
	var amp := 0.08 if absf(vel.x) > 10.0 else 0.04
	return Vector2(1.0 - b * amp, 1.0 + b * amp)


func _update_face(state: int) -> void:
	var eyes := "olhos_abertos"
	var mouth := "boca_sorriso"
	match state:
		Enemy.State.HITSTUN:
			eyes = "olhos_fechados"
			mouth = "boca_aberta"
		Enemy.State.LAUNCHED, Enemy.State.KNOCKDOWN, Enemy.State.GETUP, Enemy.State.DEAD:
			eyes = "olhos_tontos"
			mouth = "boca_aberta"
		Enemy.State.ATTACK:
			mouth = "boca_aberta"
		_:
			if fmod(_time, BLINK_EVERY) < 0.12:
				eyes = "olhos_fechados"
	_eyes.texture = _tex[eyes]
	_mouth.texture = _tex[mouth]


func _update_color(state: int) -> void:
	var c := Color.WHITE
	if enemy.call(&"is_flashing"):
		c = Color(2.0, 2.0, 2.0)
	elif enemy.call(&"is_telegraphing") and (int(_time * 15.0) % 2 == 0):
		c = Color(1.6, 1.3, 1.3)
	if state == Enemy.State.DEAD:
		c.a = 0.5
	modulate = c
