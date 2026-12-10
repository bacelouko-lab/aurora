## Versao minima jogavel em 3D (2.5D): Aprendiz com toon, combo de espada de
## 3 golpes, pulo, bonecos de treino e efeitos de impacto (rastro da lamina,
## faiscas, hit-stop, tremor de camera, numeros de dano, poeira).
## Teclas 1 a 4 trocam os itens visiveis pelo EquipmentService.
extends Node3D

const BODY_ID := &"body.aprendiz_m"
const HOTKEYS := {
	KEY_1: &"item.dagger_beginner",
	KEY_2: &"item.short_sword",
	KEY_3: &"item.leather_cap",
	KEY_4: &"item.backpack_beginner",
}
const HELP := "Mover: A/D ou setas   Pular: W   Ataque: Z (aperte de novo para o combo)\n1 adaga   2 espada   3 chapeu   4 mochila"
const DUMMIES: Array[float] = [4.5, 9.0, 14.5]
const RUN_DUST_SECONDS := 0.22

var player: Player3D
var camera: SideCamera3D
var trail: SwordTrail3D
var _dust_left := 0.0


func _ready() -> void:
	_setup_character()
	add_child(ProvaWorld3D.build())
	player = Player3D.new()
	player.name = "Player"
	add_child(player)
	player.setup(DataRegistry.get_data(BODY_ID) as CharacterModelData, GameState.lookup)
	_refresh_appearance()
	GameState.character.equipment.changed.connect(func(_s: Equipment.Slot) -> void: _refresh_appearance())
	for x: float in DUMMIES:
		var d := TrainingDummy3D.new()
		d.position = Vector3(x, 0, 0)
		add_child(d)
	_setup_camera()
	_setup_effects()
	var hud := CombatHud.new()
	hud.player = player
	add_child(hud)
	add_child(RpgHud.new())
	add_child(PlaySession.help_label(HELP))


func _setup_camera() -> void:
	camera = SideCamera3D.new()
	camera.target = player
	add_child(camera)
	camera.make_current()


func _setup_effects() -> void:
	trail = SwordTrail3D.new()
	trail.source = player.visual.blade_points
	add_child(trail)
	player.hit_landed.connect(_on_hit)
	player.jumped.connect(func() -> void: Dust3D.spawn(self, player.global_position, 8, 0.25))
	player.landed.connect(func() -> void: Dust3D.spawn(self, player.global_position, 12, 0.35))


func _process(delta: float) -> void:
	var atk := player.combo.current() if player.combo else null
	trail.emitting = atk != null and player.combo.frame <= atk.startup + atk.active + 3
	_dust_left -= delta
	if player.is_on_floor() and absf(player.velocity.x) > 2.0 and _dust_left <= 0.0:
		_dust_left = RUN_DUST_SECONDS
		Dust3D.spawn(self, player.global_position - Vector3(player.facing * 0.2, 0, 0), 3, 0.1)


func _on_hit(_target: Node3D, at: Vector3, result: DamageFormula.Result, attack: AttackData) -> void:
	var strong := attack.hitstop >= 8
	HitSpark3D.spawn(self, at, 1.5 if strong else 1.0, player.facing)
	DamageNumber3D.spawn(self, at, result.amount, result.is_crit)
	camera.add_trauma(0.55 if strong else 0.3)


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
