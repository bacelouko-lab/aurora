## Cena de prova 3D: Aprendiz com shader toon, camera lateral, chao e fundo
## do Mapa 1 em camadas e o HUD atual. Teclas 1 a 4 trocam os itens visiveis
## pelo EquipmentService, e a aparencia sai so dos IDs equipados.
extends Node3D

const BODY_ID := &"body.aprendiz_m"
const HOTKEYS := {
	KEY_1: &"item.dagger_beginner",
	KEY_2: &"item.short_sword",
	KEY_3: &"item.leather_cap",
	KEY_4: &"item.backpack_beginner",
}
const HELP := "Mover: A/D ou setas   Ataque: Z\n1 adaga   2 espada   3 chapeu   4 mochila"
const BG := "res://assets/backgrounds/map_01/"

var player: Player3D
var camera: Camera3D


func _ready() -> void:
	_setup_character()
	_build_world()
	player = Player3D.new()
	player.name = "Player"
	add_child(player)
	player.setup(DataRegistry.get_data(BODY_ID) as CharacterModelData, GameState.lookup)
	_refresh_appearance()
	GameState.character.equipment.changed.connect(func(_s: Equipment.Slot) -> void: _refresh_appearance())
	var hud := CombatHud.new()
	hud.player = player
	add_child(hud)
	add_child(RpgHud.new())
	add_child(PlaySession.help_label(HELP))


func _process(_delta: float) -> void:
	if player:
		camera.position.x = lerpf(camera.position.x, player.position.x, 0.08)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and HOTKEYS.has(key.physical_keycode):
		GameState.equipment.toggle_by_base_id(GameState.character, HOTKEYS[key.physical_keycode] as StringName)
		get_viewport().set_input_as_handled()


## Personagem da prova: nao salva em disco e comeca com os 4 itens.
func _setup_character() -> void:
	GameState.persistence_enabled = false
	var c := GameState.create_default_character()
	c.level = 10
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.short_sword"))
	c.equipment.put(Equipment.Slot.HEAD, ItemInstance.create(&"item.leather_cap"))
	c.equipment.put(Equipment.Slot.BACK, ItemInstance.create(&"item.backpack_beginner"))
	c.inventory.add(ItemInstance.create(&"item.dagger_beginner"))
	GameState.set_character(c)


func _refresh_appearance() -> void:
	player.visual.set_appearance(Appearance.from_equipment(GameState.character.equipment, GameState.lookup))


func _build_world() -> void:
	camera = Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0, 2.6, 14)
	camera.rotation_degrees.x = -4.0
	add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 10, 0)
	sun.light_color = Color(1.0, 0.95, 0.85)
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.32, 0.17)
	add_child(env)
	_backdrop("fundo_distante.png", Vector3(0, 9, -40), 30.0)
	for i: int in 3:
		_backdrop("fundo_medio.png", Vector3(-30 + i * 30, 1.0, -12), 10.0)
	for i: int in 7:
		_backdrop("chao.png", Vector3(-17 + i * 5.6, -0.45, -0.6), 1.15)
	_backdrop("plataforma.png", Vector3(7, 2.2, -0.6), 0.87)
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 2, 4)
	shape.shape = box
	shape.position.y = -1.0
	ground.add_child(shape)
	add_child(ground)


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
