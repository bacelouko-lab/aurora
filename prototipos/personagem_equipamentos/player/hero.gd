## Heroi jogavel: le o teclado, move o corpo fisico e pede animacoes ao
## PaperDoll. Toda a aparencia vive no visual; toda a fisica vive aqui.
class_name Hero
extends CharacterBody2D

signal hit_landed(hit: HeroHit, move: AttackMove)
signal slammed(at: Vector2)
signal dashed
signal landed(speed: float)
signal was_hurt(amount: int)
## No quadro em que a habilidade solta o golpe.
signal skill_released(skill: HeroSkill)
signal skill_denied(skill: HeroSkill, reason: String)

const WALK_SPEED := 170.0
const RUN_SPEED := 360.0
const ACCELERATION := 1500.0
const FRICTION := 2600.0
const GRAVITY := 2100.0
const JUMP_SPEED := 790.0
const FALL_LIMIT := 1100.0
const DASH_SPEED := 860.0
const DASH_TIME := 0.2
const DASH_COST := 18.0
const DOUBLE_TAP := 0.26
const COYOTE := 0.09
const BUFFER := 0.22
const HIT_MASK := 1 << 3

@export var skills: Array[HeroSkill] = []

var controls_enabled := true
var combo_index := -1

var _dash_left := 0.0
var _hurt_left := 0.0
var _safe_left := 0.0
var _land_left := 0.0
var _hit_stop := 0.0
var _coyote_left := 0.0
var _jump_buffer := 0.0
var _attack_buffer := 0.0
var _tap_time := 0.0
var _tap_dir := 0
var _air_attack_used := false
var _already_hit: Array[Object] = []
var _slam_done := false
var _flash := 0.0
var _skill: HeroSkill
var _skill_out := false
var _shoving := false
var _wanted_skill: HeroSkill
var _wanted_left := 0.0
var _cooldowns: Dictionary[StringName, float] = {}

@onready var visual: PaperDoll = $Visual
@onready var stats: HeroStats = $Stats
@onready var bag: HeroBag = $Bag


func _ready() -> void:
	HeroInput.ensure_actions()
	bag.bind(visual.equipment)


func is_attacking() -> bool:
	return visual.animator.state == DollAnimator.State.ATTACK


func is_invulnerable() -> bool:
	return _safe_left > 0.0 or _dash_left > 0.0 or current_skill() != null


func is_dashing() -> bool:
	return _dash_left > 0.0


## A habilidade em andamento, ou null.
func current_skill() -> HeroSkill:
	return _skill if is_attacking() else null


## O avanco da habilidade esta acontecendo agora?
func is_charging() -> bool:
	var skill := current_skill()
	return skill != null and skill.lunge > 0.0 and visual.animator.attack.is_active(visual.animator.attack_time())


func cooldown_left(skill: HeroSkill) -> float:
	return _cooldowns.get(skill.id, 0.0)


func is_frozen() -> bool:
	return _hit_stop > 0.0


func freeze(time: float) -> void:
	_hit_stop = maxf(_hit_stop, time)


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	_read_buttons()
	if _hit_stop > 0.0:
		_hit_stop -= delta
		_update_flash(delta)
		return
	var direction := _direction()
	_update_state(delta, direction)
	_apply_gravity(delta)
	var fall_speed := velocity.y
	var was_grounded := is_on_floor()
	move_and_slide()
	if is_on_floor() and not was_grounded:
		_on_landed(fall_speed)
	_choose_animation()
	_advance_visual(delta)
	if is_attacking():
		_process_attack()
	_update_flash(delta)


func _tick_timers(delta: float) -> void:
	_safe_left = maxf(_safe_left - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_attack_buffer = maxf(_attack_buffer - delta, 0.0)
	_tap_time = maxf(_tap_time - delta, 0.0)
	_wanted_left = maxf(_wanted_left - delta, 0.0)
	for id: StringName in _cooldowns:
		_cooldowns[id] = maxf(_cooldowns[id] - delta, 0.0)
	_land_left = maxf(_land_left - delta, 0.0)
	_coyote_left = COYOTE if is_on_floor() else maxf(_coyote_left - delta, 0.0)


func _direction() -> float:
	return Input.get_axis(&"hero_left", &"hero_right") if controls_enabled else 0.0


func _read_buttons() -> void:
	_read_equipment_keys()
	if not controls_enabled:
		return
	if Input.is_action_just_pressed(&"hero_jump"):
		_jump_buffer = 0.12
	if Input.is_action_just_pressed(&"hero_attack"):
		_attack_buffer = BUFFER
	for skill: HeroSkill in skills:
		if Input.is_action_just_pressed(skill.action):
			_ask_skill(skill)
	for dir: int in [-1, 1]:
		if Input.is_action_just_pressed(&"hero_left" if dir < 0 else &"hero_right"):
			if _tap_dir == dir and _tap_time > 0.0:
				_try_dash(dir)
				_tap_time = 0.0
			else:
				_tap_dir = dir
				_tap_time = DOUBLE_TAP
	if Input.is_action_just_pressed(&"hero_dash"):
		var axis := _direction()
		_try_dash(int(signf(axis)) if axis != 0.0 else int(visual.facing))


## A troca so conversa com a bolsa e o equipamento: nunca mexe no estado do heroi.
func _read_equipment_keys() -> void:
	if not controls_enabled:
		return
	var weapons := ItemDatabase.by_slot(EquipmentItem.Slot.WEAPON)
	for i: int in mini(3, weapons.size()):
		if Input.is_action_just_pressed(&"hero_weapon_%d" % (i + 1)):
			bag.equip_item(weapons[i])
	if Input.is_action_just_pressed(&"hero_cycle_head"):
		bag.cycle(EquipmentItem.Slot.HEAD)
	if Input.is_action_just_pressed(&"hero_cycle_back"):
		bag.cycle(EquipmentItem.Slot.BACK)


func _update_state(delta: float, direction: float) -> void:
	if _hurt_left > 0.0:
		_hurt_left -= delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		return
	if _dash_left > 0.0:
		_dash_left -= delta
		velocity = Vector2(visual.facing * DASH_SPEED * clampf(_dash_left / DASH_TIME + 0.45, 0.0, 1.0), 0.0)
		if _attack_buffer > 0.0 or _wanted_left > 0.0:
			_dash_left = 0.0
		return
	if _wanted_left > 0.0:
		_try_skill(direction)
	if _attack_buffer > 0.0:
		_try_attack(direction)
	if current_skill():
		_move_with_skill(delta)
	elif is_attacking() and is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
		if _target_ahead():
			velocity.x = 0.0
	else:
		_move(delta, direction)
	if _jump_buffer > 0.0 and _coyote_left > 0.0 and _can_cancel():
		_jump_buffer = 0.0
		_coyote_left = 0.0
		velocity.y = -JUMP_SPEED
		_end_attack(DollAnimator.State.JUMP)


func _move(delta: float, direction: float) -> void:
	var bonus := 1.0 + visual.equipment.total(&"move_speed")
	if direction == 0.0:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta * (1.0 if is_on_floor() else 0.35))
		return
	if not is_attacking():
		visual.facing = signf(direction)
	# Comeca andando e engata a corrida.
	if signf(velocity.x) != signf(direction) or absf(velocity.x) < WALK_SPEED:
		velocity.x = move_toward(velocity.x, direction * WALK_SPEED, FRICTION * delta)
	else:
		velocity.x = move_toward(velocity.x, direction * RUN_SPEED * bonus, ACCELERATION * 0.55 * delta)


func _apply_gravity(delta: float) -> void:
	if _dash_left > 0.0 or is_charging():
		return
	var pull := GRAVITY
	if velocity.y < 0.0 and controls_enabled and current_skill() == null and not Input.is_action_pressed(&"hero_jump"):
		pull *= 1.8
	if is_attacking() and not is_on_floor():
		pull *= 0.6
	velocity.y += pull * delta
	var glide := visual.equipment.total(&"glide")
	velocity.y = minf(velocity.y, FALL_LIMIT * (1.0 - glide))


func _try_dash(dir: int) -> void:
	if _dash_left > 0.0 or _hurt_left > 0.0 or not _can_cancel() or not stats.spend_energy(DASH_COST):
		return
	visual.facing = float(dir)
	_dash_left = DASH_TIME
	combo_index = -1
	visual.animator.play(DollAnimator.State.DASH)
	dashed.emit()


func _can_cancel() -> bool:
	if not is_attacking():
		return true
	return visual.animator.attack_time() >= visual.animator.attack.chain_time


func _try_attack(direction: float) -> void:
	if not _can_cancel():
		return
	var weapon := visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	var speed := weapon.attack_speed if weapon else 1.2
	if not is_on_floor():
		if _air_attack_used:
			return
		_air_attack_used = true
		_start_attack(AttackLibrary.air(), speed)
		velocity.y = minf(velocity.y, -130.0)
		return
	if direction != 0.0:
		visual.facing = signf(direction)
	combo_index = (combo_index + 1) % AttackLibrary.combo().size() if is_attacking() else 0
	var move := AttackLibrary.combo()[combo_index]
	_start_attack(move, speed)
	velocity.x = visual.facing * maxf(move.lunge, absf(velocity.x) * 0.8)


## Guarda o pedido por um instante, para encaixar no fim do golpe atual.
func _ask_skill(skill: HeroSkill) -> void:
	if cooldown_left(skill) > 0.0:
		skill_denied.emit(skill, "Recarregando")
	elif stats.energy < skill.energy_cost:
		skill_denied.emit(skill, "Sem energia")
	else:
		_wanted_skill = skill
		_wanted_left = BUFFER


func _try_skill(direction: float) -> void:
	if not _can_cancel() or not stats.spend_energy(_wanted_skill.energy_cost):
		return
	_wanted_left = 0.0
	if direction != 0.0:
		visual.facing = signf(direction)
	combo_index = -1
	_cooldowns[_wanted_skill.id] = _wanted_skill.cooldown
	_start_attack(_wanted_skill.move(), 1.0, _wanted_skill)


func _move_with_skill(delta: float) -> void:
	if is_charging():
		velocity = Vector2(visual.facing * _skill.lunge, 0.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 5200.0 * delta)


func _process_skill(move: AttackMove, time: float) -> void:
	if time >= move.hit_start and not _skill_out:
		_skill_out = true
		if _skill.hop > 0.0:
			velocity.y = -_skill.hop
		skill_released.emit(_skill)
	if _skill.lunge <= 0.0:
		return
	# Leva junto quem foi atingido; no fim, solta com o empurrao da habilidade.
	var speed := _skill.lunge if move.is_active(time) else _skill.knockback.x
	if move.is_active(time) or _shoving:
		for target: Object in _already_hit:
			target.call(&"shove", visual.facing * speed)
	_shoving = move.is_active(time)


func _start_attack(move: AttackMove, speed: float, skill: HeroSkill = null) -> void:
	_skill = skill
	_skill_out = false
	_shoving = false
	_attack_buffer = 0.0
	_already_hit.clear()
	_slam_done = false
	visual.animator.play_attack(move, speed)


func _process_attack() -> void:
	var animator := visual.animator
	var move := animator.attack
	var time := animator.attack_time()
	if move.is_active(time):
		_check_hits(move)
	if _skill:
		_process_skill(move, time)
	if move.id == &"heavy_slam" and time >= 0.26 and not _slam_done:
		_slam_done = true
		var weapon := visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
		var reach := (weapon.reach if weapon else 30.0) * visual.scale.x
		slammed.emit(global_position + Vector2(visual.facing * (36.0 + reach * 0.75), 0))
	if time >= move.duration:
		_end_attack(DollAnimator.State.IDLE)


func _end_attack(next: DollAnimator.State) -> void:
	if next != DollAnimator.State.JUMP or is_attacking():
		combo_index = -1
	visual.animator.play(next)


func _check_hits(move: AttackMove) -> void:
	var weapon := visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	var reach := maxf(((weapon.reach if weapon else 24.0) + 46.0) * visual.scale.x, move.min_reach)
	var box := RectangleShape2D.new()
	box.size = Vector2(reach + 24.0, move.arc_bottom - move.arc_top)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = box
	query.collision_mask = HIT_MASK
	query.transform = Transform2D(0.0, global_position + Vector2(
			visual.facing * (box.size.x * 0.5 - 24.0), (move.arc_top + move.arc_bottom) * 0.5))
	for result: Dictionary in get_world_2d().direct_space_state.intersect_shape(query, 16):
		var target: Object = result["collider"]
		if target in _already_hit or not target.has_method(&"take_hit"):
			continue
		_already_hit.append(target)
		_deliver(target, move, weapon)


## Ha um alvo colado na frente? O impulso do golpe para nele.
func _target_ahead() -> bool:
	var box := RectangleShape2D.new()
	box.size = Vector2(44, 90)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = box
	query.collision_mask = HIT_MASK
	query.transform = Transform2D(0.0, global_position + Vector2(visual.facing * 34.0, -50))
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _deliver(target: Object, move: AttackMove, weapon: EquipmentItem) -> void:
	var hit := HeroHit.new()
	var power := stats.base_attack + (weapon.attack if weapon else 0)
	hit.critical = randf() < 0.15
	hit.damage = maxi(1, roundi(power * move.damage * randf_range(0.9, 1.1) * (1.6 if hit.critical else 1.0)))
	hit.knockback = Vector2(move.knockback.x * visual.facing, move.knockback.y)
	hit.stop = move.hit_stop
	hit.element = weapon.element if weapon else &"none"
	var center: Vector2 = target.call(&"hit_center")
	hit.position = center + Vector2(-visual.facing * 12.0, 0.0)
	target.call(&"take_hit", hit)
	freeze(hit.stop)
	hit_landed.emit(hit, move)


func _on_landed(speed: float) -> void:
	_air_attack_used = false
	_land_left = 0.09 if speed > 300.0 else 0.0
	if is_attacking() and visual.animator.attack.id == &"air_slash":
		_end_attack(DollAnimator.State.IDLE)
	landed.emit(speed)


func take_damage(amount: int, from: Vector2) -> void:
	if is_invulnerable():
		return
	var final := maxi(1, amount - int(visual.equipment.total(&"defense") * 0.5))
	stats.hurt(final)
	_hurt_left = 0.32
	_safe_left = 1.1
	_dash_left = 0.0
	combo_index = -1
	velocity = Vector2(signf(global_position.x - from.x + 0.01) * 260.0, -260.0)
	visual.animator.play(DollAnimator.State.HURT)
	freeze(0.05)
	_flash = 1.0
	was_hurt.emit(final)


func _choose_animation() -> void:
	var animator := visual.animator
	if _hurt_left > 0.0 or _dash_left > 0.0 or is_attacking():
		return
	if not is_on_floor():
		animator.play(DollAnimator.State.JUMP if velocity.y < 60.0 else DollAnimator.State.FALL)
	elif absf(velocity.x) > 24.0 and (_direction() != 0.0 or absf(velocity.x) > 120.0):
		animator.play(DollAnimator.State.RUN)
	elif _land_left > 0.0:
		animator.play(DollAnimator.State.LAND)
	else:
		animator.play(DollAnimator.State.IDLE)


func _advance_visual(delta: float) -> void:
	var local := Vector2(velocity.x * visual.facing, velocity.y if not is_on_floor() else 0.0) / visual.scale.x
	visual.advance(delta, RigMotion.new(local, is_on_floor()))


func _update_flash(delta: float) -> void:
	_flash = maxf(_flash - delta * 7.0, 0.0)
	visual.rig.set_flash(_flash * 0.85, Color(1.0, 0.45, 0.4) if _flash < 0.8 else Color.WHITE)
	visual.modulate.a = 0.55 if _safe_left > 0.0 and fmod(_safe_left, 0.16) > 0.08 and _hurt_left <= 0.0 else 1.0
