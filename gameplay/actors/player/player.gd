## Personagem jogavel. Movimento (andar, pular, descer plataforma, dash,
## esquiva) e combate (auto ataque, skills, especial, combo cancel com buffer).
## Le comandos do CommandBus, nunca o teclado direto. Os atributos vem de fora
## (apply_derived) e as skills por ID (set_skills); quem liga isso ao
## personagem salvo e o CharacterLink.
class_name Player
extends CharacterBody2D

signal died
## O jogador apertou o atalho de pocao; quem tem o inventario decide.
signal potion_requested(hp: bool)
signal state_changed(new_state: State)
## Apertou interagir (portais, NPCs). Quem estiver perto decide.
signal interact_requested

enum State { FREE, DASH, DODGE, ATTACK, HITSTUN }

const A := InputCommand.Action
const P := CancelRules.Priority
## Corpo do tamanho do visual do Art Bible (~200 px de altura na escala 1x).
const BODY_SIZE := Vector2(64, 170)
const GROUND_CHAIN: Array[StringName] = [&"attack.sword_ground_1", &"attack.sword_ground_2", &"attack.sword_ground_3"]
const AIR_CHAIN: Array[StringName] = [&"attack.sword_air_1", &"attack.sword_air_2"]
## Ordem de prioridade para escolher qual acao vai para o buffer.
const BUFFER_ORDER: Array[InputCommand.Action] = [A.SPECIAL, A.DODGE, A.DASH, A.SKILL_1, A.SKILL_2, A.SKILL_3, A.SKILL_4, A.ATTACK, A.JUMP, A.DROP]
const POTION_COOLDOWN := 1.0
const CHAIN_RESET_FRAMES := 30
const ATTACK_AIR_GRAVITY := 0.35
const OUT_OF_COMBAT_FRAMES := 300
## A barra so esvazia fora de combate e enquanto nao estiver cheia.
const ENERGY_DECAY_PER_SECOND := 2.0
const ENERGY_ON_DAMAGE_TAKEN := 6.0

@export var player_id: int = 1
## Skills equipadas (IDs de SkillData; um AttackData direto tambem serve).
@export var loadout: Array[StringName] = [&"skill.rising_slash", &"skill.charge", &"", &""]
@export var special_id: StringName = &"skill.fury_blade"
## Nivel de cada skill. Vazio = todas no nivel 1 (sala de treino, testes).
var skill_levels: Dictionary = {}

var move: MovementData
var stats := DerivedStats.new()
var hp := ResourcePool.new(300.0)
var mp := ResourcePool.new(60.0, -1.0, 2.0)
var dead := false
var energy := ResourcePool.new(100.0, 0.0)
var hurtbox: HurtboxComponent

var state: State = State.FREE
var facing: float = 1.0
var state_frame: int = 0
var hitstop: int = 0

## Fonte dos comandos: qualquer objeto com build() -> InputCommand.
## No jogo e o PlayerInput; nos testes, uma sequencia roteirizada.
var input_source: Object = PlayerInput.new()
var _cmd := InputCommand.new()
var _buffer: InputCommand.Action = A.NONE
var _buffer_frames: int = 0
var _coyote: int = 0
var _air_dash_used := false
var _drop_frames: int = 0
var _attack: AttackData
var _attack_priority: CancelRules.Priority = P.NONE
var _chain_next: int = 0
var _chain_air := false
var _chain_timer: int = 0
var _cooldowns: Dictionary = {}   # StringName -> segundos restantes
var _stun_frames: int = 0
## O ultimo golpe recebido derruba (knockdown ou lancamento).
var _knocked := false
var _combat_frames: int = OUT_OF_COMBAT_FRAMES
var _hitbox: HitboxComponent
var _spawn: Vector2
var _last_state: State = State.FREE


func _ready() -> void:
	move = DataRegistry.get_data(&"movement.player") as MovementData
	stats.attack = 20.0
	stats.max_hp = 300.0
	stats.max_mp = 60.0
	stats.mp_regen = 2.0
	_spawn = position
	add_to_group(&"player")
	_setup_body()
	CommandBus.command_submitted.connect(_on_command)
	hp.depleted.connect(_on_hp_depleted)


func _setup_body() -> void:
	collision_layer = 1 << 2            # player
	collision_mask = (1 << 0) | (1 << 1)  # world + platform
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = BODY_SIZE
	shape.shape = rect
	shape.position = Vector2(0, -BODY_SIZE.y / 2.0)
	add_child(shape)
	hurtbox = HurtboxComponent.new()
	hurtbox.collision_layer = 1 << 6    # player_hurtbox
	hurtbox.collision_mask = 0
	add_child(hurtbox)
	hurtbox.setup(self, BODY_SIZE * 0.9, Vector2(0, -BODY_SIZE.y / 2.0))
	_hitbox = HitboxComponent.new()
	_hitbox.collision_layer = 1 << 4    # player_hitbox
	_hitbox.collision_mask = 1 << 7     # enemy_hurtbox
	add_child(_hitbox)
	_hitbox.hit_landed.connect(_on_hit_landed)


func _on_command(id: int, command: InputCommand) -> void:
	if id == player_id:
		_cmd = command


func _physics_process(delta: float) -> void:
	CommandBus.submit(player_id, input_source.call(&"build"))
	_tick_timers(delta)
	if dead:
		return
	_check_potions()
	if hitstop > 0:
		hitstop -= 1
		return
	_read_buffer()
	state_frame += 1
	match state:
		State.FREE: _state_free(delta)
		State.DASH: _state_dash()
		State.DODGE: _state_dodge(delta)
		State.ATTACK: _state_attack(delta)
		State.HITSTUN: _state_hitstun(delta)
	_update_drop()
	move_and_slide()
	if state != _last_state:
		_last_state = state
		state_changed.emit(state)
	queue_redraw()


# --- Estados -----------------------------------------------------------------

func _state_free(delta: float) -> void:
	var on_floor := is_grounded()
	if on_floor:
		_coyote = move.coyote_frames
		_air_dash_used = false
	elif _coyote > 0:
		_coyote -= 1
	var accel := move.acceleration * (1.0 if on_floor else move.air_control)
	if _cmd.move_x != 0.0:
		velocity.x = move_toward(velocity.x, _cmd.move_x * move.run_speed * stats.move_speed, accel * delta)
		facing = signf(_cmd.move_x)
	else:
		var fric := move.friction if on_floor else move.friction * 0.3
		velocity.x = move_toward(velocity.x, 0.0, fric * delta)
	_apply_gravity(delta, 1.0)
	var min_jump := -move.jump_velocity * move.min_jump_ratio
	if not on_floor and not _cmd.jump_held and velocity.y < min_jump:
		velocity.y = min_jump
	_try_buffered()


func _state_dash() -> void:
	velocity.y = 0.0
	var slow := state_frame > move.dash_frames - 3
	velocity.x = facing * move.dash_speed * (0.6 if slow else 1.0)
	if state_frame >= move.dash_cancel_from and _try_buffered():
		return
	if state_frame >= move.dash_frames:
		velocity.x *= 0.5
		state = State.FREE


func _state_dodge(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, move.dodge_speed * 2.0 * delta)
	_apply_gravity(delta, 1.0)
	if state_frame >= move.dodge_cancel_from and _try_buffered():
		return
	if state_frame >= move.dodge_frames:
		state = State.FREE


func _state_attack(delta: float) -> void:
	var f := state_frame
	var active := _attack.is_active_frame(f)
	if active != _hitbox.is_active():
		_hitbox.set_active(active)
	# O avanco acontece nos quadros ativos (e 2 antes), para a hitbox acompanhar o corpo.
	if f >= _attack.startup - 2 and f < _attack.startup + _attack.active and _attack.lunge.x != 0.0:
		velocity.x = _attack.lunge.x * facing
	else:
		velocity.x = move_toward(velocity.x, 0.0, move.friction * delta)
	if not is_on_floor():
		_apply_gravity(delta, ATTACK_AIR_GRAVITY)
	if f >= _attack.cancel_from and _try_buffered():
		return
	if f >= _attack.total_frames():
		_end_attack()
		state = State.FREE


func _state_hitstun(delta: float) -> void:
	_apply_gravity(delta, 1.0)
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, move.friction * 0.5 * delta)
	if _try_buffered():
		return
	var recovered := state_frame >= _stun_frames
	if recovered and (is_on_floor() or state_frame > _stun_frames + 30):
		state = State.FREE
		hurtbox.invulnerable_frames = 20


# --- Acoes -------------------------------------------------------------------

func _read_buffer() -> void:
	for action in BUFFER_ORDER:
		if _cmd.has(action):
			_buffer = action
			_buffer_frames = move.input_buffer_frames
			return
	if _buffer_frames > 0:
		_buffer_frames -= 1
		if _buffer_frames == 0:
			_buffer = A.NONE


func _try_buffered() -> bool:
	if _buffer == A.NONE:
		return false
	if _try_action(_buffer):
		_buffer = A.NONE
		_buffer_frames = 0
		return true
	return false


func _try_action(action: InputCommand.Action) -> bool:
	match action:
		A.JUMP: return _try_jump()
		A.DROP: return _try_drop()
		A.ATTACK: return _try_auto_attack()
		A.DASH: return _try_dash()
		A.DODGE: return _try_dodge()
		A.SPECIAL: return _try_skill(special_id, P.SPECIAL)
		A.SKILL_1: return _try_skill(loadout[0], P.SKILL)
		A.SKILL_2: return _try_skill(loadout[1], P.SKILL)
		A.SKILL_3: return _try_skill(loadout[2], P.SKILL)
		A.SKILL_4: return _try_skill(loadout[3], P.SKILL)
	return false


func _current_priority() -> CancelRules.Priority:
	match state:
		State.ATTACK: return _attack_priority
		State.DASH: return P.DASH
		State.DODGE: return P.DODGE
	return P.NONE


func _in_cancel_window() -> bool:
	match state:
		State.ATTACK: return state_frame >= _attack.cancel_from
		State.DASH: return state_frame >= move.dash_cancel_from
		State.DODGE: return state_frame >= move.dodge_cancel_from
	return true


func _can_start(priority: CancelRules.Priority) -> bool:
	if state == State.HITSTUN:
		return CancelRules.can_break_hitstun(priority, energy.is_full())
	return CancelRules.can_cancel(_current_priority(), _in_cancel_window(), priority)


func _try_jump() -> bool:
	if not _can_start(P.AUTO):
		return false
	if _cmd.down_held and _try_drop():
		return true
	if not (is_grounded() or _coyote > 0):
		return false
	_leave_current_action()
	velocity.y = -move.jump_velocity
	_coyote = 0
	return true


## Desce de uma plataforma fina (S no teclado; baixo + A no controle).
func _try_drop() -> bool:
	if not _can_start(P.AUTO) or not is_on_floor() or not _standing_on_platform():
		return false
	_leave_current_action()
	_drop_frames = 14
	set_collision_mask_value(2, false)
	position.y += 2.0
	return true


func _try_auto_attack() -> bool:
	var in_air := not is_on_floor()
	var chain := AIR_CHAIN if in_air else GROUND_CHAIN
	var index := _chain_next if (_chain_timer > 0 or state == State.ATTACK) and _chain_air == in_air else 0
	if index >= chain.size():
		index = 0
	if not _try_attack(chain[index], P.AUTO):
		return false
	_chain_next = index + 1
	_chain_air = in_air
	return true


## Resolve a skill para o ataque dela e aplica nivel (dano e recarga).
func _try_skill(id: StringName, priority: CancelRules.Priority) -> bool:
	if id == &"":
		return false
	var def := DataRegistry.get_data(id)
	if def is AttackData:
		return _try_attack(id, priority)
	var skill := def as SkillData
	if skill == null or skill.kind == SkillData.Kind.PASSIVE:
		return false
	var lv := skill_level(id)
	if lv <= 0:
		return false
	var cd_cut := skill.cooldown_per_level * (lv - 1)
	return _try_attack(skill.attack_id, priority, skill.damage_multiplier(lv), id, cd_cut)


func skill_level(id: StringName) -> int:
	if skill_levels.is_empty():
		return 1
	return int(skill_levels.get(id, 0))


## Dados do ataque de um slot (para a HUD): aceita ID de skill ou de ataque.
func attack_for_slot(id: StringName) -> AttackData:
	var def := DataRegistry.get_data(id)
	if def is SkillData:
		return DataRegistry.get_data((def as SkillData).attack_id) as AttackData
	return def as AttackData


## [param cooldown_key] e o ID usado na recarga (a skill, para a HUD achar).
func _try_attack(id: StringName, priority: CancelRules.Priority, multiplier: float = 1.0,
		cooldown_key: StringName = &"", cooldown_cut: float = 0.0) -> bool:
	var data := DataRegistry.get_data(id) as AttackData
	if data == null:
		return false
	if cooldown_key == &"":
		cooldown_key = id
	if not is_on_floor() and not data.usable_in_air and data.kind != AttackData.Kind.SPECIAL:
		return false
	if _cooldowns.get(cooldown_key, 0.0) > 0.0 or not _can_start(priority):
		return false
	if not mp.can_spend(data.mp_cost) or not energy.can_spend(data.energy_cost):
		return false
	mp.spend(data.mp_cost)
	energy.spend(data.energy_cost)
	if data.cooldown > 0.0:
		var cd := (data.cooldown - cooldown_cut) * (1.0 - stats.cooldown_reduction)
		_cooldowns[cooldown_key] = maxf(0.5, cd)
	_start_attack(data, priority, multiplier)
	return true


func _start_attack(data: AttackData, priority: CancelRules.Priority, multiplier: float = 1.0) -> void:
	_leave_current_action()
	if _cmd.move_x != 0.0:
		facing = signf(_cmd.move_x)
	if priority != P.AUTO:
		_chain_next = 0
	state = State.ATTACK
	state_frame = 0
	_attack = data
	_attack_priority = priority
	_hitbox.begin(data, facing, multiplier)
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity.y = minf(velocity.y, 0.0) * 0.3
	if priority == P.SPECIAL:
		hurtbox.invulnerable_frames = data.startup + data.active


func _end_attack() -> void:
	_hitbox.end()
	_chain_timer = CHAIN_RESET_FRAMES


func _try_dash() -> bool:
	if _cooldowns.get(&"dash", 0.0) > 0.0:
		return false
	if not is_on_floor() and _air_dash_used:
		return false
	if not _can_start(P.DASH):
		return false
	_leave_current_action()
	_chain_next = 0
	if _cmd.move_x != 0.0:
		facing = signf(_cmd.move_x)
	state = State.DASH
	state_frame = 0
	velocity = Vector2(facing * move.dash_speed, 0.0)
	_cooldowns[&"dash"] = move.dash_cooldown
	if not is_on_floor():
		_air_dash_used = true
	return true


func _try_dodge() -> bool:
	var on_cooldown: bool = _cooldowns.get(&"dodge", 0.0) > 0.0
	if on_cooldown and not energy.can_spend(move.dodge_energy_cost):
		return false
	if not _can_start(P.DODGE):
		return false
	if on_cooldown:
		energy.spend(move.dodge_energy_cost)
	else:
		_cooldowns[&"dodge"] = move.dodge_cooldown
	_leave_current_action()
	_chain_next = 0
	var dir := signf(_cmd.move_x) if _cmd.move_x != 0.0 else -facing
	state = State.DODGE
	state_frame = 0
	velocity.x = dir * move.dodge_speed
	hurtbox.invulnerable_frames = move.dodge_iframes
	return true


func _leave_current_action() -> void:
	if state == State.ATTACK:
		_end_attack()
	state = State.FREE
	state_frame = 0


# --- Combate -----------------------------------------------------------------

func get_combat_stats() -> DerivedStats:
	return stats


## Chamado pela hurtbox quando um golpe acerta o jogador.
func on_hit(info: HitInfo) -> bool:
	hp.damage(info.damage)
	energy.add(ENERGY_ON_DAMAGE_TAKEN)
	_combat_frames = 0
	_leave_current_action()
	state = State.HITSTUN
	_stun_frames = info.attack.hitstun
	_knocked = info.attack.reaction in [AttackData.Reaction.KNOCKDOWN, AttackData.Reaction.LAUNCH]
	if info.attack.reaction == AttackData.Reaction.KNOCKDOWN:
		_stun_frames += 20
	velocity = info.pushed()
	hitstop = info.attack.hitstop
	EventBus.camera_shake.emit(8.0, 10)
	return true


func _on_hit_landed(_target: HurtboxComponent, info: HitInfo) -> void:
	energy.add(info.attack.energy_gain * stats.energy_gain)
	_combat_frames = 0
	hitstop = info.attack.hitstop
	EventBus.camera_shake.emit(2.0 + info.attack.hitstop, info.attack.hitstop + 2)


## HP zerou: para tudo e avisa. Quem ouve aplica a penalidade e chama respawn().
func _on_hp_depleted() -> void:
	if dead:
		return
	dead = true
	_leave_current_action()
	velocity = Vector2.ZERO
	died.emit()


## Volta ao ponto de entrada com HP e MP cheios.
func respawn() -> void:
	dead = false
	hp.refill()
	mp.refill()
	position = _spawn
	velocity = Vector2.ZERO
	_leave_current_action()
	hurtbox.invulnerable_frames = 90


func set_spawn(point: Vector2) -> void:
	_spawn = point


# --- Atributos e skills vindos do personagem ----------------------------------

## Aplica atributos derivados. HP e MP mantem a proporcao atual.
func apply_derived(d: DerivedStats) -> void:
	stats = d
	_resize_pool(hp, d.max_hp)
	_resize_pool(mp, d.max_mp)
	hp.regen_per_second = d.hp_regen
	mp.regen_per_second = d.mp_regen


func set_skills(p_loadout: Array[StringName], p_special: StringName, p_levels: Dictionary) -> void:
	loadout = p_loadout.duplicate()
	special_id = p_special
	skill_levels = p_levels.duplicate()


func heal(hp_ratio: float, mp_ratio: float) -> void:
	hp.add(hp.maximum * hp_ratio)
	mp.add(mp.maximum * mp_ratio)


func _resize_pool(pool: ResourcePool, new_max: float) -> void:
	var ratio := pool.ratio()
	pool.maximum = maxf(1.0, new_max)
	pool.current = clampf(pool.maximum * ratio, 1.0 if not pool.is_empty() else 0.0, pool.maximum)
	pool.changed.emit(pool.current, pool.maximum)


func _check_potions() -> void:
	if _cmd.has(A.INTERACT):
		interact_requested.emit()
	for action: InputCommand.Action in [A.POTION_HP, A.POTION_MP]:
		if _cmd.has(action) and _cooldowns.get(&"potion", 0.0) <= 0.0:
			_cooldowns[&"potion"] = POTION_COOLDOWN
			potion_requested.emit(action == A.POTION_HP)


# --- Utilitarios -------------------------------------------------------------

func _apply_gravity(delta: float, mult: float) -> void:
	velocity.y = minf(velocity.y + move.gravity * mult * delta, move.max_fall_speed)


## No chao: is_on_floor() ou um teste de 4 px para baixo (mais robusto quando
## o quadro de fisica nao registrou o contato).
func is_grounded() -> bool:
	return is_on_floor() or (velocity.y >= 0.0 and test_move(global_transform, Vector2(0, 4)))


func _standing_on_platform() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var body := c.get_collider() as CollisionObject2D
		if body and c.get_normal().y < -0.5 and body.get_collision_layer_value(2):
			return true
	return false


func _update_drop() -> void:
	if _drop_frames > 0:
		_drop_frames -= 1
		if _drop_frames == 0:
			set_collision_mask_value(2, true)


func _tick_timers(delta: float) -> void:
	for id: StringName in _cooldowns.keys():
		_cooldowns[id] = maxf(0.0, _cooldowns[id] - delta)
	mp.tick(delta)
	if not dead:
		hp.tick(delta)
	if state != State.ATTACK and _chain_timer > 0:
		_chain_timer -= 1
	_combat_frames += 1
	if _combat_frames > OUT_OF_COMBAT_FRAMES and not energy.is_full():
		energy.damage(ENERGY_DECAY_PER_SECOND * delta)


func get_cooldown_left(id: StringName) -> float:
	return _cooldowns.get(id, 0.0)


## ID do ataque atual (vazio se nao estiver atacando).
func current_attack_id() -> StringName:
	return _attack.id if state == State.ATTACK and _attack else &""


## Ataque em andamento (null fora de ataque). Usado pelo visual.
## Caido por um golpe forte (o visual mostra derrubado e depois levantar).
func is_knocked_down() -> bool:
	return state == State.HITSTUN and _knocked


func current_attack() -> AttackData:
	return _attack if state == State.ATTACK else null


func is_attacking() -> bool:
	return state == State.ATTACK


# --- Visual provisorio -------------------------------------------------------

## Desliga as formas provisorias quando ha um visual de verdade.
var show_placeholder := true


func _draw() -> void:
	if not show_placeholder:
		_draw_debug_hitbox()
		return
	var color := Color(0.85, 0.9, 1.0)
	match state:
		State.ATTACK: color = Color(1.0, 0.85, 0.5)
		State.DASH: color = Color(0.5, 0.8, 1.0)
		State.DODGE: color = Color(0.7, 0.7, 1.0, 0.5)
		State.HITSTUN: color = Color(1.0, 0.4, 0.4)
	if hurtbox and hurtbox.is_invulnerable() and state != State.DODGE:
		color.a = 0.55
	var body := Rect2(Vector2(-BODY_SIZE.x / 2.0, -BODY_SIZE.y), BODY_SIZE)
	draw_rect(body, color)
	if energy.is_full():
		draw_rect(body.grow(4), Color(1, 0.9, 0.2), false, 3.0)
	draw_rect(Rect2(Vector2(facing * 12.0 - 5.0, -BODY_SIZE.y + 18.0), Vector2(10, 10)), Color(0.1, 0.1, 0.15))
	_draw_debug_hitbox()


func _draw_debug_hitbox() -> void:
	if state == State.ATTACK and _attack.is_active_frame(state_frame) and (show_placeholder or HitboxComponent.debug_draw):
		var size := _attack.hitbox_size
		var center := Vector2(_attack.hitbox_offset.x * facing, _attack.hitbox_offset.y)
		draw_rect(Rect2(center - size / 2.0, size), Color(1, 1, 1, 0.35))
