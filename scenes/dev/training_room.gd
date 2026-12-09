## Sala de testes (M1 combate + M2 RPG): jogador com o personagem salvo,
## boneco de dano e monstros que dao EXP e loot. Conta como cidade (reset liberado).
## F5 recoloca todos; F6 +EXP; F7 solta um item; F8 salva; F9 troca a aparencia.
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
var visual: CharacterVisual
var rewards := RewardSpawner.new()
var dummy: Enemy
var _dummy_label := Label.new()
var _dps_window: Array[Vector2] = []   # (tempo, dano)
var _last_dummy_total: int = 0


func _ready() -> void:
	_build_geometry()
	player = Player.new()
	player.name = "Player"
	player.position = Vector2(400, 880)
	player.show_placeholder = false
	add_child(player)
	player.add_child(CharacterLink.new(player))
	visual = CharacterVisual.new(player)
	player.add_child(visual)
	GameState.in_town = true
	GameState.character_changed.connect(_refresh_visual)
	GameState.character_loaded.connect(_refresh_visual)
	_refresh_visual()
	add_child(rewards)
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
	add_child(RpgHud.new())
	add_child(CharacterWindow.new())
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


func _refresh_visual() -> void:
	if GameState.has_character():
		visual.apply_character(GameState.character)


func _unhandled_input(event: InputEvent) -> void:
	if _debug_rpg_keys(event):
		return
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


## Atalhos de teste do M2. Retorna true se tratou a tecla.
func _debug_rpg_keys(event: InputEvent) -> bool:
	if not GameState.has_character():
		return false
	if event.is_action_pressed(&"debug_exp"):
		var c := GameState.character
		GameState.grant_exp(maxi(1, GameState.progression.exp_to_next(c.level) / 2), c.level, &"debug")
	elif event.is_action_pressed(&"debug_drop"):
		var table := DataRegistry.get_data(&"loot.test_brute") as LootTableData
		var id: StringName = table.item_ids[randi() % table.item_ids.size()]
		var item := GameState.loot.generate_item(id, SeededRng.new(), 1.0)
		rewards.spawn_item(item, player.global_position + Vector2(player.facing * 80.0, -60))
	elif event.is_action_pressed(&"debug_save"):
		GameState.save_now()
		EventBus.toast.emit("Jogo salvo (slot %d)" % (GameState.current_slot + 1), Color(0.6, 0.9, 1))
	elif event.is_action_pressed(&"debug_look"):
		_cycle_look()
	else:
		return false
	return true


## Percorre corpo x cabelo x cor (a tela de criacao chega no M3).
func _cycle_look() -> void:
	var c := GameState.character
	var index := (1 if c.body == &"f" else 0) * 9 + (c.hair - 1) * 3 + c.hair_color
	index = (index + 1) % 18
	c.body = &"f" if index >= 9 else &"m"
	c.hair = (index % 9) / 3 + 1
	c.hair_color = index % 3
	GameState.notify_changed()


func _add_help() -> void:
	var layer := CanvasLayer.new()
	var help := Label.new()
	help.text = "Mover: A/D  Pular: W  Descer: S  Ataque: Z  Dash: AA/DD  Esquiva: Espaco\nSkills: U I O P  Especial: Ç  Pocoes: 1 2  Personagem: Tab\nF3 debug  F4 hitboxes  F5 recolocar  F6 +EXP  F7 item  F8 salvar  F9 aparencia"
	help.add_theme_font_size_override("font_size", 17)
	help.add_theme_color_override("font_outline_color", Color.BLACK)
	help.add_theme_constant_override("outline_size", 6)
	help.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	help.position = Vector2(-820, 24)
	layer.add_child(help)
	add_child(layer)
