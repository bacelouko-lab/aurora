## Sala de testes: chao, paredes, plataformas em varias alturas e o boneco.
## E aqui que o combate do M1 sera ajustado.
extends Node2D


func _ready() -> void:
	var geo := LevelGeometry.new()
	geo.name = "Geometry"
	geo.solids = [
		Rect2(-200, 900, 3200, 200),   # chao
		Rect2(-200, -400, 200, 1300),  # parede esquerda
		Rect2(2800, -400, 200, 1300),  # parede direita
	]
	geo.platforms = [
		Rect2(300, 720, 360, 24),
		Rect2(800, 560, 360, 24),
		Rect2(1300, 400, 360, 24),
		Rect2(1900, 640, 480, 24),
	]
	add_child(geo)

	var dummy := TrainingDummy.new()
	dummy.name = "Dummy"
	dummy.position = Vector2(1600, 900)
	add_child(dummy)

	var cam := Camera2D.new()
	cam.name = "Camera"
	cam.position = Vector2(1300, 500)
	add_child(cam)

	var hint := Label.new()
	hint.text = "Sala de testes (M0). O personagem jogavel chega no M1."
	hint.position = Vector2(400, 980)
	hint.add_theme_font_size_override("font_size", 28)
	add_child(hint)
