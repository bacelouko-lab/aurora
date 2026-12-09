## Base dos visuais de monstro montados em pecas (arte 2x virada para a
## esquerda). Cada subclasse lista as pecas e anima por estado; esta base
## cuida de montar, virar, esticar/apertar, piscar ao apanhar, telegrafar,
## sombra e esmaecer ao morrer. So mostra; nunca altera regras.
class_name PartMonsterVisual
extends Node2D

const ART_SCALE := 0.5

var enemy: Enemy
var _root := Node2D.new()
var _pivots: Dictionary = {}    # nome -> Node2D (gira e desloca)
var _sprites: Dictionary = {}   # nome -> Sprite2D
var _rest: Dictionary = {}      # nome -> posicao de descanso do pivo
var _tex: Dictionary = {}
var _time := randf() * 10.0
var _squash := Vector2.ONE
var _blend := 14.0


func _init(p_enemy: Enemy = null) -> void:
	enemy = p_enemy


## Pasta da arte (res://art/enemy/<nome>/).
func _dir() -> String:
	return ""


## Pecas: [{n: nome, f: arquivo, c: centro (2x, base em 0,0), z: camada,
## p: pivo (2x, opcional), parent: nome da peca pai (opcional), tint: cor}].
func _part_list() -> Array:
	return []


func _shadow_radius() -> Vector2:
	return Vector2(40, 8)


## Escala extra da arte (chefes podem crescer um pouco).
func _scale_mult() -> float:
	return 1.0


func _ready() -> void:
	add_child(ContactShadow.new(_shadow_radius()))
	_root.scale = Vector2.ONE * ART_SCALE * _scale_mult()
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_root)
	for spec: Dictionary in _part_list():
		_add_part(spec)


func _add_part(spec: Dictionary) -> void:
	var n: StringName = spec[&"n"]
	var center: Vector2 = spec[&"c"]
	var pivot: Vector2 = spec.get(&"p", center)
	var parent_name: StringName = spec.get(&"parent", &"")
	var parent: Node2D = _root
	var parent_origin := Vector2.ZERO
	if parent_name != &"":
		parent = _pivots[parent_name]
		parent_origin = _abs_pivot(parent_name)
	var pv := Node2D.new()
	pv.name = String(n)
	pv.position = pivot - parent_origin
	pv.z_index = int(spec.get(&"z", 0))
	pv.z_as_relative = parent_name == &""
	parent.add_child(pv)
	var s := Sprite2D.new()
	s.texture = tex(spec[&"f"])
	s.position = center - pivot
	s.modulate = spec.get(&"tint", Color.WHITE)
	pv.add_child(s)
	_pivots[n] = pv
	_sprites[n] = s
	_rest[n] = pv.position
	pv.set_meta(&"abs_pivot", pivot)


func _abs_pivot(n: StringName) -> Vector2:
	return (_pivots[n] as Node2D).get_meta(&"abs_pivot")


func tex(file: String) -> Texture2D:
	if not _tex.has(file):
		_tex[file] = load(_dir() + file + ".png") as Texture2D
	return _tex[file]


func _set_tex(n: StringName, file: String) -> void:
	if _sprites.has(n):
		(_sprites[n] as Sprite2D).texture = tex(file)


## Leva a peca ate a rotacao (graus) e o deslocamento (2x) dados, suavemente.
func _pose(n: StringName, deg: float, offset: Vector2 = Vector2.ZERO, k: float = -1.0) -> void:
	if not _pivots.has(n):
		return
	var pv: Node2D = _pivots[n]
	var w := k if k >= 0.0 else clampf(_blend * get_process_delta_time(), 0.0, 1.0)
	pv.rotation = lerp_angle(pv.rotation, deg_to_rad(deg), w)
	pv.position = pv.position.lerp((_rest[n] as Vector2) + offset, w)


func _process(delta: float) -> void:
	if enemy == null or not is_instance_valid(enemy):
		return
	_time += delta
	var state: int = enemy.state
	scale.x = -1.0 if enemy.facing > 0.0 else 1.0    # arte olha para a esquerda
	_animate(state, delta)
	_squash = _squash.lerp(_target_squash(state), clampf(14.0 * delta, 0.0, 1.0))
	_root.scale = Vector2(_squash.x, _squash.y) * ART_SCALE * _scale_mult()
	_update_color(state)


## Subclasses posam as pecas aqui.
func _animate(_state: int, _delta: float) -> void:
	pass


func _target_squash(state: int) -> Vector2:
	match state:
		Enemy.State.HITSTUN:
			return Vector2(1.06, 0.94)
		Enemy.State.KNOCKDOWN:
			return Vector2(1.15, 0.8)
		Enemy.State.DEAD:
			return Vector2(1.1, 0.85)
	if enemy.is_telegraphing():
		return Vector2(0.95, 1.05)
	var b := sin(_time * 3.0) * 0.02
	return Vector2(1.0 - b, 1.0 + b)


func _update_color(state: int) -> void:
	var c := Color.WHITE
	if enemy.is_flashing():
		c = Color(2.0, 2.0, 2.0)
	elif enemy.is_telegraphing() and int(_time * 15.0) % 2 == 0:
		c = Color(1.5, 1.25, 1.25)
	if state == Enemy.State.DEAD:
		c.a = 0.6
	modulate = c


func _moving() -> bool:
	return absf(enemy.velocity.x) > 20.0


## Olhos padrao: tontos derrubado/atordoado, fechados ao apanhar, piscando.
func _eyes_for(state: int, angry: String, closed: String, dizzy: String) -> String:
	if enemy.is_staggered() or state in [Enemy.State.LAUNCHED, Enemy.State.KNOCKDOWN, Enemy.State.GETUP, Enemy.State.DEAD]:
		return dizzy
	if state == Enemy.State.HITSTUN:
		return closed if closed != "" else dizzy
	if fmod(_time, 3.4) < 0.12 and closed != "":
		return closed
	return angry
