## Captura o Mapa 1 com o personagem andando. Uso (precisa de tela; no Linux
## sem tela, xvfb-run): godot --rendering-driver opengl3 --script res://tools/capture_map.gd
extends SceneTree


class WalkInput:
	extends RefCounted
	var frame: int = 0

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		cmd.move_x = 1.0 if frame < 150 else 0.0
		if frame == 100:
			cmd.pressed.append(InputCommand.Action.JUMP)
		cmd.jump_held = frame >= 100 and frame < 120
		if frame in [170, 182, 194]:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		return cmd


var _frame := 0
var _room: Node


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
		_room.get(&"player").set(&"input_source", WalkInput.new())
	if _frame in [60, 112, 190]:
		_save(_frame)
	return _frame > 195


func _save(frame: int) -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("user://captures")
	root.get_texture().get_image().save_png("user://captures/map_%03d.png" % frame)
	print("captura: ", ProjectSettings.globalize_path("user://captures/map_%03d.png" % frame))
