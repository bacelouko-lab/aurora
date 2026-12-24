## Mola 2D amortecida, usada no balanco de cabelo, penas, mochila e saia.
class_name Spring2
extends RefCounted

var value := Vector2.ZERO
var velocity := Vector2.ZERO
var stiffness: float
var damping: float


func _init(p_stiffness: float = 160.0, p_damping: float = 13.0) -> void:
	stiffness = p_stiffness
	damping = p_damping


func update(target: Vector2, delta: float) -> Vector2:
	var steps := maxi(1, ceili(delta / 0.008))
	var dt := delta / steps
	for _i: int in steps:
		velocity += ((target - value) * stiffness - velocity * damping) * dt
		value += velocity * dt
	return value
