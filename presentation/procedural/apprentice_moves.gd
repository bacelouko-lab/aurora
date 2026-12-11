## Coreografia dos golpes do Aprendiz. Cada golpe tem tres poses-chave:
## preparo (fim do startup), impacto (fim dos quadros ativos) e continuacao
## (meio da recuperacao). O animador interpola entre elas com curvas:
## antecipacao lenta, golpe explosivo e assentamento suave.
## Golpes sem coreografia propria usam o corte 1.
class_name ApprenticeMoves
extends RefCounted

const F := -6.0  # ApprenticePoses.FOOT_GROUND_Y


## Devolve [preparo, impacto, continuacao] para o ID do ataque.
static func keys_for(attack_id: StringName) -> Array[RigPose]:
	match attack_id:
		&"attack.sword_ground_2": return _ground_2()
		&"attack.sword_ground_3": return _ground_3()
		&"attack.sword_air_1": return _air_1()
		&"attack.sword_air_2": return _air_2()
		&"attack.skill_rising_slash": return _rising()
		&"attack.skill_charge": return _thrust()
		&"attack.special_fury_blade": return _spin()
	return _ground_1()


## Golpe que gira o corpo inteiro durante os quadros ativos (graus).
static func spin_for(attack_id: StringName) -> float:
	return 720.0 if attack_id == &"attack.special_fury_blade" else 0.0


static func _grounded(values: Dictionary, foot_f: float, foot_b: float) -> RigPose:
	var p := RigPose.new(values)
	ApprenticePoses.plant_feet(p, Vector2(foot_f, F), Vector2(foot_b, F))
	return p


## Corte 1: diagonal de cima para baixo.
static func _ground_1() -> Array[RigPose]:
	return [
		_grounded({&"x": -4.0, &"y": 6.0, &"torso": -12.0, &"head": -4.0, &"sh_f": 165.0, &"el_f": 35.0, &"wr_f": 40.0,
			&"sh_b": 45.0, &"el_b": 40.0, &"sq": 0.04}, 14.0, -18.0),
		_grounded({&"x": 12.0, &"y": 12.0, &"torso": 22.0, &"head": 6.0, &"sh_f": 35.0, &"el_f": 5.0, &"wr_f": 35.0,
			&"sh_b": -40.0, &"el_b": 25.0, &"sq": -0.07}, 34.0, -22.0),
		_grounded({&"x": 10.0, &"y": 10.0, &"torso": 16.0, &"head": 2.0, &"sh_f": 20.0, &"el_f": 25.0, &"wr_f": 45.0,
			&"sh_b": -25.0, &"el_b": 35.0}, 32.0, -20.0),
	]


## Corte 2: de baixo para cima (reverso).
static func _ground_2() -> Array[RigPose]:
	return [
		_grounded({&"x": 4.0, &"y": 14.0, &"torso": 26.0, &"head": -6.0, &"sh_f": -35.0, &"el_f": 15.0, &"wr_f": -15.0,
			&"sh_b": 40.0, &"el_b": 50.0, &"sq": -0.06}, 30.0, -20.0),
		_grounded({&"x": 14.0, &"y": 0.0, &"torso": -10.0, &"head": -10.0, &"sh_f": 160.0, &"el_f": 10.0, &"wr_f": 15.0,
			&"sh_b": -50.0, &"el_b": 20.0, &"sq": 0.08}, 36.0, -24.0),
		_grounded({&"x": 12.0, &"y": 4.0, &"torso": -4.0, &"head": -4.0, &"sh_f": 140.0, &"el_f": 30.0, &"wr_f": 30.0,
			&"sh_b": -35.0, &"el_b": 30.0}, 34.0, -22.0),
	]


## Corte 3: golpe pesado por cima, quase batendo no chao.
static func _ground_3() -> Array[RigPose]:
	return [
		_grounded({&"x": -10.0, &"y": -8.0, &"torso": -22.0, &"head": -12.0, &"sh_f": 200.0, &"el_f": 40.0, &"wr_f": 30.0,
			&"sh_b": 160.0, &"el_b": 40.0, &"sq": 0.12}, 10.0, -22.0),
		_grounded({&"x": 22.0, &"y": 22.0, &"torso": 38.0, &"head": 14.0, &"sh_f": 45.0, &"el_f": 0.0, &"wr_f": 0.0,
			&"sh_b": 20.0, &"el_b": 20.0, &"sq": -0.16}, 46.0, -30.0),
		_grounded({&"x": 20.0, &"y": 18.0, &"torso": 30.0, &"head": 8.0, &"sh_f": 35.0, &"el_f": 10.0, &"wr_f": 10.0,
			&"sh_b": 5.0, &"el_b": 30.0}, 44.0, -28.0),
	]


static func _air_1() -> Array[RigPose]:
	return [
		RigPose.new({&"torso": -14.0, &"head": -6.0, &"sh_f": 190.0, &"el_f": 30.0, &"wr_f": 30.0, &"sh_b": 60.0, &"el_b": 30.0,
			&"hip_f": 50.0, &"kn_f": 80.0, &"hip_b": -10.0, &"kn_b": 50.0, &"sq": 0.06}),
		RigPose.new({&"torso": 20.0, &"head": 6.0, &"sh_f": 55.0, &"el_f": 5.0, &"wr_f": 20.0, &"sh_b": -40.0, &"el_b": 20.0,
			&"hip_f": 30.0, &"kn_f": 60.0, &"hip_b": -30.0, &"kn_b": 30.0, &"sq": -0.06}),
		RigPose.new({&"torso": 12.0, &"sh_f": 40.0, &"el_f": 25.0, &"wr_f": 35.0, &"sh_b": -20.0, &"el_b": 30.0,
			&"hip_f": 35.0, &"kn_f": 60.0, &"hip_b": -20.0, &"kn_b": 40.0}),
	]


## Golpe aereo 2: corte para baixo que crava o alvo no chao.
static func _air_2() -> Array[RigPose]:
	return [
		RigPose.new({&"rot": -15.0, &"torso": -18.0, &"head": -8.0, &"sh_f": 210.0, &"el_f": 30.0, &"wr_f": 20.0,
			&"sh_b": 150.0, &"el_b": 30.0, &"hip_f": 70.0, &"kn_f": 100.0, &"hip_b": 40.0, &"kn_b": 100.0, &"sq": 0.1}),
		RigPose.new({&"rot": 25.0, &"torso": 25.0, &"head": 10.0, &"sh_f": 20.0, &"el_f": 0.0, &"wr_f": 0.0,
			&"sh_b": -20.0, &"el_b": 30.0, &"hip_f": 20.0, &"kn_f": 40.0, &"hip_b": -40.0, &"kn_b": 30.0, &"sq": -0.1}),
		RigPose.new({&"rot": 10.0, &"torso": 15.0, &"sh_f": 15.0, &"el_f": 20.0, &"wr_f": 20.0, &"sh_b": -10.0, &"el_b": 30.0,
			&"hip_f": 30.0, &"kn_f": 50.0, &"hip_b": -20.0, &"kn_b": 40.0}),
	]


## Corte ascendente: agacha e sobe com a lamina.
static func _rising() -> Array[RigPose]:
	return [
		_grounded({&"x": 0.0, &"y": 20.0, &"torso": 30.0, &"head": -10.0, &"sh_f": -40.0, &"el_f": 20.0, &"wr_f": -10.0,
			&"sh_b": 30.0, &"el_b": 60.0, &"sq": -0.15}, 26.0, -22.0),
		RigPose.new({&"x": 10.0, &"y": -24.0, &"torso": -14.0, &"head": -14.0, &"sh_f": 185.0, &"el_f": 0.0, &"wr_f": 0.0,
			&"sh_b": -60.0, &"el_b": 20.0, &"hip_f": 40.0, &"kn_f": 50.0, &"hip_b": -20.0, &"kn_b": 70.0, &"sq": 0.18}),
		RigPose.new({&"x": 8.0, &"y": -10.0, &"torso": -6.0, &"head": -6.0, &"sh_f": 165.0, &"el_f": 20.0, &"wr_f": 20.0,
			&"sh_b": -30.0, &"el_b": 30.0, &"hip_f": 30.0, &"kn_f": 50.0, &"hip_b": -15.0, &"kn_b": 50.0}),
	]


## Investida: estocada reta para a frente.
static func _thrust() -> Array[RigPose]:
	return [
		_grounded({&"x": -12.0, &"y": 10.0, &"torso": 10.0, &"head": -8.0, &"sh_f": 40.0, &"el_f": 110.0, &"wr_f": -40.0,
			&"sh_b": 70.0, &"el_b": 40.0, &"sq": -0.05}, 18.0, -26.0),
		_grounded({&"x": 26.0, &"y": 14.0, &"torso": 30.0, &"head": -14.0, &"sh_f": 95.0, &"el_f": 0.0, &"wr_f": 0.0,
			&"sh_b": -60.0, &"el_b": 10.0, &"sq": -0.12}, 52.0, -30.0),
		_grounded({&"x": 22.0, &"y": 12.0, &"torso": 22.0, &"head": -8.0, &"sh_f": 85.0, &"el_f": 15.0, &"wr_f": 5.0,
			&"sh_b": -40.0, &"el_b": 30.0}, 48.0, -28.0),
	]


## Lamina furiosa: giro com a espada estendida.
static func _spin() -> Array[RigPose]:
	return [
		_grounded({&"y": 16.0, &"torso": -20.0, &"head": -10.0, &"sh_f": 130.0, &"el_f": 20.0, &"wr_f": 30.0,
			&"sh_b": 120.0, &"el_b": 30.0, &"sq": -0.1}, 20.0, -24.0),
		RigPose.new({&"y": -30.0, &"torso": 10.0, &"head": 0.0, &"sh_f": 95.0, &"el_f": 0.0, &"wr_f": 0.0,
			&"sh_b": 90.0, &"el_b": 10.0, &"hip_f": 60.0, &"kn_f": 100.0, &"hip_b": 30.0, &"kn_b": 100.0, &"sq": 0.05}),
		_grounded({&"x": 12.0, &"y": 14.0, &"torso": 24.0, &"head": 6.0, &"sh_f": 40.0, &"el_f": 10.0, &"wr_f": 20.0,
			&"sh_b": -30.0, &"el_b": 30.0}, 40.0, -26.0),
	]
