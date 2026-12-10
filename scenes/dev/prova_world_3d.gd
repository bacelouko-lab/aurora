## Cenario da prova 3D em camadas de profundidade (2.5D): ceu e montanhas ao
## fundo, vila no meio, chao com grama na frente, uma plataforma e moitas em
## primeiro plano. Tudo e arte 2D do Mapa 1 em planos sem luz.
class_name ProvaWorld3D
extends Node3D

const BG := "res://assets/backgrounds/map_01/"
const TILE := 5.6
const WIDTH := 60.0


static func build() -> ProvaWorld3D:
	var w := ProvaWorld3D.new()
	w.name = "World"
	return w


func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.32, 0.17)
	env.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment.glow_enabled = true
	env.environment.glow_intensity = 0.6
	env.environment.glow_hdr_threshold = 0.9
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 10, 0)
	sun.light_color = Color(1.0, 0.95, 0.85)
	add_child(sun)
	for i: int in 3:
		_backdrop("fundo_distante.png", Vector3(-40 + i * 80, 9, -40), 30.0)
	for i: int in 5:
		_backdrop("fundo_medio.png", Vector3(-30 + i * 30, 1.0, -12), 10.0)
	for i: int in int(WIDTH / TILE) + 2:
		_backdrop("chao.png", Vector3(-12 + i * TILE, -0.45, -0.6), 1.15)
	_solid(Rect2(-12, -2, WIDTH, 2))
	_platform(Vector3(11.5, 2.0, 0))
	for x: float in [-3.0, 7.5, 18.0]:
		var front := _backdrop("chao.png", Vector3(x, -0.95, 1.6), 0.6)
		front.modulate = Color(0.85, 0.8, 0.75)


func _platform(at: Vector3) -> void:
	var s := _backdrop("plataforma.png", at + Vector3(0, -0.35, -0.6), 0.87)
	var width := s.texture.get_width() * s.pixel_size * 0.9
	_solid(Rect2(at.x - width * 0.5, at.y - 0.25, width, 0.25))


## Bloco solido no plano X/Y (z vai de -2 a 2).
func _solid(rect: Rect2) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(rect.size.x, rect.size.y, 4)
	shape.shape = box
	shape.position = Vector3(rect.get_center().x, rect.get_center().y, 0)
	body.add_child(shape)
	add_child(body)


## Plano 2D desenhado sem luz, com [param height] metros de altura.
func _backdrop(file: String, pos: Vector3, height: float) -> Sprite3D:
	var tex := load(BG + file) as Texture2D
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = height / tex.get_height()
	s.shaded = false
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.position = pos
	add_child(s)
	return s
