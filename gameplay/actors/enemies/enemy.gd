## Monstro generico guiado por EnemyData: reacoes completas de combate
## (hitstun, knockback, launch com juggle, knockdown, super armor) e uma IA
## simples de patrulha, perseguicao e ataque telegrafado.
## O boneco de dano usa esta mesma classe com comportamento NONE.
class_name Enemy
extends CharacterBody2D

enum State { IDLE, PATROL, CHASE, ATTACK, HITSTUN, LAUNCHED, KNOCKDOWN, GETUP, DEAD }

const GRAVITY := 2600.0
const MAX_FALL := 1500.0
const FRICTION := 2400.0
const AIR_POP := -380.0
const KNOCKDOWN_FRAMES := 40
const GETUP_IFRAMES := 30
const DEAD_FRAMES := 60
const PATROL_RANGE := 220.0
const IDLE_REGEN_FRAMES := 120

signal died(enemy: Enemy)

@export var data_id: StringName = &"enemy.test_slime"

var data: EnemyData
var stats := DerivedStats.new()
var hp: ResourcePool
var juggle := JuggleState.new()
var hurtbox: HurtboxComponent

var state: State = State.IDLE
var facing: float = -1.0
var state_frame: int = 0
var hitstop: int = 0
var total_damage_taken: int = 0

## Desliga as formas provisorias quando ha um visual de verdade (ex.: SlimeVisual).
var show_placeholder := true

## Ataque em andamento (ou o proximo); _base_attack e o ataque do EnemyData.
var _attack: AttackData
var _base_attack: AttackData
var _hitbox: HitboxComponent
var _poise: int = 0
var _staggered := false
var _stun_frames: int = 0
var _attack_timer: float = 0.0
var _home_x: float
var _patrol_dir: float = 1.0
var _frames_since_hit: int = 999
var _flash: int = 0
## Se o alvo cai deitado ao tocar o chao (launch, knockdown ou juggle).
var _knockdown_on_land := true


func _ready() -> void:
	data = DataRegistry.get_data(data_id) as EnemyData
	assert(data != null, "EnemyData nao encontrado: %s" % data_id)
	hp = ResourcePool.new(data.max_hp)
	stats.attack = data.attack
	stats.defense = data.defense
	stats.crit_chance = 0.0
	stats.flee = 0.0
	_home_x = position.x
	if data.attack_id != &"":
		_base_attack = DataRegistry.get_data(data.attack_id) as AttackData
		_attack = _base_attack
	_setup_body()
	state = State.IDLE if data.behavior == EnemyData.Behavior.NONE else State.PATROL


func _setup_body() -> void:
	collision_layer = 1 << 3              # enemy
	collision_mask = (1 << 0) | (1 << 1)  # world + platform
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = data.body_size
	shape.shape = rect
	shape.position = Vector2(0, -data.body_size.y / 2.0)
	add_child(shape)
	hurtbox = HurtboxComponent.new()
	hurtbox.collision_layer = 1 << 7      # enemy_hurtbox
	hurtbox.collision_mask = 0
	add_child(hurtbox)
	hurtbox.setup(self, data.body_size, Vector2(0, -data.body_size.y / 2.0))
	_hitbox = HitboxComponent.new()
	_hitbox.collision_layer = 1 << 5      # enemy_hitbox
	_hitbox.collision_mask = 1 << 6       # player_hurtbox
	add_child(_hitbox)
	_hitbox.hit_landed.connect(func(_t: HurtboxComponent, i: HitInfo) -> void: hitstop = i.attack.hitstop)


func _physics_process(delta: float) -> void:
	_frames_since_hit += 1
	_attack_timer = maxf(0.0, _attack_timer - delta)
	if _flash > 0:
		_flash -= 1
	if data.regen_when_idle and _frames_since_hit == IDLE_REGEN_FRAMES:
		hp.refill()
	if hitstop > 0:
		hitstop -= 1
		queue_redraw()
		return
	state_frame += 1
	match state:
		State.IDLE: _ground_physics(delta)
		State.PATROL: _state_patrol(delta)
		State.CHASE: _state_chase(delta)
		State.ATTACK: _state_attack(delta)
		State.HITSTUN: _state_hitstun(delta)
		State.LAUNCHED: _state_launched(delta)
		State.KNOCKDOWN: _state_knockdown(delta)
		State.GETUP: _state_getup(delta)
		State.DEAD: _state_dead()
	move_and_slide()
	queue_redraw()


# --- IA ----------------------------------------------------------------------

func _target() -> Node2D:
	return get_tree().get_first_node_in_group(&"player") as Node2D


func _state_patrol(delta: float) -> void:
	velocity.x = _patrol_dir * data.move_speed * 0.5
	facing = _patrol_dir
	if absf(position.x - _home_x) > PATROL_RANGE and signf(position.x - _home_x) == _patrol_dir:
		_patrol_dir = -_patrol_dir
	if is_on_wall():
		_patrol_dir = -_patrol_dir
	_apply_gravity(delta, 1.0)
	var t := _target()
	if t and position.distance_to(t.position) < data.aggro_range:
		_set_state(State.CHASE)


func _state_chase(delta: float) -> void:
	var t := _target()
	if t == null or position.distance_to(t.position) > data.aggro_range * 1.4:
		_set_state(State.PATROL)
		return
	var dx := t.position.x - position.x
	facing = signf(dx) if dx != 0.0 else facing
	if absf(dx) <= data.attack_range and absf(t.position.y - position.y) < 120.0:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		if _attack and _attack_timer <= 0.0 and is_on_floor():
			_start_attack()
	else:
		velocity.x = facing * data.move_speed
	_apply_gravity(delta, 1.0)


func _start_attack() -> void:
	_set_state(State.ATTACK)
	_hitbox.begin(_attack, facing)


func _state_attack(delta: float) -> void:
	var f := state_frame
	var active := _attack.is_active_frame(f) and _attack_uses_hitbox()
	if active != _hitbox.is_active():
		_hitbox.set_active(active)
	if f == _attack.startup:
		_on_attack_released()
	if _attack.is_active_frame(f) and _attack.lunge.x != 0.0:
		velocity.x = _attack.lunge.x * facing
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	_apply_gravity(delta, 1.0)
	if f >= _attack.total_frames():
		_end_attack()


func _end_attack() -> void:
	_hitbox.end()
	_attack_timer = data.attack_cooldown
	_set_state(State.CHASE)


## O ataque atual usa a hitbox do corpo? Ataques que so atiram dizem que nao.
func _attack_uses_hitbox() -> bool:
	return data.projectile_speed == Vector2.ZERO


## Primeiro quadro ativo: atiradores soltam o projetil aqui.
func _on_attack_released() -> void:
	if data.projectile_speed != Vector2.ZERO:
		_fire(data.projectile_speed, data.projectile_gravity, data.projectile_visual, Vector2(_attack.hitbox_offset.x * facing, _attack.hitbox_offset.y))


func _fire(speed: Vector2, grav: float, visual: StringName, offset: Vector2) -> Projectile:
	var p := Projectile.launch(get_parent(), _attack, stats, global_position + offset, Vector2(speed.x * facing, speed.y), visual)
	p.gravity = grav
	return p


# --- Reacoes -----------------------------------------------------------------

func get_combat_stats() -> DerivedStats:
	return stats


## Chamado pela hurtbox. Retorna false quando o golpe nao conta
## (morto ou juggle esgotado).
func on_hit(info: HitInfo) -> bool:
	if state == State.DEAD:
		return false
	var airborne := state == State.LAUNCHED or (not is_on_floor() and state != State.KNOCKDOWN)
	if airborne and not juggle.register_hit():
		return false
	hp.damage(info.damage)
	total_damage_taken += info.damage
	_frames_since_hit = 0
	_flash = 6
	hitstop = info.attack.hitstop
	if hp.is_empty():
		_die(info)
		return true
	if _has_super_armor() and not airborne:
		return true
	if data.poise_hits > 0 and not airborne:
		_poise += 1
		if _poise < data.poise_hits:
			return true
		_poise = 0
		if state == State.ATTACK:
			_hitbox.end()
		velocity.x = 0.0
		_stun_frames = data.stagger_frames
		_set_state(State.HITSTUN)
		_staggered = true
		return true
	if state == State.ATTACK:
		_hitbox.end()
	_apply_reaction(info, airborne)
	return true


func _apply_reaction(info: HitInfo, airborne: bool) -> void:
	var push := info.pushed() * Vector2(data.knockback_scale, 1.0)
	facing = -info.direction
	_stun_frames = info.attack.hitstun
	match info.attack.reaction:
		AttackData.Reaction.LAUNCH:
			_launch(Vector2(push.x, push.y * lerpf(1.0, data.knockback_scale, 0.5)), airborne, true)
		AttackData.Reaction.KNOCKDOWN:
			_launch(push, airborne, true)
		AttackData.Reaction.KNOCKBACK:
			if push.y < 0.0 or airborne:
				_launch(push, airborne, airborne)
			else:
				velocity = push
				_set_state(State.HITSTUN)
		_:
			if airborne:
				velocity = Vector2(push.x, minf(push.y, AIR_POP))
				_knockdown_on_land = true
				_set_state(State.LAUNCHED)
			else:
				velocity = Vector2(push.x, 0.0)
				_set_state(State.HITSTUN)


func _launch(push: Vector2, already_airborne: bool, knockdown_on_land: bool) -> void:
	_knockdown_on_land = knockdown_on_land or already_airborne
	if not already_airborne:
		juggle.start()
		juggle.register_hit()
	velocity = push
	position.y -= 2.0
	_set_state(State.LAUNCHED)


func _has_super_armor() -> bool:
	return data.super_armor_when_attacking and state == State.ATTACK


func _state_hitstun(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	_apply_gravity(delta, 1.0)
	if state_frame >= _stun_frames:
		_set_state(State.CHASE if data.behavior != EnemyData.Behavior.NONE else State.IDLE)


func _state_launched(delta: float) -> void:
	_apply_gravity(delta, juggle.gravity_multiplier())
	if is_on_floor() and state_frame > 2 and velocity.y >= 0.0:
		juggle.land()
		velocity.x *= 0.3
		if _knockdown_on_land:
			_set_state(State.KNOCKDOWN)
		else:
			_stun_frames = 8
			_set_state(State.HITSTUN)


func _state_knockdown(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	_apply_gravity(delta, 1.0)
	hurtbox.invulnerable_frames = maxi(hurtbox.invulnerable_frames, 2)
	if state_frame >= KNOCKDOWN_FRAMES:
		hurtbox.invulnerable_frames = GETUP_IFRAMES
		_set_state(State.GETUP)


func _state_getup(delta: float) -> void:
	_ground_physics(delta)
	if state_frame >= GETUP_IFRAMES:
		_set_state(State.CHASE if data.behavior != EnemyData.Behavior.NONE else State.IDLE)


func _die(info: HitInfo) -> void:
	_hitbox.end()
	velocity = Vector2(info.direction * 300.0, -400.0)
	_set_state(State.DEAD)
	collision_mask = 1 << 0
	EventBus.actor_died.emit(self)
	died.emit(self)


func _state_dead() -> void:
	_apply_gravity(get_physics_process_delta_time(), 1.0)
	modulate.a = 1.0 - float(state_frame) / DEAD_FRAMES
	if state_frame >= DEAD_FRAMES:
		queue_free()


# --- Utilitarios -------------------------------------------------------------

func _set_state(s: State) -> void:
	_staggered = false
	state = s
	state_frame = 0


func _ground_physics(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
	_apply_gravity(delta, 1.0)


func _apply_gravity(delta: float, mult: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * mult * delta, MAX_FALL)


func is_dead() -> bool:
	return state == State.DEAD


## Ataque em andamento (para o visual escolher a pose).
func current_attack() -> AttackData:
	return _attack if state == State.ATTACK else null


## Atordoado pela quebra de resistencia (visual mostra olhos tontos).
func is_staggered() -> bool:
	return _staggered


# --- Visual provisorio -------------------------------------------------------

func _draw() -> void:
	var size := data.body_size
	var color := data.color
	if state == State.ATTACK and state_frame < _attack.startup and (state_frame / 4) % 2 == 0:
		color = color.lightened(0.6)   # telegrafia do ataque
	if _flash > 0:
		color = Color.WHITE
	if not show_placeholder:
		_draw_hp_bar(size)
		return
	if _has_super_armor():
		draw_rect(Rect2(Vector2(-size.x / 2.0, -size.y), size).grow(5), Color(1, 0.6, 0.1), false, 3.0)
	var rect := Rect2(Vector2(-size.x / 2.0, -size.y), size)
	if state == State.KNOCKDOWN:
		rect = Rect2(Vector2(-size.y / 2.0, -size.x * 0.6), Vector2(size.y, size.x * 0.6))
	draw_rect(rect, color)
	if state != State.KNOCKDOWN:
		draw_rect(Rect2(Vector2(facing * size.x * 0.25 - 5.0, -size.y + 16.0), Vector2(10, 10)), Color(0.1, 0.1, 0.15))
	_draw_hp_bar(size)


func _draw_hp_bar(size: Vector2) -> void:
	# Boneco nao mostra barra; chefe usa a barra grande no alto da tela.
	if not data.regen_when_idle and data.behavior != EnemyData.Behavior.BOSS:
		var w := size.x
		draw_rect(Rect2(Vector2(-w / 2.0, -size.y - 18.0), Vector2(w, 6)), Color(0.15, 0.15, 0.15))
		draw_rect(Rect2(Vector2(-w / 2.0, -size.y - 18.0), Vector2(w * hp.ratio(), 6)), Color(0.9, 0.3, 0.3))


## Telegrafia do ataque (piscar antes do golpe). Usado pelo visual.
func is_telegraphing() -> bool:
	return state == State.ATTACK and _attack != null and state_frame < _attack.startup


func is_flashing() -> bool:
	return _flash > 0
