## Sala de testes do combate (M1): jogador, boneco de dano e monstros de
## teste que renascem. F5 recoloca todos; F4 mostra as hitboxes.
extends Node2D

const BOUNDS := Rect2(-200, -500, 3200, 1750)
const RESPAWN_SECONDS := 3.0
const SPAWNS := [
	[&"enemy.training_dummy", Vector2(1100, 900)],
	[&"enemy.test_slime", Vector2(1800, 900)],
	[&"enemy.test_slime", Vector2(2100, 640)],
	[&"enemy.test_brute", Vector2(2500, 900)],
]

var player: Player
var dummy: Enemy
var _dummy_label := Label.new()
var _dps_window: Array[Vector2] = []   # (tempo, dano)
var _last_dummy_total: int = 0


func _ready() -> void:
	_build_geometry()
	player = Player.new()
	player.name = "Player"
	player.position = Vector2(400, 880)
	add_child(player)
	for i in SPAWNS.size():
		_spawn_enemy(i)
	var cam := FollowCamera.new()
	cam.name = "Camera"
	cam.target = player
	cam.set_bounds(BOUNDS)
	add_child(cam)
	cam.snap_to_target()
	add_child(DamageNumbers.new())
	var hud := CombatHud.new()
	hud.player = player
	add_child(hud)
	_dummy_label.add_theme_font_size_override("font_size", 20)
	_dummy_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dummy_label.add_theme_constant_override("outline_size", 6)
	add_child(_dummy_label)
	_add_help()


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


func _spawn_enemy(index: int) -> void:
	var e := Enemy.new()
	e.data_id = SPAWNS[index][0]
	e.position = SPAWNS[index][1]
	add_child(e)
	if e.data_id == &"enemy.training_dummy":
		dummy = e
		_last_dummy_total = 0
		_dps_window.clear()
	e.died.connect(func(_x: Enemy) -> void: _respawn_later(index))


func _respawn_later(index: int) -> void:
	await get_tree().create_timer(RESPAWN_SECONDS).timeout
	if is_inside_tree():
		_spawn_enemy(index)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_respawn"):
		for child in get_children():
			if child is Enemy:
				child.queue_free()
		for i in SPAWNS.size():
			_spawn_enemy.call_deferred(i)
		player.respawn()


func _process(_delta: float) -> void:
	if dummy == null or not is_instance_valid(dummy):
		_dummy_label.text = ""
		return
	var now := Time.get_ticks_msec() / 1000.0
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


func _add_help() -> void:
	var layer := CanvasLayer.new()
	var help := Label.new()
	help.text = "Mover: A/D  Pular: Espaco  Descer: S+Espaco  Ataque: J  Dash: K  Esquiva: L\nSkills: U I  Especial: Ç  |  F3 debug  F4 hitboxes  F5 recolocar"
	help.add_theme_font_size_override("font_size", 20)
	help.add_theme_color_override("font_outline_color", Color.BLACK)
	help.add_theme_constant_override("outline_size", 6)
	help.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	help.position = Vector2(40, -60)
	layer.add_child(help)
	add_child(layer)
