## Folha de poses do Aprendiz desenhado por codigo (conferencia visual).
## Uso: xvfb-run godot --rendering-driver opengl3 --script res://tools/capture_vector_poses.gd
## A imagem vai para user://captures/vector_poses.png.
extends SceneTree

var _frame: int = 0


func _initialize() -> void:
	root.size = Vector2i(1800, 700)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0.55, 0.75, 0.9)
	bg.size = Vector2(1800, 700)
	root.add_child(bg)
	var poses_script: GDScript = load("res://presentation/procedural/apprentice_poses.gd")
	var moves_script: GDScript = load("res://presentation/procedural/apprentice_moves.gd")
	var rig_script: GDScript = load("res://presentation/procedural/apprentice_rig.gd")
	var list: Array = [
		poses_script.call(&"guard", 0.0), poses_script.call(&"run", 0.0, 1.0), poses_script.call(&"run", PI / 2.0, 1.0),
		poses_script.call(&"jump_rise"), poses_script.call(&"fall"), poses_script.call(&"crouch", 1.0),
		poses_script.call(&"dash"),
	]
	for id: StringName in [&"attack.sword_ground_1", &"attack.sword_ground_2", &"attack.sword_ground_3"]:
		var keys: Array = moves_script.call(&"keys_for", id)
		list.append(keys[0])
		list.append(keys[1])
	var cols := 7
	for i in list.size():
		var rig: Node2D = rig_script.new()
		rig.position = Vector2(150 + (i % cols) * 260, 330 + (i / cols) * 340)
		rig.scale = Vector2(1.3, 1.3)
		root.add_child(rig)
		rig.call(&"apply_pose", list[i])
		rig.call(&"step_cloth", 1.0 / 60.0, Vector2.ZERO)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 5:
		DirAccess.make_dir_recursive_absolute("user://captures")
		root.get_texture().get_image().save_png("user://captures/vector_poses.png")
		print("salvo: ", ProjectSettings.globalize_path("user://captures/vector_poses.png"))
		return true
	return false
