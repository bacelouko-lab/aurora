## Sala de testes (M1 combate + M2 RPG): jogador com o personagem salvo,
## boneco de dano e monstros que dao EXP e loot. Conta como cidade (reset liberado).
## Portal a direita leva ao Mapa 1.
extends Node2D

const BOUNDS := Rect2(-200, -500, 3200, 1750)
const HELP := "Mover: A/D  Pular: W  Descer: S  Ataque: Z  Dash: AA/DD  Esquiva: Espaco\nSkills: U I O P  Especial: Ç  Pocoes: 1 2  Personagem: Tab  Interagir: Y\nF3 debug  F4 hitboxes  F5 recolocar  F6 +EXP  F7 item  F8 salvar  F9 aparencia  F10-F12 itens"

var session: PlaySession
var player: Player
var _dummy_label := Label.new()
var _dps_window: Array[Vector2] = []   # (tempo, dano)
var _last_dummy_total: int = 0


func _ready() -> void:
	_build_geometry()
	GameState.in_town = true
	session = PlaySession.create(self, Vector2(400, 880), BOUNDS)
	player = session.player
	session.add_spawn(&"enemy.training_dummy", Vector2(1100, 900))
	session.add_spawn(&"enemy.test_slime", Vector2(1800, 900))
	session.add_spawn(&"enemy.test_slime", Vector2(2100, 640))
	session.add_spawn(&"enemy.test_brute", Vector2(2500, 900))
	var portal := Portal.new()
	portal.target_scene = &"map_01"
	portal.caption = tr("MAP_01_FIELD")
	portal.position = Vector2(2720, 900)
	add_child(portal)
	_dummy_label.add_theme_font_size_override("font_size", 20)
	_dummy_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dummy_label.add_theme_constant_override("outline_size", 6)
	add_child(_dummy_label)
	add_child(PlaySession.help_label(HELP))


func _build_geometry() -> void:
	var geo := LevelGeometry.new()
	geo.name = "Geometry"
	geo.solids = [
		Rect2(-200, 900, 3200, 400),
		Rect2(-200, -500, 200, 1400),
		Rect2(2800, -500, 200, 1400),
	]
	geo.platforms = [
		Rect2(300, 720, 360, 24),
		Rect2(800, 560, 360, 24),
		Rect2(1300, 400, 360, 24),
		Rect2(1900, 640, 480, 24),
	]
	add_child(geo)


func _dummy() -> Enemy:
	for child in get_children():
		var e := child as Enemy
		if e and e.data_id == &"enemy.training_dummy" and not e.is_queued_for_deletion():
			return e
	return null


func _process(_delta: float) -> void:
	var dummy := _dummy()
	if dummy == null:
		_dummy_label.text = ""
		return
	var now := Time.get_ticks_msec() / 1000.0
	if dummy.total_damage_taken < _last_dummy_total:
		_last_dummy_total = 0
	var gained := dummy.total_damage_taken - _last_dummy_total
	_last_dummy_total = dummy.total_damage_taken
	if gained > 0:
		_dps_window.append(Vector2(now, gained))
	while not _dps_window.is_empty() and now - _dps_window[0].x > 5.0:
		_dps_window.pop_front()
	var sum := 0.0
	for e in _dps_window:
		sum += e.y
	_dummy_label.text = "Boneco | total: %d | DPS (5 s): %.0f" % [dummy.total_damage_taken, sum / 5.0]
	_dummy_label.position = dummy.position + Vector2(-140, -200)
