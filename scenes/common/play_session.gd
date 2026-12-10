## Monta o que toda area jogavel precisa: jogador ligado ao personagem salvo,
## visual, camera, HUDs, janela do personagem, drops e monstros que renascem.
## Tambem trata os atalhos de teste do M2 (F6-F12) e os portais.
class_name PlaySession
extends Node

var room: Node2D
var player: Player
var visual: CharacterVisual
## Arte V2 (sprite sheets); cai no visual antigo onde ainda nao ha animacao.
var sheet_visual: SheetCharacterVisual
var camera: FollowCamera
var rewards := RewardSpawner.new()
## Cada entrada: [id do monstro, posicao, segundos para renascer].
var _spawns: Array = []


static func create(p_room: Node2D, spawn: Vector2, bounds: Rect2) -> PlaySession:
	var s := PlaySession.new()
	s.name = "PlaySession"
	s.room = p_room
	p_room.add_child(s)
	s._build(spawn, bounds)
	return s


func _build(spawn: Vector2, bounds: Rect2) -> void:
	player = Player.new()
	player.name = "Player"
	player.position = spawn
	player.show_placeholder = false
	room.add_child(player)
	player.add_child(CharacterLink.new(player))
	visual = CharacterVisual.new(player)
	player.add_child(visual)
	sheet_visual = SheetCharacterVisual.new(player, visual)
	player.add_child(sheet_visual)
	player.interact_requested.connect(_on_interact)
	room.add_child(rewards)
	camera = FollowCamera.new()
	camera.name = "Camera"
	camera.target = player
	camera.set_bounds(bounds)
	room.add_child(camera)
	camera.snap_to_target()
	room.add_child(DamageNumbers.new())
	room.add_child(CombatVfx.new(player))
	room.add_child(ProjectileVfx.new())
	var hud := CombatHud.new()
	hud.player = player
	room.add_child(hud)
	room.add_child(RpgHud.new())
	room.add_child(BossBar.new())
	room.add_child(CharacterWindow.new())
	GameState.character_changed.connect(_refresh_visual)
	GameState.character_loaded.connect(_refresh_visual)
	_refresh_visual()


func _refresh_visual() -> void:
	if GameState.has_character() and is_instance_valid(visual):
		visual.apply_character(GameState.character)
		# Por enquanto so existe a ficha do Aprendiz masculino.
		sheet_visual.enabled = GameState.character.body == &"m"
		sheet_visual.apply_character(GameState.character)


## Coloca um monstro que renasce [param respawn] segundos depois de morrer
## (negativo = nao renasce, mas volta no F5).
func add_spawn(enemy_id: StringName, pos: Vector2, respawn: float = 3.0) -> Enemy:
	_spawns.append([enemy_id, pos, respawn])
	return _spawn(_spawns.size() - 1)


func _spawn(index: int) -> Enemy:
	var e := spawn_once(_spawns[index][0], _spawns[index][1])
	if float(_spawns[index][2]) >= 0.0:
		e.died.connect(func(_x: Enemy) -> void: _respawn_later(index))
	return e


## Coloca um monstro que nao renasce (invocados, chefe). Chefes podem pedir
## invocacoes, que entram por aqui tambem.
func spawn_once(enemy_id: StringName, pos: Vector2) -> Enemy:
	var e := EnemyFactory.create(enemy_id)
	e.position = pos
	room.add_child(e)
	EnemyVisuals.attach(e)
	if e is BossAlpha:
		(e as BossAlpha).summon_requested.connect(func(id: StringName, at: Vector2) -> void: spawn_once.call_deferred(id, at))
	return e


func _respawn_later(index: int) -> void:
	await get_tree().create_timer(float(_spawns[index][2])).timeout
	if is_inside_tree():
		_spawn(index)


## Recoloca todos os monstros e o jogador (F5).
func reset_all() -> void:
	for child in room.get_children():
		if child is Enemy:
			child.queue_free()
	for i in _spawns.size():
		_spawn.call_deferred(i)
	player.respawn()


func _on_interact() -> void:
	for node in get_tree().get_nodes_in_group(&"portal"):
		var portal := node as Portal
		if portal and portal.is_player_inside():
			portal.enter()
			return


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.has_character():
		return
	if event.is_action_pressed(&"debug_respawn"):
		reset_all()
	elif event.is_action_pressed(&"debug_exp"):
		var c := GameState.character
		GameState.grant_exp(maxi(1, GameState.progression.exp_to_next(c.level) / 2), c.level, &"debug")
	elif event.is_action_pressed(&"debug_drop"):
		var table := DataRegistry.get_data(&"loot.test_brute") as LootTableData
		var id: StringName = table.item_ids[randi() % table.item_ids.size()]
		rewards.spawn_item(GameState.loot.generate_item(id, SeededRng.new(), 1.0), player.global_position + Vector2(player.facing * 80.0, -60))
	elif event.is_action_pressed(&"debug_save"):
		GameState.save_now()
		EventBus.toast.emit("Jogo salvo (slot %d)" % (GameState.current_slot + 1), Color(0.6, 0.9, 1))
	elif event.is_action_pressed(&"debug_look"):
		_cycle_look()
	else:
		for slot: StringName in [&"weapon", &"head", &"back"]:
			if event.is_action_pressed(StringName("debug_" + slot)):
				var shown := sheet_visual.cycle_debug(slot)
				EventBus.toast.emit("Teste visual: %s" % (shown if shown != &"" else &"nada"), Color(0.6, 0.9, 1))


## Percorre corpo x cabelo x cor (a tela de criacao chega no M3).
func _cycle_look() -> void:
	var c := GameState.character
	var index := (1 if c.body == &"f" else 0) * 9 + (c.hair - 1) * 3 + c.hair_color
	index = (index + 1) % 18
	c.body = &"f" if index >= 9 else &"m"
	c.hair = (index % 9) / 3 + 1
	c.hair_color = index % 3
	GameState.notify_changed()


## Texto de ajuda no canto superior direito.
static func help_label(text: String) -> CanvasLayer:
	var layer := CanvasLayer.new()
	var help := Label.new()
	help.text = text
	help.add_theme_font_size_override("font_size", 17)
	help.add_theme_color_override("font_outline_color", Color.BLACK)
	help.add_theme_constant_override("outline_size", 6)
	help.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	help.position = Vector2(-820, 24)
	layer.add_child(help)
	return layer
