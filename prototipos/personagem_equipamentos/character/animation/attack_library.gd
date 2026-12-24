## Os golpes do combo e o golpe no ar. Curva < 1 desacelera ao chegar
## (antecipacao e continuacao), > 1 acelera (o corte).
class_name AttackLibrary
extends RefCounted

static var _combo: Array[AttackMove] = []
static var _air: AttackMove


static func combo() -> Array[AttackMove]:
	if _combo.is_empty():
		_combo = [_slash_down(), _slash_up(), _heavy_slam()]
	return _combo


static func air() -> AttackMove:
	if _air == null:
		_air = _air_slash()
	return _air


## Poses das habilidades; dano, custo e impulso vem de fora.
static func skill(move_id: StringName) -> AttackMove:
	match move_id:
		&"rising_slash":
			return _rising_slash()
		&"charge":
			return _charge()
	push_error("Habilidade sem poses: %s" % move_id)
	return _slash_up()


static func _key(time: float, curve: float, values: Dictionary) -> Array:
	return [time, DollPose.make(values), curve]


## 1: corte diagonal de cima para baixo.
static func _slash_down() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"slash_down"
	var feet := {"foot_f": Vector2(-28, -12), "foot_f_rot": 10.0, "foot_b": Vector2(27, -12)}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(-5, 3), "lean": -8.0, "head": -3.0, "hand_f": Vector2(-20, -32), "hand_b": Vector2(24, 8),
			"weapon": -148.0, "foot_f": Vector2(-20, -12), "foot_b": Vector2(18, -14), "foot_b_rot": -10.0, "stretch": 0.03}),
		_key(0.07, 0.5, {"hip": Vector2(-7, 4), "lean": -11.0, "head": -4.0, "hand_f": Vector2(-24, -32), "hand_b": Vector2(27, 4),
			"weapon": -164.0, "foot_f": Vector2(-22, -12), "foot_b": Vector2(20, -17), "foot_b_rot": -14.0, "stretch": 0.04}),
		_key(0.15, 1.5, {"hip": Vector2(10, 8), "lean": 17.0, "head": 5.0, "hand_f": Vector2(38, 10), "hand_b": Vector2(-14, 24),
			"weapon": 28.0, "stretch": -0.03}.merged(feet)),
		_key(0.25, 0.35, {"hip": Vector2(12, 10), "lean": 21.0, "head": 6.0, "hand_f": Vector2(20, 32), "hand_b": Vector2(-18, 22),
			"weapon": 96.0, "stretch": -0.035}.merged(feet)),
		_key(0.42, 0.6, {"hip": Vector2(8, 8), "lean": 15.0, "head": 4.0, "hand_f": Vector2(14, 34), "hand_b": Vector2(-10, 26),
			"weapon": 104.0}.merged(feet)),
	]
	return m


## 2: corte de volta, subindo.
static func _slash_up() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"slash_up"
	m.lunge = 240.0
	m.damage = 1.1
	m.knockback = Vector2(150, -300)
	var feet := {"foot_f": Vector2(-24, -12), "foot_f_rot": 16.0, "foot_b": Vector2(30, -12)}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(6, 13), "lean": 20.0, "head": 8.0, "hand_f": Vector2(-8, 38), "hand_b": Vector2(20, 18),
			"weapon": 138.0, "stretch": -0.05}.merged(feet)),
		_key(0.07, 0.5, {"hip": Vector2(5, 15), "lean": 22.0, "head": 9.0, "hand_f": Vector2(-18, 34), "hand_b": Vector2(24, 14),
			"weapon": 160.0, "stretch": -0.06}.merged(feet)),
		_key(0.15, 1.5, {"hip": Vector2(12, 1), "lean": 3.0, "head": -4.0, "hand_f": Vector2(40, -8), "hand_b": Vector2(-22, 20),
			"weapon": -26.0, "stretch": 0.05}.merged(feet)),
		_key(0.25, 0.35, {"hip": Vector2(12, -2), "lean": -7.0, "head": -7.0, "hand_f": Vector2(16, -37), "hand_b": Vector2(-26, 14),
			"weapon": -112.0, "stretch": 0.05}.merged(feet)),
		_key(0.42, 0.6, {"hip": Vector2(9, 1), "lean": -4.0, "head": -4.0, "hand_f": Vector2(8, -38), "hand_b": Vector2(-22, 18),
			"weapon": -124.0, "stretch": 0.02}.merged(feet)),
	]
	return m


## 3: finalizador, salto curto e pancada de cima.
static func _heavy_slam() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"heavy_slam"
	m.duration = 0.62
	m.hit_start = 0.245
	m.hit_end = 0.3
	m.chain_time = 0.46
	m.lunge = 330.0
	m.damage = 1.9
	m.knockback = Vector2(420, -340)
	m.hit_stop = 0.1
	m.shake = 8.0
	m.arc_top = -190.0
	var air_feet := {"foot_f": Vector2(-24, -34), "foot_f_rot": 34.0, "foot_b": Vector2(18, -40), "foot_b_rot": 4.0}
	var feet := {"foot_f": Vector2(-38, -13), "foot_f_rot": 26.0, "foot_b": Vector2(36, -12)}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(0, 12), "lean": 8.0, "head": 2.0, "hand_f": Vector2(-10, -36), "hand_b": Vector2(6, -34),
			"weapon": -140.0, "stretch": -0.08}),
		_key(0.13, 0.45, {"hip": Vector2(4, -19), "lean": -15.0, "head": -8.0, "hand_f": Vector2(-16, -37), "hand_b": Vector2(-4, -34),
			"weapon": -196.0, "stretch": 0.08}.merged(air_feet)),
		_key(0.19, 1.0, {"hip": Vector2(9, -20), "lean": -10.0, "head": -5.0, "hand_f": Vector2(-10, -39), "hand_b": Vector2(2, -34),
			"weapon": -186.0, "stretch": 0.07}.merged(air_feet)),
		_key(0.27, 1.6, {"hip": Vector2(16, 17), "lean": 30.0, "head": 12.0, "hand_f": Vector2(37, 13), "hand_b": Vector2(24, 26),
			"weapon": 34.0, "stretch": -0.09}.merged(feet)),
		_key(0.42, 0.3, {"hip": Vector2(17, 19), "lean": 33.0, "head": 13.0, "hand_f": Vector2(33, 20), "hand_b": Vector2(16, 30),
			"weapon": 46.0, "stretch": -0.06}.merged(feet)),
		_key(0.62, 0.7, {"hip": Vector2(12, 13), "lean": 22.0, "head": 8.0, "hand_f": Vector2(22, 27), "hand_b": Vector2(12, 30),
			"weapon": 44.0}.merged(feet)),
	]
	return m


## Golpe no ar: corte amplo com o corpo encolhido.
static func _air_slash() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"air_slash"
	m.duration = 0.4
	m.lunge = 0.0
	m.damage = 1.2
	m.knockback = Vector2(200, -260)
	m.arc_top = -160.0
	m.arc_bottom = 40.0
	var feet := {"foot_f": Vector2(-24, -34), "foot_f_rot": 44.0, "foot_b": Vector2(20, -38), "foot_b_rot": 10.0}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(-2, -4), "lean": -12.0, "head": -5.0, "hand_f": Vector2(-20, -32), "hand_b": Vector2(26, -8),
			"weapon": -150.0, "stretch": 0.04, "spin": -5.0}.merged(feet)),
		_key(0.07, 0.5, {"hip": Vector2(-3, -5), "lean": -15.0, "head": -6.0, "hand_f": Vector2(-24, -32), "hand_b": Vector2(28, -12),
			"weapon": -178.0, "stretch": 0.05, "spin": -10.0}.merged(feet)),
		_key(0.16, 1.4, {"hip": Vector2(4, -2), "lean": 20.0, "head": 8.0, "hand_f": Vector2(38, 8), "hand_b": Vector2(-24, 12),
			"weapon": 40.0, "stretch": -0.02, "spin": 12.0}.merged(feet)),
		_key(0.27, 0.35, {"hip": Vector2(4, -2), "lean": 24.0, "head": 9.0, "hand_f": Vector2(10, 38), "hand_b": Vector2(-28, 6),
			"weapon": 128.0, "stretch": -0.02, "spin": 14.0}.merged(feet)),
		_key(0.4, 0.7, {"hip": Vector2(1, -2), "lean": 12.0, "head": 6.0, "hand_f": Vector2(-4, 38), "hand_b": Vector2(-10, 20),
			"weapon": 140.0, "spin": 2.0}.merged(feet)),
	]
	return m


## Corte Ascendente: agacha com a arma atras e sobe girando o braco inteiro.
static func _rising_slash() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"rising_slash"
	m.duration = 0.46
	m.hit_start = 0.12
	m.hit_end = 0.2
	m.chain_time = 0.26
	m.arc_top = -200.0
	var low := {"foot_f": Vector2(-30, -12), "foot_f_rot": 18.0, "foot_b": Vector2(28, -12)}
	var up := {"foot_f": Vector2(-16, -20), "foot_f_rot": 52.0, "foot_b": Vector2(20, -42), "foot_b_rot": 18.0}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(2, 18), "lean": 24.0, "head": 4.0, "hand_f": Vector2(-22, 30), "hand_b": Vector2(24, 12),
			"weapon": 150.0, "stretch": -0.09}.merged(low)),
		_key(0.09, 0.5, {"hip": Vector2(0, 21), "lean": 28.0, "head": 2.0, "hand_f": Vector2(-28, 26), "hand_b": Vector2(26, 8),
			"weapon": 172.0, "stretch": -0.11}.merged(low)),
		_key(0.15, 1.3, {"hip": Vector2(12, 0), "lean": 4.0, "head": -8.0, "hand_f": Vector2(40, -4), "hand_b": Vector2(-20, 24),
			"weapon": -8.0, "stretch": 0.08, "spin": -4.0}.merged(up)),
		_key(0.22, 0.6, {"hip": Vector2(10, -8), "lean": -10.0, "head": -13.0, "hand_f": Vector2(14, -38), "hand_b": Vector2(-28, 20),
			"weapon": -98.0, "stretch": 0.11, "spin": -8.0}.merged(up)),
		_key(0.33, 0.35, {"hip": Vector2(8, -8), "lean": -12.0, "head": -12.0, "hand_f": Vector2(6, -40), "hand_b": Vector2(-28, 18),
			"weapon": -112.0, "stretch": 0.07, "spin": -7.0}.merged(up)),
		_key(0.46, 0.7, {"hip": Vector2(4, -3), "lean": -4.0, "head": -5.0, "hand_f": Vector2(2, -36), "hand_b": Vector2(-20, 20),
			"weapon": -120.0, "stretch": 0.02}.merged(up)),
	]
	return m


## Investida: recua, trava a arma na frente e dispara rente ao chao.
static func _charge() -> AttackMove:
	var m := AttackMove.new()
	m.id = &"charge"
	m.duration = 0.54
	m.hit_start = 0.13
	m.hit_end = 0.3
	m.chain_time = 0.42
	m.arc_top = -130.0
	m.trail = false
	var brace := {"foot_f": Vector2(-34, -12), "foot_f_rot": 10.0, "foot_b": Vector2(20, -12)}
	var rush := {"foot_f": Vector2(-46, -24), "foot_f_rot": 50.0, "foot_b": Vector2(36, -20), "foot_b_rot": -14.0}
	var skid := {"foot_f": Vector2(-34, -13), "foot_f_rot": 24.0, "foot_b": Vector2(38, -12), "foot_b_rot": -8.0}
	m.keys = [
		_key(0.0, 1.0, {"hip": Vector2(-8, 10), "lean": -6.0, "head": 2.0, "hand_f": Vector2(-28, 14), "hand_b": Vector2(26, 2),
			"weapon": -6.0, "stretch": -0.05}.merged(brace)),
		_key(0.1, 0.5, {"hip": Vector2(-14, 14), "lean": -10.0, "head": 5.0, "hand_f": Vector2(-34, 10), "hand_b": Vector2(30, -2),
			"weapon": -4.0, "stretch": -0.08}.merged(brace)),
		_key(0.15, 1.2, {"hip": Vector2(14, 13), "lean": 34.0, "head": -10.0, "hand_f": Vector2(40, 4), "hand_b": Vector2(-28, 12),
			"weapon": 2.0, "stretch": -0.03}.merged(rush)),
		_key(0.3, 1.0, {"hip": Vector2(16, 14), "lean": 37.0, "head": -12.0, "hand_f": Vector2(41, 2), "hand_b": Vector2(-32, 8),
			"weapon": 0.0, "stretch": -0.03}.merged(rush)),
		_key(0.38, 0.4, {"hip": Vector2(4, 14), "lean": 8.0, "head": 2.0, "hand_f": Vector2(36, 12), "hand_b": Vector2(-18, 22),
			"weapon": 14.0, "stretch": -0.07}.merged(skid)),
		_key(0.54, 0.7, {"hip": Vector2(2, 8), "lean": 6.0, "head": 2.0, "hand_f": Vector2(24, 26), "hand_b": Vector2(-8, 26),
			"weapon": 34.0}.merged(skid)),
	]
	return m
