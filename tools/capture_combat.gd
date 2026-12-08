## Captura imagens da sala de testes durante um combo roteirizado.
## Uso (precisa de tela; no Linux sem tela use xvfb-run):
##   godot --rendering-driver opengl3 --script res://tools/capture_combat.gd
## As imagens vao para user://captures/.
extends SceneTree

const A := InputCommand.Action
const SHOTS := [118, 150, 180, 205, 240]


class MashInput:
	extends RefCounted
	var frame: int = 0
	var plan: Dictionary = {}

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		var entry: Array = plan.get(frame, [0.0, []])
		cmd.move_x = entry[0]
		for a: int in entry[1]:
			cmd.pressed.append(a as InputCommand.Action)
		return cmd


var _frame: int = 0
var _room: Node


func _initialize() -> void:
	_room = (load("res://scenes/dev/training_room.tscn") as PackedScene).instantiate()
	root.add_child.call_deferred(_room)


func _physics_process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		# Sem tipo: este script compila antes dos autoloads existirem.
		var player: Object = _room.get(&"player")
		var input := MashInput.new()
		for f in range(1, 100):
			input.plan[f] = [1.0, []]
		input.plan[102] = [1.0, [A.ATTACK]]
		input.plan[116] = [1.0, [A.ATTACK]]
		input.plan[132] = [1.0, [A.SKILL_1]]
		input.plan[152] = [0.0, [A.JUMP]]
		input.plan[164] = [1.0, [A.ATTACK]]
		input.plan[178] = [1.0, [A.ATTACK]]
		input.plan[210] = [1.0, [A.DASH]]
		player.input_source = input
		player.get(&"energy").call(&"refill")
		input.plan[230] = [1.0, [A.SPECIAL]]
	if _frame in SHOTS:
		_save(_frame)
	return _frame > SHOTS.back() + 2


func _save(frame: int) -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("user://captures")
	var img := root.get_texture().get_image()
	img.save_png("user://captures/combat_%03d.png" % frame)
	print("captura: ", ProjectSettings.globalize_path("user://captures/combat_%03d.png" % frame))
