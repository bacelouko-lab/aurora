## Monstro voador (Besouro-Zangao): paira acima do jogador, persegue pelo ar e
## mergulha em diagonal. Quando e lancado ou derrubado cai com gravidade e
## volta a voar ao se levantar.
class_name FlyingEnemy
extends Enemy

const HOVER_ACCEL := 6.0
const DIVE_SPEED := 900.0

var _dive_dir := Vector2.ZERO
var _home_y: float = 0.0


func _ready() -> void:
	super()
	_home_y = position.y - data.hover_height
	position.y = _home_y


func _flying() -> bool:
	return state in [State.IDLE, State.PATROL, State.CHASE, State.ATTACK, State.HITSTUN, State.GETUP]


func _apply_gravity(delta: float, mult: float) -> void:
	if not _flying():
		super(delta, mult)


func _state_patrol(delta: float) -> void:
	super(delta)
	_hover_toward(_home_y, delta)


func _state_chase(delta: float) -> void:
	var t := _target()
	if t == null or position.distance_to(t.position) > data.aggro_range * 1.4:
		_set_state(State.PATROL)
		return
	var dx := t.position.x - position.x
	facing = signf(dx) if dx != 0.0 else facing
	var want_x := t.position.x - facing * data.attack_range * 0.8
	velocity.x = clampf((want_x - position.x) * 3.0, -data.move_speed, data.move_speed)
	_hover_toward(t.position.y - data.hover_height, delta)
	var close := absf(dx) <= data.attack_range and absf(t.position.y - data.hover_height - position.y) < 60.0
	if close and _attack and _attack_timer <= 0.0:
		_dive_dir = (t.position + Vector2(0, -50) - position).normalized()
		_start_attack()


func _hover_toward(y: float, delta: float) -> void:
	velocity.y = lerpf(velocity.y, (y - position.y) * HOVER_ACCEL, clampf(8.0 * delta, 0.0, 1.0))


func _state_attack(delta: float) -> void:
	var f := state_frame
	var active := _attack.is_active_frame(f)
	if active != _hitbox.is_active():
		_hitbox.set_active(active)
	if f < _attack.startup:
		velocity = velocity.lerp(-_dive_dir * 120.0, 0.2)   # recua antes do mergulho
	elif active:
		velocity = _dive_dir * DIVE_SPEED
	else:
		velocity = velocity.lerp(Vector2(0, -260), 0.08)   # sobe de volta
	if f >= _attack.total_frames():
		_end_attack()


func _state_hitstun(delta: float) -> void:
	velocity = velocity.lerp(Vector2.ZERO, clampf(10.0 * delta, 0.0, 1.0))
	if state_frame >= _stun_frames:
		_set_state(State.CHASE)


func _state_getup(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	velocity.y = -220.0
	if state_frame >= GETUP_IFRAMES:
		_set_state(State.CHASE)
