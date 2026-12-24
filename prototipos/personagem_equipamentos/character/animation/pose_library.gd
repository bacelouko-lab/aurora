## Poses de locomocao e estados simples, como funcoes do tempo ou da fase.
class_name PoseLibrary
extends RefCounted

const ANKLE := -12.0
## Quanto o pe anda para cada lado na corrida (unidades do rig).
const STRIDE := 33.0
## Fracao do ciclo em que o pe esta no chao.
const DUTY := 0.42


static func idle(time: float) -> DollPose:
	var breath := sin(time * 2.6)
	var late := sin(time * 2.6 - 0.7)
	return DollPose.make({
		"hip": Vector2(0, 0.5 + breath * 1.1), "lean": 3.0 + late * 0.8,
		"head": -1.0 + late * 1.2, "head_offset": Vector2(0, late * 0.7),
		"hand_f": Vector2(-9, 34.0 + late * 1.6), "hand_b": Vector2(10, 32.0 + late * 1.4),
		"weapon": 24.0 + late * 2.5,
		"foot_f": Vector2(-21, ANKLE), "foot_b": Vector2(18, ANKLE),
		"stretch": breath * 0.006,
	})


## [param effort] vai de 0 (andando) a 1 (correndo).
static func run(phase: float, effort: float) -> DollPose:
	var f := _foot(phase, effort)
	var b := _foot(phase + 0.5, effort)
	var swing := cos(phase * TAU)
	var bounce := cos((phase - 0.1) * TAU * 2.0)
	return DollPose.make({
		"hip": Vector2(2.0 * effort, lerpf(1.5, 1.0, effort) + bounce * lerpf(1.4, 3.6, effort)),
		"lean": lerpf(4.0, 15.0, effort) + bounce * 1.2,
		"head": lerpf(0.0, 4.0, effort) - bounce * 1.3,
		"head_offset": Vector2(0, bounce * 0.9),
		# Mao da arma oposta a perna da frente, com a lamina para tras.
		"hand_f": Vector2(-12.0 - swing * lerpf(9.0, 15.0, effort), lerpf(33.0, 25.0, effort) - absf(swing) * 3.0),
		"hand_b": Vector2(4.0 + swing * lerpf(12.0, 22.0, effort), lerpf(31.0, 22.0, effort) - maxf(swing, 0.0) * 9.0),
		"weapon": lerpf(38.0, 168.0, smoothstep(0.35, 0.8, effort)) + swing * 9.0,
		"foot_f": Vector2(f.x, f.y), "foot_f_rot": f.z,
		"foot_b": Vector2(b.x, b.y), "foot_b_rot": b.z,
		"stretch": -bounce * 0.014 * effort,
	})


## Trajeto de um pe: apoio reto no chao, depois recolhe por tras e avanca.
static func _foot(phase: float, effort: float) -> Vector3:
	var p := fposmod(phase, 1.0)
	var reach := STRIDE * lerpf(0.55, 1.0, effort)
	if p < DUTY:
		var t := p / DUTY
		var heel := smoothstep(0.55, 1.0, t)
		return Vector3(lerpf(reach, -reach, t), ANKLE - heel * 7.0 * effort, lerpf(-14.0, 0.0, minf(t * 4.0, 1.0)) + heel * 38.0 * effort)
	var s := (p - DUTY) / (1.0 - DUTY)
	var x := lerpf(-reach, reach, smoothstep(0.0, 1.0, s)) - sin(s * PI) * 5.0 * effort
	var lift := sin(PI * pow(s, 0.72)) * lerpf(9.0, 26.0, effort)
	var start_lift := (1.0 - s) * 7.0 * effort
	var turn := lerpf(38.0 * effort, -14.0, smoothstep(0.25, 1.0, s)) + sin(s * PI) * 30.0 * effort
	return Vector3(x, ANKLE - lift - start_lift, turn)


static func jump(time: float) -> DollPose:
	var t := smoothstep(0.0, 0.22, time)
	return DollPose.make({
		"hip": Vector2(0, -3), "lean": 7.0, "head": -7.0,
		"hand_f": Vector2(-24, 20), "hand_b": Vector2(24, -16), "weapon": 140.0,
		"foot_f": Vector2(-17, -13), "foot_f_rot": 46.0,
		"foot_b": Vector2(16, lerpf(-18.0, -36.0, t)), "foot_b_rot": 12.0,
		"stretch": lerpf(0.10, 0.03, t),
	})


static func fall(time: float) -> DollPose:
	var wave := sin(time * 11.0) * 2.0
	return DollPose.make({
		"hip": Vector2(0, -2), "lean": 2.0, "head": 7.0,
		"hand_f": Vector2(-30, -8.0 + wave), "hand_b": Vector2(29, -14.0 - wave), "weapon": 205.0,
		"foot_f": Vector2(-19, -27.0 + wave * 0.6), "foot_f_rot": 22.0,
		"foot_b": Vector2(13, -19.0 - wave * 0.6), "foot_b_rot": 14.0,
		"stretch": 0.025,
	})


static func land() -> DollPose:
	return DollPose.make({
		"hip": Vector2(0, 14), "lean": 14.0, "head": 8.0,
		"hand_f": Vector2(-22, 24), "hand_b": Vector2(20, 22), "weapon": 30.0,
		"foot_f": Vector2(-20, ANKLE), "foot_b": Vector2(18, ANKLE), "stretch": -0.07,
	})


static func dash(time: float) -> DollPose:
	var shake := sin(time * 60.0) * 0.6
	return DollPose.make({
		"hip": Vector2(4, 11.0 + shake), "lean": 34.0, "head": 12.0, "head_offset": Vector2(2, 2),
		"hand_f": Vector2(-34, 12), "hand_b": Vector2(-14, 30), "weapon": 176.0,
		"foot_f": Vector2(-44, -18), "foot_f_rot": 48.0,
		"foot_b": Vector2(30, -13), "foot_b_rot": -8.0, "stretch": -0.05,
	})


static func hurt(time: float) -> DollPose:
	var t := 1.0 - exp(-time * 16.0)
	return DollPose.make({
		"hip": Vector2(-5.0 * t, 4), "lean": -16.0 * t, "head": -17.0 * t,
		"hand_f": Vector2(-20, 18), "hand_b": Vector2(28, 4), "weapon": 62.0,
		"foot_f": Vector2(-24, ANKLE), "foot_b": Vector2(20, -16), "foot_b_rot": -18.0,
		"stretch": -0.04 * t,
	})
