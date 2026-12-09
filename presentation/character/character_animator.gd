## Animacao procedural do CharacterVisual: calcula o angulo de cada osso a
## partir do estado do Player (parado, correr, ar, ataque, dash, esquiva, dano).
## Angulos em graus; positivo gira no sentido horario (perna/braco para tras).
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


## Arco do ombro (graus; negativo = para a frente). Fora disso a manga
## descola do tronco, entao os golpes trabalham dentro dele.
const SHOULDER_MIN := -70.0
const SHOULDER_MAX := 90.0


func setup(bones: Dictionary, rest: Dictionary) -> void:
	_bones = bones
	_rest = rest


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
	_update_squash(p, delta)
	alpha = float(pose.get(&"_alpha", 1.0))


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
				&"arm_b_upper": -50.0, &"leg_f_thigh": -15.0, &"leg_b_thigh": 10.0, &"_snap": 1}
	if not on_floor:
		return _pose_air(vel.y)
	if absf(vel.x) > 40.0:
		return _pose_run(absf(vel.x))
	return _pose_idle()


func _pose_idle() -> Dictionary:
	var b := sin(_time * 2.2)
	return {&"torso": b * 1.2, &"head": -b * 1.5, &"arm_f_upper": -6.0 + b * 3.0, &"arm_f_fore": -10.0,
		&"arm_b_upper": 6.0 - b * 3.0, &"arm_b_fore": -10.0, &"leg_f_thigh": -4.0, &"leg_b_thigh": 4.0,
		&"_bob": 2.0 + b * 2.0}


func _pose_run(speed: float) -> Dictionary:
	var amp := clampf(speed / 420.0, 0.4, 1.2)
	var c := sin(_time * RUN_CYCLE)
	var c2 := cos(_time * RUN_CYCLE)
	return {&"torso": -8.0 * amp, &"head": 4.0,
		&"leg_f_thigh": -32.0 * c * amp, &"leg_f_shin": (20.0 + 25.0 * maxf(0.0, c2)) * amp,
		&"leg_b_thigh": 32.0 * c * amp, &"leg_b_shin": (20.0 + 25.0 * maxf(0.0, -c2)) * amp,
		&"arm_f_upper": 22.0 * c * amp, &"arm_f_fore": -35.0, &"arm_b_upper": -22.0 * c * amp, &"arm_b_fore": -35.0,
		&"_bob": -absf(c) * 8.0 * amp}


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
	for k: StringName in from:
		pose[k] = lerpf(float(from[k]), float(to.get(k, from[k])), ease(t, 0.4))
	pose[&"_snap"] = 1
	return pose


## [pose de preparo, pose final] de cada tipo de golpe. O braco (parte de cima)
## nao passa muito da horizontal: a manga esta pintada no tronco, entao o
## movimento grande fica no antebraco ate chegarem as pecas de manga separadas.
func _attack_style(a: AttackData) -> Array[Dictionary]:
	var legs := {&"leg_f_thigh": -12.0, &"leg_f_shin": 8.0, &"leg_b_thigh": 12.0, &"leg_b_shin": 6.0}
	var windup: Dictionary
	var strike: Dictionary
	if a.reaction == AttackData.Reaction.LAUNCH:
		windup = {&"torso": 5.0, &"arm_f_upper": 15.0, &"arm_f_fore": 10.0, &"arm_f_hand": 40.0, &"arm_b_upper": 30.0}
		strike = {&"torso": -7.0, &"arm_f_upper": -70.0, &"arm_f_fore": -80.0, &"arm_f_hand": -20.0, &"arm_b_upper": -30.0}
	elif String(a.id).ends_with("_2") or a.lunge.x > 0.0:
		windup = {&"torso": 4.0, &"arm_f_upper": 30.0, &"arm_f_fore": -100.0, &"arm_f_hand": 90.0, &"arm_b_upper": -20.0}
		strike = {&"torso": -6.0, &"arm_f_upper": -95.0, &"arm_f_fore": -5.0, &"arm_f_hand": 90.0, &"arm_b_upper": 40.0}
	else:
		windup = {&"torso": 4.0, &"arm_f_upper": -75.0, &"arm_f_fore": -95.0, &"arm_f_hand": 30.0, &"arm_b_upper": 20.0}
		strike = {&"torso": -6.0, &"arm_f_upper": -40.0, &"arm_f_fore": -10.0, &"arm_f_hand": 10.0, &"arm_b_upper": 30.0}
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
