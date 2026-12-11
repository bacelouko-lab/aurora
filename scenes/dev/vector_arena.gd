## Arena do visual feito por codigo: o Aprendiz desenhado e animado so com
## codigo (ApprenticeAnimator), bonecos de treino, cenario em parallax e
## efeitos de impacto. Usa o mesmo Player e os mesmos dados de combate do jogo.
## Abra esta cena e aperte F6 (rodar a cena atual).
extends Node2D

const FLOOR_Y := 900.0
const LEFT := -400.0
const RIGHT := 3400.0
const CAMERA_ZOOM := Vector2(1.3, 1.3)
## Camera acima do jogador: o chao fica perto da parte de baixo da tela.
const CAMERA_LIFT := -230.0
const HELP := "Mover: A/D ou setas   Pular: W   Ataque (combo): Z   Dash: toque duplo A/D\nEsquiva: Espaco   Skills: U (corte ascendente)  I (investida)   Especial: Ç   F4: hitboxes"
const PLATFORMS: Array[Rect2] = [Rect2(1900, 700, 320, 24), Rect2(2400, 560, 320, 24)]

var player: Player
var animator: ApprenticeAnimator
var camera: FollowCamera
var dummies: Array[Enemy] = []


func _ready() -> void:
	_build_geometry()
	add_child(ParallaxBackdrop.new(FLOOR_Y, LEFT, RIGHT, FLOOR_Y + CAMERA_LIFT))
	player = Player.new()
	player.name = "Player"
	player.position = Vector2(500, FLOOR_Y - 2.0)
	add_child(player)
	animator = ApprenticeAnimator.new(player)
	player.add_child(animator)
	for x: float in [1050.0, 1500.0]:
		dummies.append(_add_dummy(Vector2(x, FLOOR_Y - 2.0)))
	camera = FollowCamera.new()
	camera.name = "Camera"
	camera.zoom = CAMERA_ZOOM
	camera.vertical_offset = CAMERA_LIFT
	camera.target = player
	camera.set_bounds(Rect2(LEFT, -400, RIGHT - LEFT, FLOOR_Y + 210.0 + 400.0))
	add_child(camera)
	camera.snap_to_target()
	add_child(ImpactFx.new(camera, animator))
	add_child(DamageNumbers.new())
	add_child(ComboCounter.new())
	add_child(PlaySession.help_label(HELP))


func _build_geometry() -> void:
	var geo := LevelGeometry.new()
	geo.name = "Geometry"
	geo.show_shapes = false
	geo.solids = [
		Rect2(LEFT, FLOOR_Y, RIGHT - LEFT, 600),
		Rect2(LEFT - 200, -600, 200, 1500),
		Rect2(RIGHT, -600, 200, 1500),
	]
	geo.platforms = PLATFORMS
	add_child(geo)


func _add_dummy(at: Vector2) -> Enemy:
	var e := EnemyFactory.create(&"enemy.training_dummy")
	e.position = at
	add_child(e)
	e.add_child(DummyVisual.new(e))
	return e


func _physics_process(_delta: float) -> void:
	# Na arena a barra de especial enche sozinha para testar o Ç.
	if player and not player.energy.is_full():
		player.energy.add(0.4)


## Plataformas de madeira desenhadas por codigo.
func _draw() -> void:
	for r in PLATFORMS:
		var plank := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end + Vector2(-6, 6), Vector2(r.position.x + 6, r.end.y + 6)])
		VectorDraw.draw_shape(self, plank, Color(0.66, 0.45, 0.27), Color(0.5, 0.32, 0.18), 3.0)
		var x := r.position.x + 40.0
		while x < r.end.x - 20.0:
			draw_line(Vector2(x, r.position.y + 3), Vector2(x, r.end.y + 3), Color(0.45, 0.28, 0.16), 2.0)
			x += 60.0
		for px: float in [r.position.x + 24.0, r.end.x - 24.0]:
			draw_rect(Rect2(px - 8.0, r.end.y + 4.0, 16.0, FLOOR_Y - r.end.y - 4.0), Color(0.5, 0.33, 0.2))
