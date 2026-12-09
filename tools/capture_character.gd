## Folha de poses do CharacterVisual: as 18 aparencias e as poses principais.
## Uso: godot --rendering-driver opengl3 --script res://tools/capture_character.gd
## (no Linux sem tela, com xvfb-run). Salva em user://captures/character_sheet.png.
extends SceneTree


## Imita o Player so no que o visual le.
class FakeActor:
	extends Node2D
	var state: int = 0
	var facing: float = 1.0
	var velocity := Vector2.ZERO
	var state_frame: int = 0
	var floor := true
	var attack: Resource

	func is_on_floor() -> bool:
		return floor

	func current_attack() -> Resource:
		return attack


var _frame := 0


func _initialize() -> void:
	_build.call_deferred()


func _build() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	var bg := ColorRect.new()
	bg.color = Color(0.27, 0.29, 0.35)
	bg.size = Vector2(1920, 1080)
	root.add_child(bg)
	var visual_script: GDScript = load("res://presentation/character/character_visual.gd")
	var registry: Node = root.get_node("DataRegistry")
	# Linha 1-2: aparencias (corpo x cabelo x cor).
	for i in 18:
		var a := FakeActor.new()
		a.position = Vector2(80 + (i % 9) * 205, 300 + (i / 9) * 260)
		root.add_child(a)
		var v: Node2D = visual_script.new(a)
		a.add_child(v)
		v.call(&"apply_appearance", &"f" if i >= 9 else &"m", (i % 9) / 3 + 1, i % 3)
	# Linha 3: poses (parado, correr, pular, cair, golpe 1, golpe 2, lancador, dash, dano).
	var poses := [[0, Vector2.ZERO, true, ""], [0, Vector2(400, 0), true, ""], [0, Vector2(0, -500), false, ""],
		[0, Vector2(0, 400), false, ""], [3, Vector2.ZERO, true, "attack.sword_ground_1"],
		[3, Vector2.ZERO, true, "attack.sword_ground_2"], [3, Vector2.ZERO, true, "attack.skill_rising_slash"],
		[1, Vector2.ZERO, true, ""], [4, Vector2.ZERO, true, ""]]
	for i in poses.size():
		var a := FakeActor.new()
		a.position = Vector2(110 + i * 205, 1000)
		a.state = poses[i][0]
		a.velocity = poses[i][1]
		a.floor = poses[i][2]
		if poses[i][3] != "":
			a.attack = registry.call(&"get_data", StringName(poses[i][3]))
			a.state_frame = 40
		root.add_child(a)
		var v: Node2D = visual_script.new(a)
		a.add_child(v)
		v.call(&"set_slot_visual", 0, &"weapon.dagger_beginner", 0)
		v.call(&"set_slot_visual", 1, &"top.headband_beginner", 0)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 40:
		_save()
	return _frame > 42


func _save() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("user://captures")
	root.get_texture().get_image().save_png("user://captures/character_sheet.png")
	print("captura: ", ProjectSettings.globalize_path("user://captures/character_sheet.png"))
