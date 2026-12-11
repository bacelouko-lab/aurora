## Gera uma imagem de previa do Aprendiz desenhado por codigo (sem abrir o jogo):
## uma pose grande em guarda e uma fileira de poses (corrida, golpes, pulo).
## Uso (precisa de janela, nao funciona com --headless):
##   godot --path . --script res://tools/render_apprentice_preview.gd -- saida.png
extends SceneTree

const BG := Color(0.93, 0.92, 0.9)


func _initialize() -> void:
	# Camada propria por cima dos paineis de debug dos autoloads.
	var layer := CanvasLayer.new()
	layer.layer = 128
	root.add_child(layer)
	var bg := ColorRect.new()
	bg.color = BG
	bg.size = Vector2(4000, 3000)
	layer.add_child(bg)
	var stage := Node2D.new()
	layer.add_child(stage)
	_place(stage, ApprenticePoses.guard(0.0), Vector2(380, 1045), 4.3, ApprenticeLook.Face.NORMAL)
	var row: Array[RigPose] = [
		ApprenticePoses.run(0.9, 1.0),
		ApprenticeMoves.keys_for(&"attack.sword_ground_1")[0],
		ApprenticeMoves.keys_for(&"attack.sword_ground_1")[1],
		ApprenticeMoves.keys_for(&"attack.sword_ground_3")[1],
		ApprenticePoses.jump_rise(),
	]
	var faces: Array[ApprenticeLook.Face] = [
		ApprenticeLook.Face.NORMAL, ApprenticeLook.Face.FIERCE, ApprenticeLook.Face.FIERCE,
		ApprenticeLook.Face.FIERCE, ApprenticeLook.Face.NORMAL]
	for i in row.size():
		_place(stage, row[i], Vector2(860 + i * 220, 600), 1.9, faces[i])
	var stand := RigPose.new({&"sh_f": 6.0, &"el_f": 12.0, &"wr_f": 80.0, &"sh_b": -8.0, &"el_b": 8.0})
	ApprenticePoses.plant_feet(stand, Vector2(14, -ApprenticeLook.ANKLE), Vector2(-12, -ApprenticeLook.ANKLE))
	_place(stage, stand, Vector2(1060, 1050), 1.9, ApprenticeLook.Face.NORMAL)
	_place(stage, ApprenticePoses.guard(0.0), Vector2(1360, 1050), -1.9, ApprenticeLook.Face.BLINK)
	_place(stage, ApprenticePoses.dash(), Vector2(1660, 1050), 1.9, ApprenticeLook.Face.FIERCE)


func _place(parent: Node2D, pose: RigPose, at: Vector2, s: float, face: ApprenticeLook.Face) -> void:
	var rig := ApprenticeRig.new()
	rig.look.face = face
	rig.position = at
	rig.scale = Vector2(s, absf(s))
	parent.add_child(rig)
	rig.apply_pose(pose)
	for i in 40:
		rig.step_cloth(1.0 / 60.0, Vector2.ZERO)
	rig.redraw_all()


var _frames: int = 0


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 5:
		return false
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://apprentice_preview.png"
	var img := root.get_texture().get_image()
	img.save_png(out)
	print("Previa salva em ", out)
	return true
