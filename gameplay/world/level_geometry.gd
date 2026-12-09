## Monta chao, paredes e plataformas a partir de retangulos.
## Usado na sala de testes enquanto os mapas reais (M3) nao existem.
## Plataformas finas sao "one-way": da para atravessar por baixo.
class_name LevelGeometry
extends Node2D

const WORLD_LAYER := 1        # camada "world"
const PLATFORM_LAYER := 2     # camada "platform"

@export var solids: Array[Rect2] = []
@export var platforms: Array[Rect2] = []
@export var solid_color := Color(0.30, 0.33, 0.40)
@export var platform_color := Color(0.45, 0.55, 0.40)
## Desenha os retangulos (sala de testes). Mapas com arte desligam.
@export var show_shapes := true


func _ready() -> void:
	for r in solids:
		_add_block(r, false)
	for r in platforms:
		_add_block(r, true)


func _add_block(rect: Rect2, one_way: bool) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 1 << ((PLATFORM_LAYER if one_way else WORLD_LAYER) - 1)
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	shape.one_way_collision = one_way
	body.add_child(shape)
	add_child(body)
	if not show_shapes:
		return
	var visual := ColorRect.new()
	visual.size = rect.size
	visual.position = -rect.size / 2.0
	visual.color = platform_color if one_way else solid_color
	body.add_child(visual)
