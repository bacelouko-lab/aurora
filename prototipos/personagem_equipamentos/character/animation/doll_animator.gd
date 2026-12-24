## Maquina de animacao procedural: escolhe a pose do estado atual e funde a
## partir da ultima pose mostrada, entao nenhuma troca de estado da salto.
class_name DollAnimator
extends RefCounted

enum State { IDLE, RUN, JUMP, FALL, LAND, DASH, HURT, ATTACK }

const BLEND := {
	State.IDLE: 0.16, State.RUN: 0.12, State.JUMP: 0.06, State.FALL: 0.16, State.LAND: 0.05,
	State.DASH: 0.05, State.HURT: 0.04, State.ATTACK: 0.05,
}

var state := State.IDLE
var time := 0.0
var attack: AttackMove
var attack_speed := 1.0
var pose := DollPose.new()
## Distancia por ciclo de corrida, em unidades do rig.
var cycle_length := 2.0 * PoseLibrary.STRIDE / PoseLibrary.DUTY

var _from := DollPose.new()
var _blend_time := 0.0
var _blend_length := 0.0
var _phase := 0.0
var _clock := 0.0
var _blink_in := 2.0


func play(next: State) -> void:
	if next == state and next != State.ATTACK and next != State.HURT:
		return
	state = next
	time = 0.0
	_from = pose
	_blend_time = 0.0
	_blend_length = BLEND[next]


func play_attack(move: AttackMove, speed: float) -> void:
	attack = move
	attack_speed = speed
	play(State.ATTACK)


func attack_time() -> float:
	return time * attack_speed


func advance(delta: float, motion: RigMotion) -> DollPose:
	time += delta
	_clock += delta
	_blend_time += delta
	_blink_in -= delta
	if _blink_in < -0.11:
		_blink_in = randf_range(1.6, 4.0)
	var target := _sample(delta, motion)
	if _blend_time < _blend_length:
		pose = DollPose.crossfade(_from, target, smoothstep(0.0, 1.0, _blend_time / _blend_length))
	else:
		pose = target
	return pose


func expression() -> HeadPart.Mood:
	match state:
		State.HURT:
			return HeadPart.Mood.HURT
		State.ATTACK, State.DASH:
			return HeadPart.Mood.FIERCE
	return HeadPart.Mood.BLINK if _blink_in < 0.0 else HeadPart.Mood.NORMAL


func _sample(delta: float, motion: RigMotion) -> DollPose:
	match state:
		State.RUN:
			var speed := absf(motion.velocity.x)
			var effort := clampf((speed - 90.0) / 260.0, 0.0, 1.0)
			_phase = fposmod(_phase + speed * delta / (cycle_length * lerpf(0.62, 1.15, effort)), 1.0)
			return PoseLibrary.run(_phase, effort)
		State.JUMP:
			return PoseLibrary.jump(time)
		State.FALL:
			return PoseLibrary.fall(_clock)
		State.LAND:
			return PoseLibrary.land()
		State.DASH:
			return PoseLibrary.dash(time)
		State.HURT:
			return PoseLibrary.hurt(time)
		State.ATTACK:
			return attack.sample(attack_time())
	return PoseLibrary.idle(_clock)
