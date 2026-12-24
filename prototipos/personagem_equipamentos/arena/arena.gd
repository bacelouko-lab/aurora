## Arena de teste: junta cenario, heroi, alvos, efeitos, camera e telas.
## Nada do personagem depende deste arquivo.
class_name Arena
extends Node2D

const LEFT := 60.0
const RIGHT := 2740.0

var hero: Hero
var hud: Hud
var inventory: InventoryPanel
var fx: FxLayer
var camera: Camera2D
var foes: Array[Foe] = []

var _backdrop: Backdrop
var _shake := 0.0


func _ready() -> void:
	_backdrop = Backdrop.new()
	add_child(_backdrop)
	_build_bounds()
	_spawn_foes()
	hero = preload("res://player/hero.tscn").instantiate()
	hero.position = Vector2(520, 0)
	hero.z_index = 5
	add_child(hero)
	for foe: Foe in foes:
		foe.hero = hero
	_fill_bag()
	var ghosts := Afterimages.new()
	ghosts.hero = hero
	add_child(ghosts)
	fx = FxLayer.new()
	add_child(fx)
	var wave := ChargeWave.new()
	wave.hero = hero
	add_child(wave)
	var trail := BladeTrail.new()
	trail.hero = hero
	add_child(trail)
	camera = Camera2D.new()
	camera.zoom = Vector2(1.2, 1.2)
	add_child(camera)
	camera.position = _camera_target()
	_build_screens()
	_connect_hero()


## Na arena de teste o heroi ja possui todos os itens.
func _fill_bag() -> void:
	for item: EquipmentItem in ItemDatabase.all():
		if not hero.bag.owns(item):
			hero.bag.add(item)
	hero.bag.sort()


func _build_bounds() -> void:
	var ground := StaticBody2D.new()
	for data: Array in [[Vector2(1400, 100), Vector2(4400, 200)], [Vector2(LEFT - 50, -500), Vector2(100, 1400)], [Vector2(RIGHT + 50, -500), Vector2(100, 1400)]]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = data[1]
		shape.shape = box
		shape.position = data[0]
		ground.add_child(shape)
	add_child(ground)


func _spawn_foes() -> void:
	var list: Array[Array] = [[TrainingDummy.new(), 800.0], [Slime.new(), 1260.0], [Mushroom.new(), 1650.0], [Beetle.new(), 2200.0]]
	for entry: Array in list:
		var foe: Foe = entry[0]
		foe.position = Vector2(entry[1], 0)
		foe.z_index = 2
		if foe is Mushroom:
			foe.max_health = 120
			foe.body_size = Vector2(66, 74)
			foe.experience = 20
		elif foe is Beetle:
			foe.max_health = 170
			foe.contact_damage = 14
			foe.body_size = Vector2(84, 52)
			foe.experience = 30
		foe.defeated.connect(_on_foe_defeated)
		add_child(foe)
		foes.append(foe)


func _build_screens() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.setup(hero)
	inventory = InventoryPanel.new()
	layer.add_child(inventory)
	inventory.setup(hero)
	inventory.toggled.connect(func(is_open: bool) -> void:
		get_tree().paused = is_open
		hud.visible = not is_open)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child: Node in get_children():
		if child != layer:
			child.process_mode = Node.PROCESS_MODE_PAUSABLE
	hud.process_mode = Node.PROCESS_MODE_PAUSABLE


func _connect_hero() -> void:
	hero.hit_landed.connect(_on_hit_landed)
	hero.slammed.connect(_on_slammed)
	hero.dashed.connect(func() -> void:
		fx.speed_lines(hero.global_position, hero.visual.facing)
		fx.dust(hero.global_position, 6, 150.0))
	hero.skill_released.connect(_on_skill_released)
	hero.skill_denied.connect(func(_skill: HeroSkill, reason: String) -> void:
		fx.message(hero.global_position + Vector2(0, -170), reason, Color("f2eee8")))
	hero.landed.connect(func(speed: float) -> void:
		if speed > 300.0:
			fx.dust(hero.global_position, 8, 170.0))
	hero.was_hurt.connect(_on_hero_hurt)
	hero.stats.leveled_up.connect(func(level: int) -> void:
		fx.message(hero.global_position + Vector2(0, -190), "NÍVEL %d!" % level, Color("ffcf3a")))
	hero.visual.equipment.equipment_changed.connect(_on_equipment_changed)


func _on_hit_landed(hit: HeroHit, move: AttackMove) -> void:
	var heavy := move.id == &"heavy_slam"
	fx.hit(hit.position, hero.visual.facing, hit, heavy)
	fx.number(hit.position + Vector2(hero.visual.facing * 22.0, -46), hit.damage, hit.critical)
	if hero.current_skill():
		fx.stars(hit.position, 6, Vector2(420, 340), hero.current_skill().glow)
	shake(move.shake)
	hud.add_combo()


func _on_skill_released(skill: HeroSkill) -> void:
	if skill.hop > 0.0:
		fx.rising_wind(hero.global_position, hero.visual.facing, skill.glow)
	else:
		fx.dust(hero.global_position, 10, 230.0)
		fx.speed_lines(hero.global_position, hero.visual.facing)


func _on_slammed(at: Vector2) -> void:
	var weapon := hero.visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	fx.shockwave(at, weapon != null and weapon.element == &"fire")
	shake(6.0)


func _on_hero_hurt(amount: int) -> void:
	fx.number(hero.global_position + Vector2(0, -130), amount, false, true)
	shake(7.0)
	if hero.stats.health <= 0:
		hero.stats.restore()
		fx.message(hero.global_position + Vector2(0, -200), "Vida recuperada!", Color("9be86a"))


func _on_foe_defeated(foe: Foe) -> void:
	hero.stats.gain_experience(foe.experience)
	fx.dust(foe.global_position + Vector2(0, -10), 12, 160.0)
	fx.message(foe.global_position + Vector2(0, -80), "+%d EXP" % foe.experience, Color("ffe27a"))


func _on_equipment_changed(slot: EquipmentItem.Slot, item: EquipmentItem) -> void:
	if item == null or get_tree().paused:
		return
	var sockets: Array[Marker2D] = [hero.visual.rig.socket_hand, hero.visual.rig.socket_head, hero.visual.rig.socket_back]
	var lift := Vector2(0, -40) if slot == EquipmentItem.Slot.HEAD else Vector2.ZERO
	fx.sparkle(sockets[slot].global_position + lift, item.trail_color if slot == EquipmentItem.Slot.WEAPON else Color("fff0b0"))


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _unhandled_input(event: InputEvent) -> void:
	var closing := inventory.visible and event.is_action_pressed(&"ui_cancel")
	if event.is_action_pressed(&"hero_inventory") or closing:
		inventory.toggle()
		get_viewport().set_input_as_handled()


func _camera_target() -> Vector2:
	var half := get_viewport_rect().size.x * 0.5 / camera.zoom.x
	var look := hero.visual.facing * 70.0
	return Vector2(clampf(hero.position.x + look, half - 20.0, 2820.0 - half), minf(hero.position.y * 0.4, 0.0) - 195.0)


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	camera.position = camera.position.lerp(_camera_target(), 1.0 - exp(-5.0 * delta))
	_shake = maxf(_shake - delta * 32.0, 0.0)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
	_backdrop.follow(camera.position, delta)
	queue_redraw()


## Sombra do heroi no chao.
func _draw() -> void:
	var height := clampf(-hero.position.y / 260.0, 0.0, 1.0)
	draw_colored_polygon(Ink.ellipse(Vector2(hero.position.x, 3), Vector2(40, 6) * (1.0 - height * 0.5)), Color(0.15, 0.25, 0.1, 0.32 * (1.0 - height * 0.6)))
