## Visual do Cogumelo Cuspidor: chapeu, corpo, pes, olhos e boca. Incha antes
## de cuspir (telegrafia), abre a boca no disparo e fica tonto ao cair.
class_name MushroomVisual
extends PartMonsterVisual


func _dir() -> String:
	return "res://art/enemy/mushroom_spitter/"


func _part_list() -> Array:
	return [
		{&"n": &"foot_b", &"f": "pe_tras", &"c": Vector2(22, -15), &"z": 1},
		{&"n": &"body", &"f": "corpo", &"c": Vector2(0, -58), &"p": Vector2(0, -14), &"z": 2},
		{&"n": &"foot_f", &"f": "pe_frente", &"c": Vector2(-28, -15), &"z": 3},
		{&"n": &"cap", &"f": "chapeu", &"c": Vector2(6, -126), &"p": Vector2(6, -84), &"z": 4, &"parent": &"body"},
		{&"n": &"eyes", &"f": "olhos_bravos", &"c": Vector2(-18, -64), &"z": 5, &"parent": &"body"},
		{&"n": &"mouth", &"f": "boca_fechada", &"c": Vector2(-18, -44), &"z": 5, &"parent": &"body"},
	]


func _shadow_radius() -> Vector2:
	return Vector2(36, 7)


func _animate(state: int, _delta: float) -> void:
	var walk := sin(_time * 12.0) if _moving() else 0.0
	_pose(&"foot_f", 0.0, Vector2(walk * 6.0, -maxf(0.0, walk) * 8.0))
	_pose(&"foot_b", 0.0, Vector2(-walk * 6.0, -maxf(0.0, -walk) * 8.0))
	var tele := enemy.is_telegraphing()
	var attacking := state == Enemy.State.ATTACK and not tele
	var down := state in [Enemy.State.LAUNCHED, Enemy.State.KNOCKDOWN, Enemy.State.DEAD]
	var body_rot := 0.0
	if tele:
		body_rot = 8.0          # puxa o ar, inclina para tras
	elif attacking:
		body_rot = -12.0        # cospe para a frente
	elif down:
		body_rot = 25.0
	_pose(&"body", body_rot, Vector2(0, absf(walk) * -3.0))
	_pose(&"cap", sin(_time * 2.0) * 2.0 + (-6.0 if tele else 0.0))
	_set_tex(&"eyes", _eyes_for(state, "olhos_bravos", "olhos_fechados", "olhos_tontos"))
	_set_tex(&"mouth", "boca_aberta" if attacking or down or state == Enemy.State.HITSTUN else "boca_fechada")


func _target_squash(state: int) -> Vector2:
	if enemy.is_telegraphing():
		return Vector2(1.12, 0.9)   # bochechas cheias antes do cuspe
	return super(state)
