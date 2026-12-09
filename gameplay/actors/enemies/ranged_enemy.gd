## Monstro que ataca de longe (Cogumelo Cuspidor): mantem distancia do
## jogador, recua se ele chega perto e cospe o projetil do EnemyData.
class_name RangedEnemy
extends Enemy


func _state_chase(delta: float) -> void:
	var t := _target()
	if t == null or position.distance_to(t.position) > data.aggro_range * 1.4:
		_set_state(State.PATROL)
		return
	var dx := t.position.x - position.x
	facing = signf(dx) if dx != 0.0 else facing
	var dist := absf(dx)
	if dist < data.keep_distance * 0.6:
		velocity.x = -facing * data.move_speed      # recua sem virar as costas
	elif dist > data.attack_range:
		velocity.x = facing * data.move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)
		if _attack and _attack_timer <= 0.0 and is_on_floor() and absf(t.position.y - position.y) < 260.0:
			_start_attack()
	if is_on_wall():
		velocity.x = 0.0
	_apply_gravity(delta, 1.0)
