## Close do rosto do Aprendiz desenhado por codigo (conferencia com o retrato).
## Uso: xvfb-run godot --rendering-driver opengl3 --script res://tools/capture_vector_face.gd
## A imagem vai para user://captures/vector_face.png.
extends SceneTree

const SCALE := 7.0
var _frame: int = 0


func _initialize() -> void:
	root.size = Vector2i(900, 900)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0.97, 0.97, 0.97)
	bg.size = Vector2(1400, 1000)
	root.add_child(bg)
	var rig: Node2D = (load("res://presentation/procedural/apprentice_rig.gd") as GDScript).new()
	rig.scale = Vector2(SCALE, SCALE)
	root.add_child(rig)
	var pose: Object = (load("res://presentation/procedural/rig_pose.gd") as GDScript).new()
	rig.call(&"apply_pose", pose)
	var head: Node2D = rig.get(&"bones")[&"head"]
	rig.position += Vector2(450, 660) - head.global_position


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 5:
		DirAccess.make_dir_recursive_absolute("user://captures")
		root.get_texture().get_image().save_png("user://captures/vector_face.png")
		return true
	return false
