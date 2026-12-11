## Retrato grande do Aprendiz desenhado por codigo, parado em guarda
## (para comparar com a arte de referencia).
## Uso: xvfb-run godot --rendering-driver opengl3 --script res://tools/capture_vector_hero.gd
## A imagem vai para user://captures/vector_hero.png.
extends SceneTree

var _frame: int = 0


func _initialize() -> void:
	root.size = Vector2i(900, 1000)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0.97, 0.97, 0.97)
	bg.size = Vector2(900, 1000)
	root.add_child(bg)
	var rig: Node2D = (load("res://presentation/procedural/apprentice_rig.gd") as GDScript).new()
	rig.position = Vector2(360, 700)
	rig.scale = Vector2(2.3, 2.3)
	root.add_child(rig)
	var poses: GDScript = load("res://presentation/procedural/apprentice_poses.gd")
	rig.call(&"apply_pose", poses.call(&"guard", 0.0))


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 5:
		DirAccess.make_dir_recursive_absolute("user://captures")
		root.get_texture().get_image().save_png("user://captures/vector_hero.png")
		return true
	return false
