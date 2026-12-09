## Mapa 1 (Campos de Aurora), primeira versao jogavel com a arte final:
## chao, terra, plataformas de madeira e cogumelo, decoracao, fundo com
## parallax e Gotinhas. E uma instancia: reset de pontos fica bloqueado.
## No M3 o layout passa para MapData; por enquanto fica aqui.
class_name Map01
extends Node2D

const TILES := "res://art/map/map1/tiles/"
const BG := "res://art/map/map1/bg/"
const ART_SCALE := 0.5
## Terra menor que o chao para as pedras combinarem com as da faixa de grama.
const DIRT_SCALE := 0.33
const GROUND_Y := 900.0
const SKY_COLOR := Color(0.36, 0.69, 0.98)
const DIRT_COLOR := Color(0.85, 0.52, 0.23)
## Plataformas de madeira: canto esquerdo do topo (onde se pisa).
const FIELD_WOOD := [Vector2(700, 740), Vector2(1050, 590), Vector2(2350, 720), Vector2(2700, 570), Vector2(3900, 730)]
## Cogumelos: base no chao (x do centro).
const FIELD_MUSHROOMS := [1650.0, 3300.0]
## Monstros do campo: [id, posicao]. O Lobo de Slime (elite) guarda a toca.
const FIELD_ENEMIES := [
	[&"enemy.slime_drop", Vector2(1200, 900)], [&"enemy.slime_drop", Vector2(1500, 900)],
	[&"enemy.slime_drop", Vector2(1120, 590)], [&"enemy.mushroom_spitter", Vector2(1900, 900)],
	[&"enemy.beetle_drone", Vector2(2300, 900)], [&"enemy.slime_drop", Vector2(2500, 900)],
	[&"enemy.mushroom_spitter", Vector2(2780, 570)], [&"enemy.slime_drop", Vector2(3100, 900)],
	[&"enemy.beetle_drone", Vector2(3500, 900)], [&"enemy.mushroom_spitter", Vector2(3700, 900)],
	[&"enemy.slime_drop", Vector2(4000, 730)], [&"enemy.slime_wolf", Vector2(4300, 900)],
]
const FIELD_DECOR := [["arbusto", 260.0], ["flores", 520.0], ["tufo_grama", 900.0], ["pedra", 1350.0],
	["flores", 2050.0], ["arbusto", 2200.0], ["tufo_grama", 2620.0], ["pedra", 3050.0],
	["flores", 3550.0], ["arbusto", 3980.0], ["tufo_grama", 4400.0], ["flores", 4600.0]]
const HELP := "Campos de Aurora: Gotinhas, Cogumelos, Besouros e o Lobo de Slime.\nPortal a esquerda: sala de treino. Portal no fim: Toca do Alfa (chefe). Y entra."

var session: PlaySession
## Layout (a Toca do Alfa troca estes valores em _layout()).
var width := 4800.0
var wood: Array = FIELD_WOOD
var mushrooms: Array = FIELD_MUSHROOMS
var decor: Array = FIELD_DECOR
var bg_tint := Color.WHITE
var ground_tint := Color.WHITE
var player: Player
var _layers: Array = []   # [sprite, scroll, x inicial]


func _ready() -> void:
	_layout()
	RenderingServer.set_default_clear_color(SKY_COLOR * bg_tint)
	GameState.in_town = false
	_build_background()
	_build_collision()
	_build_ground()
	_build_platforms()
	_build_decor()
	session = PlaySession.create(self, Vector2(300, 880), Rect2(0, -500, width, 1660))
	player = session.player
	_populate()


## Ajusta o layout antes de montar (sobrescrito pela Toca do Alfa).
func _layout() -> void:
	pass


## Monstros, portais e texto de ajuda.
func _populate() -> void:
	for e: Array in FIELD_ENEMIES:
		session.add_spawn(e[0], e[1], 8.0)
	_add_portal(&"training_room", "Sala de treino", 110.0)
	_add_portal(&"map_01_boss", "Toca do Alfa", width - 110.0)
	add_child(PlaySession.help_label(HELP))
	EventBus.area_entered.emit(&"map.01", &"field")


func _add_portal(target: StringName, caption: String, x: float) -> Portal:
	var portal := Portal.new()
	portal.target_scene = target
	portal.caption = caption
	portal.position = Vector2(x, GROUND_Y)
	add_child(portal)
	return portal


func _exit_tree() -> void:
	RenderingServer.set_default_clear_color(Color(0.3, 0.3, 0.3))


func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D


# --- Fundo ---------------------------------------------------------------------

func _build_background() -> void:
	# Fundo distante: ceu e nuvens, quase parado.
	_add_parallax(_tex(BG + "fundo_distante.png"), 0.1, 1.5, GROUND_Y + 120.0, Color.WHITE, -20, 724)
	# Fundo medio: arvores e moinho, mais claro e menos saturado (Art Bible).
	# A arte tem 132 px transparentes embaixo; a base do desenho fica em y = 592.
	_add_parallax(_tex(BG + "fundo_medio.png"), 0.4, 0.8, GROUND_Y + 8.0, Color(1.2, 1.2, 1.24), -10, 592)


## Camada repetida na horizontal. A linha [param content_bottom] da imagem
## (em pixels da arte) fica em [param bottom_y] no mundo.
## [param scroll]: 0 = parada na tela, 1 = anda junto com o mundo.
func _add_parallax(tex: Texture2D, scroll: float, scale_f: float, bottom_y: float, tint: Color, z: int, content_bottom: float) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, (width * 2.0 + 4000.0) / scale_f, tex.get_height())
	s.scale = Vector2(scale_f, scale_f)
	s.position = Vector2(-2000.0, bottom_y - content_bottom * scale_f)
	s.modulate = tint * bg_tint
	s.z_index = z
	add_child(s)
	_layers.append([s, scroll, s.position.x])


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var cx := cam.get_screen_center_position().x
	for l: Array in _layers:
		(l[0] as Sprite2D).position.x = float(l[2]) + cx * (1.0 - float(l[1]))


# --- Chao e plataformas ---------------------------------------------------------

func _build_collision() -> void:
	var geo := LevelGeometry.new()
	geo.show_shapes = false
	geo.solids = [Rect2(-200, GROUND_Y, width + 400, 700), Rect2(-200, -600, 200, 1600), Rect2(width, -600, 200, 1600)]
	var plats: Array[Rect2] = []
	for p: Vector2 in wood:
		plats.append(Rect2(p.x + 8, p.y, 326 * ART_SCALE - 16, 20))
	for x: float in mushrooms:
		plats.append(Rect2(x - 70, _mushroom_top(), 140, 20))
	geo.platforms = plats
	add_child(geo)


func _build_ground() -> void:
	var strip := _tex(TILES + "chao_solido_meio_repetivel.png")
	var dirt := _tex(TILES + "terra_preenchimento.png")
	var strip_h := strip.get_height() * ART_SCALE
	# Na arte (2x) as folhas ocupam ~18 px acima do contorno e a faixa de grama
	# vem logo abaixo; o pe pisa no meio da grama (~11 px abaixo do contorno).
	var top := GROUND_Y - 20.0
	_tiled(dirt, Rect2(-200, top + strip_h - 6.0, width + 400, 700), DIRT_SCALE, -6)
	_tiled(strip, Rect2(-200, top, width + 400, strip_h), ART_SCALE, -5)
	# Degrade suave na emenda entre a faixa e a terra.
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(DIRT_COLOR, 0.0), Color(DIRT_COLOR, 0.55), Color(DIRT_COLOR, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	var seam := TextureRect.new()
	seam.texture = gt
	seam.position = Vector2(-200, top + strip_h - 16.0)
	seam.size = Vector2(width + 400, 24)
	seam.z_index = -4
	add_child(seam)


## Sprite repetido cobrindo [param rect] (em pixels do jogo).
func _tiled(tex: Texture2D, rect: Rect2, scale_f: float, z: int) -> void:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO, rect.size / scale_f)
	s.scale = Vector2(scale_f, scale_f)
	s.position = rect.position
	s.z_index = z
	s.modulate = ground_tint
	add_child(s)


func _mushroom_top() -> float:
	return GROUND_Y - 182 * ART_SCALE + 10.0


func _build_platforms() -> void:
	for p: Vector2 in wood:
		_prop("plataforma_madeira", Vector2(p.x, p.y - 18.0), false, -3)
	for x: float in mushrooms:
		var tex := _tex(TILES + "cogumelo_plataforma.png")
		_prop("cogumelo_plataforma", Vector2(x - tex.get_width() * ART_SCALE / 2.0, GROUND_Y + 4.0), true, -3)


func _build_decor() -> void:
	for d: Array in decor:
		_prop(d[0], Vector2(d[1], GROUND_Y + 6.0), true, -3)


## Peca de cenario. [param pos] e o canto superior esquerdo, ou o inferior se [param bottom].
func _prop(name: String, pos: Vector2, bottom: bool, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex(TILES + name + ".png")
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.scale = Vector2(ART_SCALE, ART_SCALE)
	s.position = pos - Vector2(0, s.texture.get_height() * ART_SCALE if bottom else 0.0)
	s.z_index = z
	s.modulate = ground_tint
	add_child(s)
	return s
