class_name ContactShadow
extends Node2D
## Sombra oval no chao embaixo de um ator. Procura o piso com um raio para baixo
## e fica nele; quanto mais alto o ator, menor e mais clara a sombra.

const MAX_DROP := 400.0
const FLOOR_MASK := 0b11  # camadas 1 (mundo) e 2 (plataforma)

var radius: Vector2
var alpha: float
var _ground_alpha: float = 0.0


func _init(p_radius: Vector2 = Vector2(30, 7), p_alpha: float = 0.45) -> void:
	radius = p_radius
	alpha = p_alpha
	top_level = true
	z_as_relative = false
	z_index = -2  # acima do chao (-5) e abaixo dos atores (0)


func _physics_process(_delta: float) -> void:
	var parent := get_parent() as Node2D
	if parent == null:
		return
	var from := parent.global_position + Vector2(0, -4)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, MAX_DROP), FLOOR_MASK)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		_ground_alpha = 0.0
	else:
		var floor_pos: Vector2 = hit[&"position"]
		global_position = Vector2(from.x, floor_pos.y)
		var t := clampf((floor_pos.y - from.y) / MAX_DROP, 0.0, 1.0)
		_ground_alpha = 1.0 - t
		scale = Vector2.ONE * lerpf(1.0, 0.5, t)
	queue_redraw()


func _draw() -> void:
	if _ground_alpha <= 0.0:
		return
	var a := alpha * _ground_alpha
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, radius.y / radius.x))
	draw_circle(Vector2.ZERO, radius.x, Color(0.1, 0.12, 0.05, a * 0.6))
	draw_circle(Vector2.ZERO, radius.x * 0.7, Color(0.1, 0.12, 0.05, a))
