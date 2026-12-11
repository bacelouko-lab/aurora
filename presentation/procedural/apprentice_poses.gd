## Biblioteca de poses do Aprendiz: parado em guarda, ciclo de corrida
## procedural, pulo, queda, aterrissagem, dash, esquiva, dano e os golpes de
## espada (preparo, impacto e continuacao de cada um).
## Os golpes seguem os tempos do AttackData (data/combat/attacks); aqui so
## existe a forma do movimento, nunca o tempo ou o dano.
class_name ApprenticePoses
extends RefCounted

const FOOT_GROUND_Y := -6.0
## Altura real do pivo do pe quando a bota toca o chao.
const FOOT_PIVOT_Y := -16.0


static func guard(time: float) -> RigPose:
	var breath := sin(time * 2.4)
	var p := RigPose.new({
		&"y": 3.0 + breath * 1.5, &"torso": 5.0 + breath * 1.5, &"head": -3.0 - breath,
		&"sh_f": 28.0 + breath * 3.0, &"el_f": 45.0, &"wr_f": 75.0,
		&"sh_b": -12.0 - breath * 2.0, &"el_b": 35.0,
	})
	plant_feet(p, Vector2(16, FOOT_GROUND_Y), Vector2(-14, FOOT_GROUND_Y))
	return p


## Ciclo de corrida: [param phase] em radianos, [param amount] 0..1 (velocidade).
static func run(phase: float, amount: float) -> RigPose:
	var s := sin(phase)
	var c := cos(phase)
	var bob := absf(c)
	var p := RigPose.new({
		&"x": 2.0, &"y": 2.0 - bob * 9.0 * amount, &"torso": 14.0 * amount + s * 2.0, &"head": -8.0 * amount,
		&"sh_f": -25.0 + s * 18.0, &"el_f": 55.0, &"wr_f": 95.0,
		&"sh_b": -s * 50.0 * amount, &"el_b": 60.0,
		&"hip_f": s * 48.0 * amount, &"kn_f": (20.0 + 70.0 * maxf(0.0, -c)) * amount,
		&"hip_b": -s * 48.0 * amount, &"kn_b": (20.0 + 70.0 * maxf(0.0, c)) * amount,
		&"sq": (bob - 0.5) * 0.06 * amount,
	})
	return p


static func jump_rise() -> RigPose:
	return RigPose.new({
		&"y": -4.0, &"torso": 6.0, &"head": -6.0, &"sh_f": 55.0, &"el_f": 50.0, &"wr_f": 70.0,
		&"sh_b": -45.0, &"el_b": 30.0, &"hip_f": 60.0, &"kn_f": 85.0, &"hip_b": -15.0, &"kn_b": 40.0, &"sq": 0.12,
	})


static func fall() -> RigPose:
	return RigPose.new({
		&"y": -2.0, &"torso": -4.0, &"head": 4.0, &"sh_f": 95.0, &"el_f": 30.0, &"wr_f": 60.0,
		&"sh_b": 130.0, &"el_b": 25.0, &"hip_f": 30.0, &"kn_f": 35.0, &"hip_b": -20.0, &"kn_b": 60.0, &"sq": 0.04,
	})


## Agachado na aterrissagem (e antes do pulo).
static func crouch(depth: float) -> RigPose:
	var p := RigPose.new({
		&"y": 18.0 * depth, &"x": 3.0 * depth, &"torso": 5.0 + 20.0 * depth, &"head": -10.0 * depth,
		&"sh_f": 30.0 + 10.0 * depth, &"el_f": 50.0, &"wr_f": 75.0, &"sh_b": -20.0 - 20.0 * depth, &"el_b": 40.0,
		&"sq": -0.18 * depth,
	})
	plant_feet(p, Vector2(18, FOOT_GROUND_Y), Vector2(-16, FOOT_GROUND_Y))
	return p


static func dash() -> RigPose:
	return RigPose.new({
		&"x": 6.0, &"y": 10.0, &"torso": 32.0, &"head": -18.0, &"sh_f": -40.0, &"el_f": 30.0, &"wr_f": 100.0,
		&"sh_b": -70.0, &"el_b": 20.0, &"hip_f": 70.0, &"kn_f": 40.0, &"hip_b": -55.0, &"kn_b": 50.0, &"sq": -0.12,
	})


## Cambalhota para tras: [param t] 0..1 ao longo da esquiva.
static func dodge(t: float) -> RigPose:
	var tuck := sin(t * PI)
	return RigPose.new({
		&"y": -20.0 * tuck, &"rot": -360.0 * ease(t, -1.8), &"torso": 25.0 * tuck, &"head": 15.0 * tuck,
		&"sh_f": 60.0 * tuck + 20.0, &"el_f": 80.0, &"wr_f": 80.0, &"sh_b": 50.0 * tuck, &"el_b": 90.0,
		&"hip_f": 95.0 * tuck, &"kn_f": 120.0 * tuck, &"hip_b": 80.0 * tuck, &"kn_b": 120.0 * tuck, &"sq": -0.1 * tuck,
	})


static func hurt(knocked: bool, t: float) -> RigPose:
	if knocked:
		var lie := clampf(t * 3.0, 0.0, 1.0)
		return RigPose.new({
			&"y": 40.0 * lie, &"rot": -88.0 * lie, &"torso": -10.0, &"head": 20.0 * lie,
			&"sh_f": 130.0, &"el_f": 20.0, &"wr_f": 40.0, &"sh_b": 150.0, &"el_b": 10.0,
			&"hip_f": 20.0, &"kn_f": 30.0, &"hip_b": 5.0, &"kn_b": 15.0,
		})
	var p := RigPose.new({
		&"x": -8.0, &"y": 6.0, &"torso": -22.0, &"head": -18.0, &"sh_f": 50.0, &"el_f": 40.0, &"wr_f": 60.0,
		&"sh_b": 75.0, &"el_b": 30.0, &"sq": 0.05,
	})
	plant_feet(p, Vector2(20, FOOT_GROUND_Y), Vector2(-20, FOOT_GROUND_Y))
	return p


## Coloca os pes nos alvos (espaco do boneco) por IK de dois ossos.
static func plant_feet(p: RigPose, foot_f: Vector2, foot_b: Vector2) -> void:
	_leg_ik(p, &"f", ApprenticeRig.LEG_ATTACH_F, foot_f)
	_leg_ik(p, &"b", ApprenticeRig.LEG_ATTACH_B, foot_b)


## Alvos em unidades de pose (x escalado, y relativo ao chao).
static func _leg_ik(p: RigPose, side: StringName, attach: Vector2, foot: Vector2) -> void:
	var k := ApprenticeRig.POSE_SCALE
	var target := Vector2(foot.x * k, FOOT_PIVOT_Y + (foot.y - FOOT_GROUND_Y) * k)
	var hip_rot := deg_to_rad(p.v[&"rot"])
	var hip := ApprenticeRig.HIP_REST + Vector2(p.v[&"x"], p.v[&"y"]) * k
	var root := hip + attach.rotated(hip_rot)
	var a := TwoBoneIk.solve(root, target, ApprenticeLook.THIGH, ApprenticeLook.SHIN, -1.0)
	var thigh_local := a[0] - PI / 2.0 - hip_rot
	p.v[StringName("hip_%s" % side)] = -rad_to_deg(thigh_local)
	p.v[StringName("kn_%s" % side)] = rad_to_deg(wrapf(a[1] - a[0], -PI, PI))
