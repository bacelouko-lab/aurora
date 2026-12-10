## Capturas da cena de prova 3D para aprovacao visual.
## Uso: xvfb-run godot --rendering-driver vulkan --script res://tools/capture_prova_3d.gd
## Salva em user://captures/prova_3d_*.png.
extends SceneTree

const SHOTS := [
	# nome, itens (arma, cabeca, costas), animacao, tempo (0..1), perto
	["espada_parado", [&"item.short_sword", &"item.leather_cap", &"item.backpack_beginner"], &"idle", 0.3, true],
	["adaga_parado", [&"item.dagger_beginner", &"item.leather_cap", &"item.backpack_beginner"], &"idle", 0.3, true],
	["correndo", [&"item.short_sword", &"item.leather_cap", &"item.backpack_beginner"], &"run", 0.25, true],
	["ataque_espada", [&"item.short_sword", &"", &""], &"attack_sword", 0.3, true],
	["ataque_adaga", [&"item.dagger_beginner", &"", &""], &"attack_dagger", 0.3, true],
	["cena_completa", [&"item.short_sword", &"item.leather_cap", &"item.backpack_beginner"], &"idle", 0.3, false],
]

var _scene: Node3D


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	_scene = (load("res://scenes/dev/prova_3d.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(_scene)
	await _frames(5)
	DirAccess.make_dir_recursive_absolute("user://captures")
	for shot: Array in SHOTS:
		await _take(shot)
	quit()


func _take(shot: Array) -> void:
	var gs: Node = root.get_node("GameState")
	var c := gs.get(&"character") as CharacterData
	for slot: Equipment.Slot in [Equipment.Slot.WEAPON, Equipment.Slot.HEAD, Equipment.Slot.BACK]:
		c.equipment.take(slot)
	for id: StringName in shot[1]:
		if id != &"":
			var def := (gs.call(&"lookup", id)) as ItemData
			var target: Equipment.Slot = Equipment.slots_for(def.slot)[0]
			c.equipment.put(target, ItemInstance.create(id))
	var player := _scene.get(&"player") as Node3D
	player.set_physics_process(false)
	var visual := player.get(&"visual") as CharacterModel3D
	var ap := visual.animation_player()
	var anim := StringName("aurora/%s" % shot[2])
	ap.play(anim)
	ap.seek(ap.get_animation(anim).length * float(shot[3]), true)
	ap.pause()
	var cam := _scene.get(&"camera") as Camera3D
	_scene.set_process(false)
	if shot[4]:
		cam.position = Vector3(player.position.x + 0.1, 1.0, 5.0)
		cam.rotation_degrees.x = -2.0
	else:
		cam.position = Vector3(player.position.x, 2.6, 14.0)
		cam.rotation_degrees.x = -4.0
	await _frames(3)
	var img := root.get_texture().get_image()
	img.save_png("user://captures/prova_3d_%s.png" % shot[0])
	print("captura: ", shot[0])


func _frames(n: int) -> void:
	for i: int in n:
		await process_frame
	await RenderingServer.frame_post_draw
