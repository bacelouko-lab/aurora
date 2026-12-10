## Jogador 3D (2.5D): anda e pula no plano X/Y com o eixo Z travado, faz o
## combo de espada com tempos do AttackData e acerta alvos do grupo
## "hurtable3d". Le so InputCommand, como o jogador 2D.
class_name Player3D
extends CharacterBody3D

signal attack_started(attack: AttackData, step: int)
signal hit_landed(target: Node3D, at: Vector3, result: DamageFormula.Result, attack: AttackData)
signal jumped
signal landed

const A := InputCommand.Action
const GROUP_TARGETS := &"hurtable3d"
const MOVEMENT_ID := &"movement.player"

var visual: CharacterModel3D
var facing: float = 1.0
var combo: ComboChain
var move: MovementData
var ppm: float = 100.0
var _family: StringName = &""
var _input := PlayerInput.new()
var _hitstop := 0
var _hit_this_attack: Array[Node3D] = []
var _was_on_floor := true
var _rng := SeededRng.new(7)


func _init() -> void:
	axis_lock_linear_z = true
	floor_snap_length = 0.2
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.5
	shape.shape = capsule
	shape.position.y = 0.75
	add_child(shape)


func setup(body: CharacterModelData, lookup: Callable) -> void:
	move = lookup.call(MOVEMENT_ID) as MovementData
	ppm = GameState.balance.pixels_per_meter
	visual = CharacterModel3D.new()
	visual.name = "Visual"
	add_child(visual)
	visual.setup(body, lookup)
	CommandBus.command_submitted.connect(_on_command)


func _physics_process(_delta: float) -> void:
	CommandBus.submit(0, _input.build())


func _on_command(player_id: int, cmd: InputCommand) -> void:
	if player_id == 0:
		step(cmd, get_physics_process_delta_time())


## Um quadro de simulacao a partir do comando.
func step(cmd: InputCommand, delta: float) -> void:
	_sync_combo()
	if _hitstop > 0:
		_hitstop -= 1
		visual.set_frozen(_hitstop > 0)
		return
	if cmd.has(A.ATTACK) and is_on_floor() and combo.press():
		_start_attack()
	for ev: ComboChain.Event in combo.tick():
		if ev == ComboChain.Event.STARTED:
			_start_attack()
	if combo.is_active():
		_try_hits()
	_move(cmd, delta)
	_animate()


func _move(cmd: InputCommand, delta: float) -> void:
	var speed := move.run_speed / ppm
	if combo.is_busy():
		velocity.x = _lunge_speed()
	else:
		var target := cmd.move_x * speed
		var accel := (move.acceleration if is_on_floor() else move.acceleration * move.air_control) / ppm
		velocity.x = move_toward(velocity.x, target, accel * delta)
		if cmd.move_x != 0.0:
			facing = signf(cmd.move_x)
	if is_on_floor() and cmd.has(A.JUMP) and not combo.is_busy():
		velocity.y = move.jump_velocity / ppm
		jumped.emit()
	elif not is_on_floor():
		velocity.y = maxf(velocity.y - move.gravity / ppm * delta, -move.max_fall_speed / ppm)
	velocity.z = 0.0
	move_and_slide()
	if is_on_floor() and not _was_on_floor:
		landed.emit()
	_was_on_floor = is_on_floor()


## Avanco do golpe: forte no inicio, some ate o fim dos quadros ativos.
func _lunge_speed() -> float:
	var atk := combo.current()
	var span := float(atk.startup + atk.active)
	var t := clampf(combo.frame / span, 0.0, 1.0)
	return facing * atk.lunge.x / ppm * (1.0 - t)


func _start_attack() -> void:
	_hit_this_attack.clear()
	var atk := combo.current()
	var steps: Array = visual.body.combos.get(_family, [])
	visual.play_combo_step(steps[combo.step] as Dictionary, atk)
	attack_started.emit(atk, combo.step)


func _animate() -> void:
	visual.set_facing(facing)
	if combo.is_busy():
		return
	if not is_on_floor():
		visual.play_air(velocity.y > 0.0)
	elif absf(velocity.x) > 0.3:
		visual.play_run()
	else:
		visual.play_idle()


## Retangulo do golpe no plano X/Y, em metros.
func hitbox_rect(atk: AttackData) -> Rect2:
	var size := atk.hitbox_size / ppm
	var center := Vector2(position.x + facing * atk.hitbox_offset.x / ppm, position.y - atk.hitbox_offset.y / ppm)
	return Rect2(center - size * 0.5, size)


func _try_hits() -> void:
	var atk := combo.current()
	var box := hitbox_rect(atk)
	for node: Node in get_tree().get_nodes_in_group(GROUP_TARGETS):
		var target := node as Node3D
		if target in _hit_this_attack or not box.intersects(target.call(&"body_rect") as Rect2):
			continue
		_hit_this_attack.append(target)
		var def := target.get(&"stats") as DerivedStats
		var res := DamageFormula.compute(GameState.derived, def, atk, _rng)
		target.call(&"take_hit", atk, facing, res, ppm)
		_hitstop = atk.hitstop + (3 if res.is_crit else 0)
		visual.set_frozen(true)
		var at := Vector3(clampf(target.position.x, box.position.x, box.end.x), box.get_center().y, 0.3)
		hit_landed.emit(target, at, res, atk)


## Recria o combo quando a familia da arma muda.
func _sync_combo() -> void:
	var family := visual.appearance.weapon_family
	if family == &"" or not visual.body.combos.has(family):
		family = visual.body.default_family
	if family == _family and combo:
		return
	_family = family
	var chain: Array[AttackData] = []
	for id: StringName in visual.body.combo_attack_ids(family):
		chain.append(GameState.lookup(id) as AttackData)
	combo = ComboChain.new(chain)


# --- Leitura para o HUD de combate (mesma interface do Player 2D) ---------

var hp := ResourcePool.new(300.0)
var mp := ResourcePool.new(60.0, -1.0, 2.0)
var energy := ResourcePool.new(100.0, 0.0)
var loadout: Array[StringName] = [&"skill.rising_slash", &"skill.charge", &"", &""]
var special_id: StringName = &"skill.fury_blade"


func skill_level(id: StringName) -> int:
	return GameState.character.skill_level(id) if GameState.character else 0


func attack_for_slot(_id: StringName) -> AttackData:
	return null


func get_cooldown_left(_id: StringName) -> float:
	return 0.0
