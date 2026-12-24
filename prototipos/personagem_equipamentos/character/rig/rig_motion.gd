## Movimento do personagem visto por ele mesmo (x positivo = para a frente).
## E a unica informacao que o jogo precisa passar para o visual.
class_name RigMotion
extends RefCounted

var velocity := Vector2.ZERO
var grounded := true


func _init(p_velocity: Vector2 = Vector2.ZERO, p_grounded: bool = true) -> void:
	velocity = p_velocity
	grounded = p_grounded
