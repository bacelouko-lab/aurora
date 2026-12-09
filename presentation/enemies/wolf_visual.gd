## Visual do Lobo de Slime (elite do Mapa 1).
class_name WolfVisual
extends QuadrupedVisual


func _dir() -> String:
	return "res://art/enemy/slime_wolf/"


func _part_list() -> Array:
	return [
		{&"n": &"leg_ff", &"f": "pata_frente_longe", &"c": Vector2(-40, -72), &"p": Vector2(-40, -128), &"z": 0},
		{&"n": &"leg_bf", &"f": "pata_tras_longe", &"c": Vector2(118, -78), &"p": Vector2(118, -140), &"z": 0},
		{&"n": &"tail", &"f": "rabo", &"c": Vector2(170, -250), &"p": Vector2(120, -190), &"z": 1},
		{&"n": &"torso", &"f": "torso", &"c": Vector2(30, -160), &"z": 2},
		{&"n": &"leg_fn", &"f": "pata_frente_perto", &"c": Vector2(-82, -72), &"p": Vector2(-82, -130), &"z": 3},
		{&"n": &"leg_bn", &"f": "pata_tras_perto", &"c": Vector2(80, -82), &"p": Vector2(80, -150), &"z": 3},
		{&"n": &"mane", &"f": "juba", &"c": Vector2(-50, -215), &"z": 4},
		{&"n": &"jaw", &"f": "mandibula", &"c": Vector2(-150, -232), &"p": Vector2(-118, -258), &"z": 5},
		{&"n": &"head", &"f": "cabeca", &"c": Vector2(-100, -300), &"p": Vector2(-60, -230), &"z": 6},
		{&"n": &"eyes", &"f": "olhos_bravos", &"c": Vector2(-110, -300), &"z": 7, &"parent": &"head"},
	]


func _shadow_radius() -> Vector2:
	return Vector2(80, 12)
