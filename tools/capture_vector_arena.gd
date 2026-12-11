## Joga um roteiro na arena do visual por codigo e salva quadros-chave.
## Uso (precisa de tela; no Linux sem tela use xvfb-run):
##   godot --rendering-driver opengl3 --script res://tools/capture_vector_arena.gd
## Com --write-movie <arquivo.avi> --fixed-fps 60 grava o video do roteiro.
## As imagens vao para user://captures/arena_<quadro>.png.
extends SceneTree

const A := InputCommand.Action
const SHOTS := [30, 64, 82, 104, 142, 156, 204, 214, 244, 284, 296, 310]
const LAST_FRAME := 330


class ScriptedInput:
	extends RefCounted
	var frame: int = 0
	var plan: Dictionary = {}

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		var entry: Array = plan.get(frame, [0.0, [], false])
		cmd.move_x = entry[0]
		cmd.jump_held = entry.size() > 2 and entry[2]
		for a: int in entry[1]:
			cmd.pressed.append(a as InputCommand.Action)
		return cmd


var _frame: int = 0
var _room: Node


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
		for child in overlay.get_children():
			child.set(&"visible", false)
	_room = (load("res://scenes/dev/vector_arena.tscn") as PackedScene).instantiate()
	root.add_child(_room)


func _plan() -> Dictionary:
	var p := {}
	for f in range(1, 56):
		p[f] = [1.0, []]
	p[60] = [0.0, [A.ATTACK]]
	p[78] = [0.0, [A.ATTACK]]
	p[96] = [0.0, [A.ATTACK]]
	for f in range(118, 128):
		p[f] = [1.0, []]
	p[132] = [0.0, [A.JUMP], true]
	for f in range(133, 140):
		p[f] = [0.0, [], true]
	p[138] = [0.3, [A.ATTACK], true]
	p[152] = [0.3, [A.ATTACK]]
	p[196] = [0.0, [A.SKILL_1]]
	for f in range(226, 236):
		p[f] = [1.0, []]
	p[238] = [1.0, [A.SKILL_2]]
	p[275] = [0.0, [A.SPECIAL]]
	return p


func _physics_process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		var input := ScriptedInput.new()
		input.plan = _plan()
		_room.get(&"player").set(&"input_source", input)
	return false


func _process(_delta: float) -> bool:
	if _frame in SHOTS:
		DirAccess.make_dir_recursive_absolute("user://captures")
		var path := "user://captures/arena_%03d.png" % _frame
		root.get_texture().get_image().save_png(path)
	if _frame % 30 == 0:
		var pl: Node2D = _room.get(&"player")
		print("quadro ", _frame, " jogador x=", int(pl.position.x), " estado=", pl.get(&"state"))
	return _frame >= LAST_FRAME
