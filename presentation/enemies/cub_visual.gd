## Visual do lobinho invocado pelo Alfa: corpo unico (cabeca e corpo), duas
## patas usadas duas vezes (as de longe mais escuras) e rabo com chama.
class_name CubVisual
extends QuadrupedVisual

const FAR := Color(0.7, 0.7, 0.8)


func _init(p_enemy: Enemy = null) -> void:
	super(p_enemy)
	step_rate = 14.0


func _dir() -> String:
	return "res://art/enemy/alpha_cub/"


func _part_list() -> Array:
	return [
		{&"n": &"leg_ff", &"f": "pata_frente", &"c": Vector2(20, -92), &"p": Vector2(20, -160), &"z": 0, &"tint": FAR},
		{&"n": &"leg_bf", &"f": "pata_tras", &"c": Vector2(150, -98), &"p": Vector2(150, -170), &"z": 0, &"tint": FAR},
		{&"n": &"tail", &"f": "rabo", &"c": Vector2(205, -200), &"p": Vector2(140, -180), &"z": 1},
		{&"n": &"torso", &"f": "corpo", &"c": Vector2(20, -190), &"z": 2},
		{&"n": &"leg_fn", &"f": "pata_frente", &"c": Vector2(-10, -90), &"p": Vector2(-10, -160), &"z": 3},
		{&"n": &"leg_bn", &"f": "pata_tras", &"c": Vector2(115, -96), &"p": Vector2(115, -170), &"z": 3},
		{&"n": &"eyes", &"f": "olhos_bravos", &"c": Vector2(-62, -212), &"z": 4, &"parent": &"torso"},
	]


func _shadow_radius() -> Vector2:
	return Vector2(60, 10)


func _eyes_file(state: int) -> String:
	return _eyes_for(state, "olhos_bravos", "", "olhos_tontos")
