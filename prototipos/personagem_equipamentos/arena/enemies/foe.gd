## Base dos alvos da arena: vida, recuo, clarao, amasso e renascimento.
class_name Foe
extends CharacterBody2D

signal defeated(foe: Foe)

@export var max_health := 90
@export var contact_damage := 9
@export var experience := 14
@export var body_size := Vector2(58, 46)

var health := 0
var direction := -1.0
var hero: Hero
var home := Vector2.ZERO
var _stun := 0.0
var _stop := 0.0
var _flash := 0.0
var _bar := 0.0
var _dead := 0.0
var _time := randf() * 10.0
var _squash := Spring2.new(320.0, 13.0)


func _ready() -> void:
	home = global_position
	health = max_health
	collision_layer = 1 << 3
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = body_size
	shape.shape = box
	shape.position.y = -body_size.y * 0.5
	add_child(shape)
	var mat := ShaderMaterial.new()
	mat.shader = CharacterRig.FLASH_SHADER
	material = mat


## Onde as faiscas aparecem.
func hit_center() -> Vector2:
	return global_position + Vector2(0, -body_size.y * 0.55)


func take_hit(hit: HeroHit) -> void:
	if _dead > 0.0:
		return
	health -= hit.damage
	_flash = 1.0
	_bar = 2.5
	_stop = hit.stop
	_stun = 0.38
	_squash.velocity = Vector2(4.5, 0)
	velocity = hit.knockback * _knockback_scale()
	if health <= 0:
		_on_zero_health()


## Arrastado por uma investida, sem levar outro golpe.
func shove(speed: float) -> void:
	if _dead > 0.0:
		return
	velocity.x = speed * _knockback_scale()
	_stun = maxf(_stun, 0.3)


func _physics_process(delta: float) -> void:
	_flash = maxf(_flash - delta * 10.0, 0.0)
	var mat: ShaderMaterial = material
	mat.set_shader_parameter(&"amount", _flash)
	if hero and absf(hero.global_position.x - global_position.x) < 1100.0:
		queue_redraw()
	if _stop > 0.0:
		_stop -= delta
		return
	_time += delta
	_bar = maxf(_bar - delta, 0.0)
	_squash.update(Vector2.ZERO, delta)
	if _dead > 0.0:
		_tick_death(delta)
		return
	velocity.y += 1900.0 * delta
	if _stun > 0.0:
		_stun -= delta
		velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
	else:
		_think(delta)
	move_and_slide()
	_touch_hero()


## Comportamento de cada inimigo.
func _think(_delta: float) -> void:
	pass


## Desenho de cada inimigo, olhando para a direita, pes na origem.
func _paint(_art: InkArt) -> void:
	pass


func _knockback_scale() -> float:
	return 1.0


func _on_zero_health() -> void:
	_dead = 0.001
	collision_layer = 0
	defeated.emit(self)


func _tick_death(delta: float) -> void:
	_dead += delta
	if _dead > 3.2:
		_dead = 0.0
		health = max_health
		global_position = home + Vector2(0, -260)
		velocity = Vector2.ZERO
		collision_layer = 1 << 3


## Volta para perto de casa e vira de lado nas bordas do territorio.
func _patrol(radius: float) -> void:
	if global_position.x > home.x + radius:
		direction = -1.0
	elif global_position.x < home.x - radius:
		direction = 1.0


func _touch_hero() -> void:
	if hero == null or contact_damage <= 0:
		return
	var gap := (hero.global_position - global_position).abs()
	if gap.x < body_size.x * 0.5 + 15.0 and gap.y < body_size.y * 0.85:
		hero.take_damage(contact_damage, global_position)


func _draw() -> void:
	var fade := 1.0
	var s := Vector2(1.0 + _squash.value.x, 1.0 - _squash.value.x)
	if _dead > 0.0:
		var t := clampf(_dead / 0.28, 0.0, 1.0)
		if t >= 1.0:
			return
		fade = 1.0 - t
		s = Vector2(1.0 + t * 0.5, 1.0 - t * 0.8)
	draw_set_transform(Vector2.ZERO)
	if is_on_floor():
		draw_colored_polygon(Ink.ellipse(Vector2(0, 2), Vector2(body_size.x * 0.55, 5)), Color(0.15, 0.25, 0.1, 0.25 * fade))
	var art := InkArt.new()
	_paint(art)
	art.draw(self, Transform2D(0.0, Vector2(s.x * direction, s.y), 0.0, Vector2.ZERO), Color(1, 1, 1, fade))
	if _bar > 0.0 and health > 0 and health < max_health:
		var w := 58.0
		var y := -body_size.y - 30.0
		draw_rect(Rect2(-w * 0.5 - 2.5, y - 2.5, w + 5, 11), Ink.OUTLINE)
		draw_rect(Rect2(-w * 0.5, y, w * health / max_health, 6), Color("ff5c50"))
