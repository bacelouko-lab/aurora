## Animacao procedural do CharacterVisual: calcula o angulo de cada osso a
## partir do estado do Player (parado, correr, ar, ataque, dash, esquiva, dano).
## Angulos em graus; positivo gira no sentido horario (perna/braco para tras).
## Cada membro tambem pode ir por IK de dois ossos: a pose traz o alvo da mao
## ou do pe (chaves ik_*, em coordenadas do esqueleto, chao em y = 0) e o
## Marker2D do alvo segue esse ponto; sem alvo na pose, o membro usa os angulos.
class_name CharacterAnimator
extends RefCounted

const BLEND := 18.0          # velocidade de mistura entre poses
const RUN_CYCLE := 11.0      # passos por segundo (radianos)

var squash := Vector2.ONE
var alpha := 1.0

var _bones: Dictionary = {}
var _rest: Dictionary = {}
var _time := 0.0
var _was_on_floor := true
var _squash_vel := Vector2.ZERO
var _rig: Node2D
var _targets: Dictionary = {}     # StringName (ik_*) -> Marker2D
var _ik_on: Dictionary = {}       # StringName (ik_*) -> bool

## Membros com IK: alvo -> [osso de cima, osso de baixo, osso da ponta, dobra].
## Dobra -1: joelho para a frente; +1: cotovelo para tras.
const LIMBS := {
	&"ik_hand_f": [&"arm_f_upper", &"arm_f_fore", &"arm_f_hand", 1.0],
	&"ik_hand_b": [&"arm_b_upper", &"arm_b_fore", &"arm_b_hand", 1.0],
	&"ik_foot_f": [&"leg_f_thigh", &"leg_f_shin", &"leg_f_boot", -1.0],
	&"ik_foot_b": [&"leg_b_thigh", &"leg_b_shin", &"leg_b_boot", -1.0],
}
## Pes apoiados (tornozelo, coordenadas do esqueleto).
const FOOT_F := Vector2(-22, -70)
const FOOT_B := Vector2(24, -70)


## Arco do ombro (graus; negativo = para a frente). Fora disso a manga
## descola do tronco, entao os golpes trabalham dentro dele.
const SHOULDER_MIN := -70.0
const SHOULDER_MAX := 90.0


func setup(bones: Dictionary, rest: Dictionary, rig: Node2D = null, targets: Dictionary = {}) -> void:
	_bones = bones
	_rest = rest
	_rig = rig
	_targets = targets


func update(p: Node2D, delta: float) -> void:
	_time += delta
	var pose := _pose_for(p)
	var k := clampf(BLEND * delta, 0.0, 1.0)
	if pose.has(&"_snap"):
		k = clampf(k * 2.5, 0.0, 1.0)
	for name: StringName in _bones:
		var bone: Bone2D = _bones[name]
		var deg := float(pose.get(name, 0.0))
		if name == &"arm_f_upper" or name == &"arm_b_upper":
			deg = clampf(deg, SHOULDER_MIN, SHOULDER_MAX)
		var target := deg_to_rad(deg)
		bone.rotation = lerp_angle(bone.rotation, target, k)
	var pelvis: Bone2D = _bones[&"pelvis"]
	pelvis.position = (_rest[&"pelvis"] as Vector2) + Vector2(0, float(pose.get(&"_bob", 0.0)))
	_apply_ik(pose, k)
	_update_squash(p, delta)
	alpha = float(pose.get(&"_alpha", 1.0))


## Move cada alvo para o ponto da pose e resolve o membro. Quando o IK liga, o
## alvo parte da ponta atual do membro, para nao dar salto.
func _apply_ik(pose: Dictionary, k: float) -> void:
	if _rig == null:
		return
	for key: StringName in LIMBS:
		var marker: Marker2D = _targets.get(key)
		if marker == null:
			continue
		if not pose.has(key):
			_ik_on[key] = false
			continue
		var limb: Array = LIMBS[key]
		if not _ik_on.get(key, false):
			marker.position = _rig_point(_bones[limb[2]])
			_ik_on[key] = true
		marker.position = marker.position.lerp(pose[key] as Vector2, k)
		_solve_limb(limb, marker.position, key.begins_with("ik_foot"))


func _solve_limb(limb: Array, target: Vector2, keep_level: bool) -> void:
	var upper: Bone2D = _bones[limb[0]]
	var lower: Bone2D = _bones[limb[1]]
	var tip: Bone2D = _bones[limb[2]]
	var off1: Vector2 = _rest[limb[1]]   # junta do meio, no referencial do osso de cima
	var off2: Vector2 = _rest[limb[2]]   # ponta, no referencial do osso de baixo
	var parent_angle := _rig_angle(upper.get_parent() as Node2D)
	var a := TwoBoneIk.solve(_rig_point(upper), target, off1.length(), off2.length(), limb[3])
	var r1 := a[0] - parent_angle - off1.angle()
	if limb[0] == &"arm_f_upper" or limb[0] == &"arm_b_upper":
		r1 = clampf(r1, deg_to_rad(SHOULDER_MIN), deg_to_rad(SHOULDER_MAX))
	upper.rotation = r1
	lower.rotation = a[1] - parent_angle - r1 - off2.angle()
	if keep_level:
		# Pe reto no chao: anula a rotacao herdada da perna.
		tip.rotation = -(parent_angle + r1 + lower.rotation)


func _rig_point(n: Node2D) -> Vector2:
	return (_rig.global_transform.affine_inverse() * n.global_transform).origin


func _rig_angle(n: Node2D) -> float:
	return (_rig.global_transform.affine_inverse() * n.global_transform).get_rotation()


func _pose_for(p: Node2D) -> Dictionary:
	var state: int = p.get(&"state")
	var on_floor: bool = p.call(&"is_on_floor")
	var vel: Vector2 = p.get(&"velocity")
	match state:
		Player.State.ATTACK:
			return _pose_attack(p.call(&"current_attack") as AttackData, p.get(&"state_frame"))
		Player.State.DASH:
			return {&"torso": -14.0, &"head": 4.0, &"arm_f_upper": 50.0, &"arm_b_upper": 60.0,
				&"leg_f_thigh": -35.0, &"leg_f_shin": 20.0, &"leg_b_thigh": 30.0, &"leg_b_shin": 25.0, &"_snap": 1}
		Player.State.DODGE:
			return {&"torso": 16.0, &"head": 10.0, &"arm_f_upper": -40.0, &"arm_b_upper": -30.0,
				&"leg_f_thigh": -50.0, &"leg_f_shin": 70.0, &"leg_b_thigh": -20.0, &"leg_b_shin": 80.0,
				&"_bob": 30.0, &"_alpha": 0.6, &"_snap": 1}
		Player.State.HITSTUN:
			return {&"torso": 14.0, &"head": 12.0, &"arm_f_upper": -30.0, &"arm_f_fore": -40.0,
				&"arm_b_upper": -50.0, &"ik_foot_f": FOOT_F + Vector2(-6, 0), &"ik_foot_b": FOOT_B + Vector2(10, 0),
				&"_bob": 6.0, &"_snap": 1}
	if not on_floor:
		return _pose_air(vel.y)
	if absf(vel.x) > 40.0:
		return _pose_run(absf(vel.x))
	return _pose_idle()


func _pose_idle() -> Dictionary:
	var b := sin(_time * 2.2)
	return {&"torso": b * 1.2, &"head": -b * 1.5,
		&"ik_hand_f": Vector2(-22.0, -150.0 + b * 2.0), &"ik_hand_b": Vector2(28.0, -150.0 - b * 2.0),
		&"ik_foot_f": FOOT_F + Vector2(-4, 0), &"ik_foot_b": FOOT_B + Vector2(4, 0),
		&"_bob": 3.0 + b * 2.0}


func _pose_run(speed: float) -> Dictionary:
	var amp := clampf(speed / 420.0, 0.4, 1.2)
	var c := sin(_time * RUN_CYCLE)
	var c2 := cos(_time * RUN_CYCLE)
	# Pe da frente: vai para a frente no ar (cos > 0) e volta apoiado no chao.
	var stride := 34.0 * amp
	var lift := 26.0 * amp
	return {&"torso": -8.0 * amp, &"head": 4.0,
		&"ik_foot_f": Vector2(-4.0 + stride * c, -70.0 - lift * maxf(0.0, c2)),
		&"ik_foot_b": Vector2(6.0 - stride * c, -70.0 - lift * maxf(0.0, -c2)),
		&"arm_f_upper": 22.0 * c * amp, &"arm_f_fore": -35.0, &"arm_b_upper": -22.0 * c * amp, &"arm_b_fore": -35.0,
		&"_bob": 6.0 + absf(c2) * 5.0 * amp}


func _pose_air(vy: float) -> Dictionary:
	if vy < 0.0:
		return {&"torso": -6.0, &"leg_f_thigh": -40.0, &"leg_f_shin": 60.0, &"leg_b_thigh": 10.0,
			&"leg_b_shin": 40.0, &"arm_f_upper": -50.0, &"arm_f_fore": -30.0, &"arm_b_upper": 40.0}
	return {&"torso": 4.0, &"leg_f_thigh": -15.0, &"leg_f_shin": 25.0, &"leg_b_thigh": 15.0,
		&"leg_b_shin": 20.0, &"arm_f_upper": -80.0, &"arm_b_upper": -70.0, &"arm_f_fore": -20.0}


## Golpe em tres fases (preparo, ativo, recuperacao) pelo frame data do ataque.
func _pose_attack(a: AttackData, frame: int) -> Dictionary:
	if a == null:
		return _pose_idle()
	var style := _attack_style(a)
	var from: Dictionary = style[0]
	var to: Dictionary = style[1]
	var t := 0.0
	if frame < a.startup:
		t = 0.0
	elif frame < a.startup + a.active:
		t = clampf(float(frame - a.startup + 1) / maxf(1.0, a.active * 0.6), 0.0, 1.0)
	else:
		t = 1.0
	var pose := {}
	var e := ease(t, 0.4)
	for k: StringName in from:
		if from[k] is Vector2:
			pose[k] = (from[k] as Vector2).lerp(to.get(k, from[k]) as Vector2, e)
		else:
			pose[k] = lerpf(float(from[k]), float(to.get(k, from[k])), e)
	pose[&"_snap"] = 1
	return pose


## [pose de preparo, pose final] de cada tipo de golpe. A mao da arma vai por
## IK ate o alvo (o ombro fica no arco limitado); a mao so gira a lamina. As
## pernas abrem em base sem cruzar (a de tras adiantada, a da frente recuada) e o
## quadril desce.
func _attack_style(a: AttackData) -> Array[Dictionary]:
	var legs := {&"ik_foot_f": Vector2(-44, -70), &"ik_foot_b": Vector2(40, -70), &"_bob": 14.0}
	var windup: Dictionary
	var strike: Dictionary
	if a.reaction == AttackData.Reaction.LAUNCH:
		windup = {&"torso": 5.0, &"ik_hand_f": Vector2(-14, -140), &"arm_f_hand": 40.0, &"arm_b_upper": 30.0}
		strike = {&"torso": -7.0, &"ik_hand_f": Vector2(64, -236), &"arm_f_hand": -20.0, &"arm_b_upper": -30.0}
	elif String(a.id).ends_with("_2") or a.lunge.x > 0.0:
		windup = {&"torso": 4.0, &"ik_hand_f": Vector2(-58, -176), &"arm_f_hand": 90.0, &"arm_b_upper": -20.0}
		strike = {&"torso": -6.0, &"ik_hand_f": Vector2(62, -216), &"arm_f_hand": 90.0, &"arm_b_upper": 40.0}
	else:
		windup = {&"torso": 4.0, &"ik_hand_f": Vector2(-40, -214), &"arm_f_hand": 30.0, &"arm_b_upper": 20.0}
		strike = {&"torso": -6.0, &"ik_hand_f": Vector2(58, -200), &"arm_f_hand": 10.0, &"arm_b_upper": 30.0}
	windup.merge(legs)
	strike.merge(legs)
	return [windup, strike]


func _update_squash(p: Node2D, delta: float) -> void:
	var on_floor: bool = p.call(&"is_on_floor")
	var vel: Vector2 = p.get(&"velocity")
	if on_floor and not _was_on_floor:
		squash = Vector2(1.1, 0.9)
	elif not on_floor and _was_on_floor and vel.y < 0.0:
		squash = Vector2(0.92, 1.08)
	_was_on_floor = on_floor
	# Mola simples de volta para 1 (limitada a 0.9-1.1, Art Bible).
	var force := (Vector2.ONE - squash) * 220.0 - _squash_vel * 18.0
	_squash_vel += force * delta
	squash = (squash + _squash_vel * delta).clamp(Vector2(0.9, 0.9), Vector2(1.1, 1.1))
