## Captura o aprendiz (ficha V2) em combate no Mapa 1: combo, golpe no ar,
## dash, esquiva, dano, derrubado/levantar e morte. Salva recortes em
## user://captures/sheet_NNN.png. Uso: xvfb-run godot --rendering-driver opengl3
## --script res://tools/capture_sheet_combat.gd
extends SceneTree

const SHOTS := [64, 68, 72, 78, 90, 104, 112, 120, 132, 150, 160, 168, 172, 186, 196, 206,
	222, 230, 240, 262, 276, 292, 330, 352, 372, 396]


class ComboInput:
	extends RefCounted
	var frame: int = 0

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		if frame in [60, 76, 94]:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		if frame == 140:
			cmd.pressed.append(InputCommand.Action.JUMP)
		cmd.jump_held = frame >= 140 and frame < 160
		if frame == 150:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		if frame == 184:
			cmd.pressed.append(InputCommand.Action.DASH)
		if frame == 204:
			cmd.pressed.append(InputCommand.Action.DODGE)
		return cmd


var _frame := 0
var _room: Node
var _player: Node2D


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var gs: Node = root.get_node("GameState")
	gs.set(&"persistence_enabled", false)
	gs.call(&"set_character", gs.call(&"create_default_character"))
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	_room = (load("res://scenes/maps/map_01.tscn") as PackedScene).instantiate()
	root.add_child(_room)


func _physics_process(_delta: float) -> bool:
	_frame += 1
	if _frame == 3:
		_player = _room.get(&"player")
		_player.set(&"input_source", ComboInput.new())
	if _frame == 220:
		_hit(0, 20)     # HITSTUN -> dano
	if _frame == 250:
		_hit(3, 30)     # KNOCKDOWN -> derrubado, depois levantar
	if _frame == 320:
		_hit(0, 9999)   # morte
	if _frame in SHOTS:
		_save(_frame)
	return _frame > 400


func _hit(reaction: int, damage: int) -> void:
	var atk: Resource = load("res://core/model/defs/attack_data.gd").new()
	atk.set(&"reaction", reaction)
	atk.set(&"hitstun", 14)
	atk.set(&"push", Vector2(120, 0))
	var info: RefCounted = load("res://gameplay/combat/hit_info.gd").new()
	info.set(&"attack", atk)
	info.set(&"direction", -1.0)
	info.set(&"damage", damage)
	_player.call(&"on_hit", info)


func _save(frame: int) -> void:
	await process_frame
	var img := root.get_texture().get_image()
	var k := Vector2(img.get_size()) / root.get_visible_rect().size
	var p := _player.get_global_transform_with_canvas().origin * k
	var r := Rect2i(int(p.x - 160 * k.x), int(p.y - 230 * k.y), int(320 * k.x), int(260 * k.y)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	DirAccess.make_dir_recursive_absolute("user://captures")
	img.get_region(r).save_png("user://captures/sheet_%03d.png" % frame)
	var vis: Node = (_room.get(&"session") as Object).get(&"sheet_visual")
	print("quadro %d: %s/%d" % [frame, vis.get(&"_sprite").animation, vis.get(&"_sprite").frame])
