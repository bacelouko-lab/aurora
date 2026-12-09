## Visual do Besouro-Zangao: corpo com chifre, asas batendo rapido (de tras
## meio transparente), tres perninhas soltas. Inclina para o mergulho.
class_name BeetleVisual
extends PartMonsterVisual

const WING_ALPHA := 0.85


func _dir() -> String:
	return "res://art/enemy/beetle_drone/"


func _part_list() -> Array:
	var wing := Color(1, 1, 1, WING_ALPHA)
	return [
		{&"n": &"wing_b", &"f": "asa_tras", &"c": Vector2(34, -160), &"p": Vector2(20, -128), &"z": 0, &"tint": wing},
		{&"n": &"leg_b", &"f": "perna_tras", &"c": Vector2(28, -22), &"p": Vector2(28, -36), &"z": 1},
		{&"n": &"leg_m", &"f": "perna_meio", &"c": Vector2(2, -18), &"p": Vector2(2, -32), &"z": 1},
		{&"n": &"leg_f", &"f": "perna_frente", &"c": Vector2(-24, -22), &"p": Vector2(-24, -36), &"z": 1},
		{&"n": &"body", &"f": "corpo", &"c": Vector2(0, -92), &"z": 2},
		{&"n": &"eyes", &"f": "olhos_abertos", &"c": Vector2(-28, -92), &"z": 3, &"parent": &"body"},
		{&"n": &"wing_f", &"f": "asa_frente", &"c": Vector2(14, -162), &"p": Vector2(4, -128), &"z": 4, &"tint": wing},
	]


func _shadow_radius() -> Vector2:
	return Vector2(30, 6)


func _animate(state: int, _delta: float) -> void:
	var down := state in [Enemy.State.LAUNCHED, Enemy.State.KNOCKDOWN, Enemy.State.DEAD]
	var flap := sin(_time * 42.0)
	var flying := not down
	for w: StringName in [&"wing_f", &"wing_b"]:
		var pv: Node2D = _pivots[w]
		pv.rotation = deg_to_rad((flap * 28.0 - 10.0) if flying else 40.0)
		pv.scale = Vector2(1.0, 0.75 + 0.25 * absf(flap)) if flying else Vector2.ONE
	var i := 0
	for l: StringName in [&"leg_f", &"leg_m", &"leg_b"]:
		_pose(l, sin(_time * 5.0 + i) * 14.0)
		i += 1
	var tilt := 0.0
	if state == Enemy.State.ATTACK and not enemy.is_telegraphing():
		tilt = -28.0       # nariz para baixo no mergulho
	elif enemy.is_telegraphing():
		tilt = 12.0
	elif down:
		tilt = 160.0 if state == Enemy.State.KNOCKDOWN else 40.0
	_pose(&"body", 0.0, Vector2(0, sin(_time * 4.0) * 6.0))
	_root.rotation = lerp_angle(_root.rotation, deg_to_rad(tilt), clampf(10.0 * get_process_delta_time(), 0.0, 1.0))
	var eyes := _eyes_for(state, "olhos_abertos", "", "olhos_tontos")
	if state == Enemy.State.ATTACK or state == Enemy.State.CHASE:
		eyes = "olhos_bravos" if eyes == "olhos_abertos" else eyes
	_set_tex(&"eyes", eyes)
