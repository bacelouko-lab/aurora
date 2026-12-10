## Capturas da versao minima 3D, jogando sozinha: corre, pula e faz o combo
## de espada no boneco. Salva em user://captures/prova_3d_*.png.
## Uso: xvfb-run godot --rendering-driver vulkan --resolution 1280x720 --script res://tools/capture_prova_3d.gd
extends SceneTree

var _scene: Node3D
var _player: Node3D
var _hits := 0
var _shots: Dictionary = {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	_scene = (load("res://scenes/dev/prova_3d.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(_scene)
	DirAccess.make_dir_recursive_absolute("user://captures")
	await _wait(20)
	_player = _scene.get(&"player") as Node3D
	_player.connect(&"hit_landed", _on_hit)
	await _shot("parado")
	Input.action_press(&"move_right")
	await _wait(28)
	await _shot("correndo")
	Input.action_press(&"jump")
	await _wait(2)
	Input.action_release(&"jump")
	await _wait(14)
	await _shot("pulo")
	await _wait(30)
	Input.action_release(&"move_right")
	_player.set(&"position", Vector3(8.0, 0.0, 0.0))
	_player.set(&"facing", 1.0)
	await _wait(30)
	for i: int in 3:
		await _combo_hit(i)
	await _wait(40)
	await _shot("depois_combo")
	quit()


## Aperta ataque ate o golpe [param i] acertar e tira a foto do impacto.
func _combo_hit(i: int) -> void:
	var want := _hits + 1
	for f: int in 90:
		if f % 6 == 0:
			Input.action_press(&"attack")
		elif f % 6 == 1:
			Input.action_release(&"attack")
		await physics_frame
		if _hits >= want:
			break
	await _wait(1)
	await _shot("golpe_%d" % (i + 1))


func _on_hit(_t: Node3D, _at: Vector3, _r: Object, _a: Resource) -> void:
	_hits += 1


func _wait(frames: int) -> void:
	for i: int in frames:
		await physics_frame


func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://captures/prova_3d_%s.png" % name)
	print("captura: ", name)
