## Captura cada quadro do golpe 1 do aprendiz, com a adaga desenhada na tira
## e com a adaga presa na mao, lado a lado (user://captures/ataque1_ab.png).
## Uso: xvfb-run godot --rendering-driver opengl3 --script res://tools/capture_attack1.gd
extends SceneTree

class OneAttack:
	extends RefCounted
	var frame: int = 0
	var at: int = 0

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		if frame == at:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		return cmd


var _frame := 0
var _room: Node
var _vis: Node
var _seen: Dictionary = {}
var _shots: Array[Image] = []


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
		_vis = (_room.get(&"session") as Object).get(&"sheet_visual")
		var input := OneAttack.new()
		input.at = 40
		(_room.get(&"player") as Object).set(&"input_source", input)
	if _frame == 80:
		_vis.set(&"drawn_weapon_attack1", false)
		var input: RefCounted = (_room.get(&"player") as Object).get(&"input_source")
		input.set(&"at", 160)
	if _vis:
		var spr: AnimatedSprite2D = _vis.get(&"_sprite")
		var key := "%s/%d" % [spr.animation, spr.frame]
		if String(spr.animation).begins_with("ataque1") and not _seen.has(key):
			_seen[key] = true
			_grab()
	if _frame == 200:
		_compose()
	return _frame > 202


func _grab() -> void:
	await process_frame
	var img := root.get_texture().get_image()
	var k := Vector2(img.get_size()) / root.get_visible_rect().size
	var p := (_room.get(&"player") as Node2D).get_global_transform_with_canvas().origin * k
	_shots.append(img.get_region(Rect2i(int(p.x - 110 * k.x), int(p.y - 170 * k.y), int(260 * k.x), int(190 * k.y))))


func _compose() -> void:
	var w := _shots[0].get_width()
	var h := _shots[0].get_height()
	var out := Image.create(w * 4, h * 2, false, _shots[0].get_format())
	for i: int in _shots.size():
		out.blit_rect(_shots[i], Rect2i(0, 0, w, h), Vector2i((i % 4) * w, (i / 4) * h))
	DirAccess.make_dir_recursive_absolute("user://captures")
	out.save_png("user://captures/ataque1_ab.png")
	print("quadros: ", _shots.size(), " -> ", ProjectSettings.globalize_path("user://captures/ataque1_ab.png"))
