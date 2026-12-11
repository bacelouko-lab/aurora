## Visual do jogador feito so com codigo: le o estado do Player (sem mudar
## regra nenhuma) e anima o ApprenticeRig com curvas, molas e squash and stretch.
## - golpes seguem os quadros do AttackData: antecipacao, corte explosivo,
##   continuacao; o rastro da espada e amostrado varias vezes por quadro;
## - hit-stop congela a pose no impacto; dano faz tremer e piscar;
## - cabelo e aba da tunica tem fisica de mola; pes levantam poeira (sinais abaixo).
class_name ApprenticeAnimator
extends Node2D

signal footstep(at: Vector2, dir: float)
signal jumped(at: Vector2)
signal landed(at: Vector2, strength: float)
signal dashed(at: Vector2, dir: float)
## Inicio dos quadros ativos de um golpe (para efeitos de vento/brilho).
signal swing_started(attack: AttackData)

const TRAIL_SUBSTEPS := 6
const LOCOMOTION_RATE := 16.0
const AIR_RATE := 12.0
const RUN_STRIDE := 210.0
const GHOST_EVERY := 3

var player: Player
var rig := ApprenticeRig.new()
var trail := SlashTrail.new()
## Direcao do ultimo corte (ponta da espada), para o efeito de impacto.
var swing_dir := Vector2.RIGHT

var _time: float = 0.0
var _out := RigPose.new()
var _entry := RigPose.new()
var _keys: Array[RigPose] = []
var _attack: AttackData
var _last_frame: int = -1
var _run_phase: float = 0.0
var _was_floor := true
var _fall_speed: float = 0.0
var _squash: float = 0.0
var _squash_v: float = 0.0
var _hair := Vector2.ZERO
var _hair_v := Vector2.ZERO
var _prev_head := Vector2.ZERO
var _flash: float = 0.0
var _flash_color := Color.WHITE
var _blink: float = 2.0
var _last_state: Player.State = Player.State.FREE
var _ghost_timer: int = 0
var _rng := RandomNumberGenerator.new()


func _init(p_player: Player = null) -> void:
	player = p_player
	name = "ApprenticeAnimator"
	add_child(rig)
	trail.top_level = true
	add_child(trail)


func _ready() -> void:
	if player:
		player.show_placeholder = false
		_out = ApprenticePoses.guard(0.0)
		rig.apply_pose(_out)
		_prev_head = rig.bones[&"head"].global_position


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if player.hitstop > 0:
		_on_hitstop()
		return
	rig.position = Vector2.ZERO
	_time += delta
	rig.set_facing(player.facing)
	_track_events()
	var target := _target_pose(delta)
	_update_squash(delta)
	rig.apply_pose(target.add({&"sq": _squash}))
	_update_face(delta)
	_update_secondary(delta)
	_update_flash(delta)
	_update_ghosts()
	rig.redraw_all()


# --- Pose alvo por estado ---------------------------------------------------

func _target_pose(delta: float) -> RigPose:
	match player.state:
		Player.State.ATTACK:
			return _attack_pose()
		Player.State.DASH:
			_out.approach(ApprenticePoses.dash(), 30.0, delta)
		Player.State.DODGE:
			var t := clampf(float(player.state_frame) / float(player.move.dodge_frames), 0.0, 1.0)
			_out = ApprenticePoses.dodge(t)
		Player.State.HITSTUN:
			_out.approach(ApprenticePoses.hurt(player.is_knocked_down(), player.state_frame / 60.0), 22.0, delta)
		_:
			_out.approach(_free_pose(delta), _free_rate(), delta)
	_attack = null
	return _out


func _free_rate() -> float:
	return LOCOMOTION_RATE if player.is_on_floor() else AIR_RATE


func _free_pose(delta: float) -> RigPose:
	if not player.is_on_floor():
		var rise := clampf(-player.velocity.y / player.move.jump_velocity, -1.0, 1.0)
		return RigPose.lerp_pose(ApprenticePoses.fall(), ApprenticePoses.jump_rise(), (rise + 1.0) * 0.5)
	var speed := absf(player.velocity.x)
	if speed < 30.0:
		return ApprenticePoses.guard(_time)
	var amount := clampf(speed / player.move.run_speed, 0.0, 1.0)
	var before := sin(_run_phase)
	_run_phase += speed * delta * TAU / RUN_STRIDE
	if signf(before) != signf(sin(_run_phase)):
		var side := &"f" if sin(_run_phase) < 0.0 else &"b"
		footstep.emit(rig.foot_position(side), player.facing)
	return RigPose.lerp_pose(ApprenticePoses.guard(_time), ApprenticePoses.run(_run_phase, amount), amount)


# --- Golpes ------------------------------------------------------------------

func _attack_pose() -> RigPose:
	var data := player.current_attack()
	var frame := player.state_frame
	if data != _attack or frame < _last_frame:
		_attack = data
		_entry = _out.copy()
		_keys = ApprenticeMoves.keys_for(data.id)
		trail.begin(_trail_colors(data))
	_last_frame = frame
	if frame == data.startup:
		swing_started.emit(data)
	var in_swing := frame >= data.startup and frame <= data.startup + data.active
	if in_swing:
		_sample_trail(data, frame)
	_out = _sample_attack(data, float(frame))
	return _out


## Pose do golpe no quadro [param f] (aceita fracao, para o rastro).
func _sample_attack(data: AttackData, f: float) -> RigPose:
	var s := float(maxi(1, data.startup))
	var a := float(maxi(1, data.active))
	var r := float(maxi(1, data.recovery))
	var spin := ApprenticeMoves.spin_for(data.id)
	var settle := ApprenticePoses.guard(_time) if player.is_on_floor() else ApprenticePoses.fall()
	# O corte comeca um quadro antes do primeiro quadro ativo: quando o golpe
	# acerta (e o hit-stop congela) a lamina ja percorreu boa parte do arco.
	var swing_from := maxf(0.0, s - 1.0)
	if f < swing_from:
		# Antecipacao: chega rapido no preparo e segura.
		var t := clampf(f / maxf(1.0, swing_from * 0.75), 0.0, 1.0)
		return RigPose.lerp_pose(_entry, _keys[0], 1.0 - pow(1.0 - t, 3.0))
	if f < s + a:
		var t := clampf((f - swing_from) / (s + a - swing_from), 0.0, 1.0)
		var p := RigPose.lerp_pose(_keys[0], _keys[1], 1.0 - pow(1.0 - t, 4.0))
		p.v[&"rot"] += spin * t
		return p
	var t := clampf((f - s - a) / r, 0.0, 1.0)
	if t < 0.45:
		return RigPose.lerp_pose(_keys[1], _keys[2], smoothstep(0.0, 1.0, t / 0.45))
	return RigPose.lerp_pose(_keys[2], settle, smoothstep(0.0, 1.0, (t - 0.45) / 0.55))


## Amostra a espada entre o quadro anterior e o atual (arco liso no rastro).
func _sample_trail(data: AttackData, frame: int) -> void:
	var last_tip := Vector2.ZERO
	for i in TRAIL_SUBSTEPS:
		var f := float(frame - 1) + float(i + 1) / float(TRAIL_SUBSTEPS)
		rig.apply_pose(_sample_attack(data, f))
		var seg := rig.sword_segment()
		trail.add_sample(seg[0], seg[1])
		if last_tip != Vector2.ZERO and seg[1] != last_tip:
			swing_dir = (seg[1] - last_tip).normalized()
		last_tip = seg[1]


func _trail_colors(data: AttackData) -> Color:
	match data.kind:
		AttackData.Kind.SKILL: return Color(0.45, 0.85, 1.0)
		AttackData.Kind.SPECIAL: return Color(1.0, 0.75, 0.25)
	return Color(0.75, 0.9, 1.0)


# --- Eventos, squash e molas -------------------------------------------------

func _track_events() -> void:
	var on_floor := player.is_on_floor()
	if not on_floor:
		_fall_speed = player.velocity.y
	if on_floor and not _was_floor:
		var strength := clampf(_fall_speed / player.move.max_fall_speed, 0.2, 1.0)
		_squash_v -= 4.5 * strength
		landed.emit(global_position, strength)
	elif not on_floor and _was_floor and player.velocity.y < -200.0:
		_squash_v += 3.0
		jumped.emit(global_position)
	_was_floor = on_floor
	if player.state != _last_state:
		_on_state_entered(player.state)
		_last_state = player.state


func _on_state_entered(s: Player.State) -> void:
	match s:
		Player.State.DASH:
			_squash_v -= 2.0
			dashed.emit(global_position, player.facing)
		Player.State.HITSTUN:
			_flash = 1.0
			_flash_color = Color(1, 0.35, 0.3)
		Player.State.ATTACK:
			var data := player.current_attack()
			if data and data.kind != AttackData.Kind.AUTO:
				_flash = 0.45
				_flash_color = _trail_colors(data)


## Mola amortecida do squash and stretch (volta ao normal com um quique).
func _update_squash(delta: float) -> void:
	var accel := -380.0 * _squash - 22.0 * _squash_v
	_squash_v += accel * delta
	_squash += _squash_v * delta
	_squash = clampf(_squash, -0.35, 0.35)


## Cabelo e aba da tunica: a cabeca puxa as pontas com atraso (mola).
func _update_secondary(delta: float) -> void:
	var head := rig.bones[&"head"]
	var now := head.global_position
	var vel := (now - _prev_head) / maxf(delta, 0.0001)
	_prev_head = now
	var local_vel := head.get_global_transform().affine_inverse().basis_xform(vel)
	var goal := (-local_vel * 0.012).limit_length(14.0)
	_hair_v += ((goal - _hair) * 260.0 - _hair_v * 16.0) * delta
	_hair += _hair_v * delta
	rig.look.hair_lag = _hair
	var wind := Vector2(-player.velocity.x * 0.6, -absf(player.velocity.x) * 0.15)
	rig.step_cloth(delta, wind)


func _update_face(delta: float) -> void:
	_blink -= delta
	var face := ApprenticeLook.Face.NORMAL
	match player.state:
		Player.State.ATTACK, Player.State.DASH:
			face = ApprenticeLook.Face.FIERCE
		Player.State.HITSTUN:
			face = ApprenticeLook.Face.HURT
		_:
			if _blink < 0.0:
				face = ApprenticeLook.Face.BLINK
				if _blink < -0.12:
					_blink = _rng.randf_range(2.0, 4.5)
	rig.look.face = face


func _update_flash(delta: float) -> void:
	var inv := player.hurtbox != null and player.hurtbox.is_invulnerable() and player.state == Player.State.FREE
	_flash = maxf(0.0, _flash - delta * 6.0)
	rig.set_flash(_flash, _flash_color)
	rig.modulate.a = 0.55 if inv and int(_time * 20.0) % 2 == 0 else 1.0


## Imagens residuais no dash, na esquiva e no especial.
func _update_ghosts() -> void:
	var special := player.state == Player.State.ATTACK and _attack and _attack.kind == AttackData.Kind.SPECIAL
	if player.state != Player.State.DASH and player.state != Player.State.DODGE and not special:
		_ghost_timer = 0
		return
	_ghost_timer += 1
	if _ghost_timer % GHOST_EVERY != 1:
		return
	var ghost := ApprenticeRig.new()
	ghost.top_level = true
	ghost.global_transform = rig.global_transform
	ghost.apply_pose(_out.add({&"sq": _squash}))
	ghost.look.show_cloth = false
	ghost.set_flash(0.75, Color(0.45, 0.8, 1.0) if not special else Color(1.0, 0.7, 0.25))
	ghost.modulate.a = 0.4
	add_child(ghost)
	var tw := ghost.create_tween()
	tw.tween_property(ghost, "modulate:a", 0.0, 0.25)
	tw.tween_callback(ghost.queue_free)


## Congelado no impacto. Quem apanha treme; quem bate fica parado.
func _on_hitstop() -> void:
	if player.state == Player.State.HITSTUN:
		rig.position = Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-2.0, 2.0))
	trail.hold()
